package main

import (
	"context"
	"crypto/rand"
	"crypto/tls"
	"encoding/hex"
	"errors"
	"log"
	"net/url"
	"sync"
	"time"

	mqtt "github.com/eclipse/paho.mqtt.golang"
)

type transport struct {
	conf     config
	catalog  *catalog
	mu       sync.Mutex
	client   mqtt.Client
	lastWink time.Time
}

func (t *transport) clear(c mqtt.Client, gen uint64) {
	t.mu.Lock()
	defer t.mu.Unlock()
	if t.client == c {
		t.client = nil
	}
	t.catalog.end(gen)
}

func (t *transport) run(ctx context.Context) {
	u, _ := url.Parse(t.conf.broker)
	seq := make([]byte, 8)
	if _, err := rand.Read(seq); err != nil {
		log.Print("cannot create MQTT client identifier")
		return
	}
	id := "lamp-dashboard-" + hex.EncodeToString(seq)
	backoff := time.Second
	for ctx.Err() == nil {
		t.attempt(ctx, u, id)
		select {
		case <-ctx.Done():
			return
		case <-time.After(backoff):
		}
		if backoff < 16*time.Second {
			backoff *= 2
		}
	}
}

func (t *transport) attempt(ctx context.Context, u *url.URL, id string) {
	gen := t.catalog.begin()
	lost := make(chan struct{}, 1)
	opts := mqtt.NewClientOptions().AddBroker(t.conf.broker).
		SetClientID(id).SetUsername(t.conf.user).SetPassword(t.conf.brokerPassword).
		SetProtocolVersion(4).SetCleanSession(true).SetAutoReconnect(false).SetConnectRetry(false).
		SetKeepAlive(15 * time.Second).SetPingTimeout(5 * time.Second).SetConnectTimeout(5 * time.Second).
		SetWriteTimeout(3 * time.Second).SetOrderMatters(true).
		SetTLSConfig(&tls.Config{MinVersion: tls.VersionTLS12, ServerName: u.Hostname()})
	opts.SetConnectionLostHandler(func(c mqtt.Client, _ error) {
		t.clear(c, gen)
		select {
		case lost <- struct{}{}:
		default:
		}
	})
	client := mqtt.NewClient(opts)
	defer func() {
		t.clear(client, gen)
		if client.IsConnected() {
			client.Disconnect(0)
		}
	}()
	if token := client.Connect(); !token.WaitTimeout(6*time.Second) || token.Error() != nil {
		log.Print("MQTT connection unavailable; retrying")
		return
	}
	// The callback is ordered and only touches in-memory state, never blocks on network.
	token := client.Subscribe("lamp/"+t.conf.group+"/+/#", 1, func(_ mqtt.Client, msg mqtt.Message) {
		t.catalog.observe(gen, msg.Topic(), msg.Payload(), msg.Retained(), time.Now())
	})
	if !token.WaitTimeout(5*time.Second) || token.Error() != nil {
		log.Print("MQTT subscription unavailable; retrying")
		return
	}
	sub, ok := token.(*mqtt.SubscribeToken)
	if !ok {
		log.Print("MQTT subscription confirmation unavailable")
		return
	}
	qos, ok := sub.Result()["lamp/"+t.conf.group+"/+/#"]
	if !ok || qos > 1 {
		log.Print("MQTT group subscription denied")
		return
	}
	t.mu.Lock()
	if client.IsConnectionOpen() && t.catalog.subscribed(gen) {
		t.client = client
	}
	ready := t.client == client
	t.mu.Unlock()
	if !ready {
		return
	}
	log.Print("MQTT group subscription ready")
	select {
	case <-ctx.Done():
	case <-lost:
		log.Print("MQTT connection lost; displayed states are stale")
	}
}

var (
	errDisabled  = errors.New("wink disabled")
	errNotReady  = errors.New("no ready MQTT subscription or online lamps")
	errRate      = errors.New("wink rate limited")
	errUncertain = errors.New("send not confirmed; do not retry automatically")
)

// Explicit action only. Non-retained QoS 0 minimizes delayed/duplicated flashes.
// It is not a per-device command or delivery acknowledgement.
func (t *transport) wink() error {
	t.mu.Lock()
	defer t.mu.Unlock()
	if !t.conf.wink || t.conf.demo {
		return errDisabled
	}
	if t.client == nil || !t.client.IsConnectionOpen() {
		return errNotReady
	}
	now := time.Now()
	snapshot := t.catalog.snapshot(now)
	if !snapshot.Connected || snapshot.Online == 0 {
		return errNotReady
	}
	if !t.lastWink.IsZero() && now.Sub(t.lastWink) < 10*time.Second {
		return errRate
	}
	t.lastWink = now // even ambiguous attempts are rate limited
	token := t.client.Publish("lamp/"+t.conf.group+"/dashboard/meeting", 0, false, "dashboard")
	if !token.WaitTimeout(3*time.Second) || token.Error() != nil {
		return errUncertain
	}
	return nil
}
