package main

import (
	"context"
	"fmt"
	"net"
	"net/url"
	"os"
	"testing"
	"time"

	mqtt "github.com/eclipse/paho.mqtt.golang"
)

func until(t *testing.T, f func() bool) {
	t.Helper()
	end := time.Now().Add(5 * time.Second)
	for time.Now().Before(end) {
		if f() {
			return
		}
		time.Sleep(20 * time.Millisecond)
	}
	t.Fatal("condition timed out")
}

func TestMQTTLoopbackIntegration(t *testing.T) {
	broker := os.Getenv("LAMP_TEST_MQTT")
	if broker == "" {
		t.Skip("requires isolated loopback Mosquitto")
	}
	u, e := url.Parse(broker)
	if e != nil || u.Scheme != "tcp" || net.ParseIP(u.Hostname()) == nil || !net.ParseIP(u.Hostname()).IsLoopback() {
		t.Fatal("test broker must be loopback")
	}
	group := fmt.Sprintf("t-%x", time.Now().UnixNano())
	base := "lamp/" + group + "/a1b2c3/"
	opts := mqtt.NewClientOptions().AddBroker(broker).SetClientID("fixture-" + group).SetAutoReconnect(false).SetConnectTimeout(3 * time.Second)
	fixture := mqtt.NewClient(opts)
	check := func(token mqtt.Token) {
		t.Helper()
		if !token.WaitTimeout(4*time.Second) || token.Error() != nil {
			t.Fatal("fixture MQTT operation failed")
		}
	}
	check(fixture.Connect())
	defer fixture.Disconnect(0)
	check(fixture.Publish(base+"status", 1, true, "online"))
	check(fixture.Publish(base+"heartbeat", 1, true, "0"))
	check(fixture.Publish(base+"mood", 1, true, "75"))
	defer func() {
		for _, topic := range []string{"status", "heartbeat", "mood"} {
			check(fixture.Publish(base+topic, 1, true, ""))
		}
	}()
	winks := make(chan string, 2)
	winkTopic := "lamp/" + group + "/dashboard/meeting"
	check(fixture.Subscribe(winkTopic, 0, func(_ mqtt.Client, m mqtt.Message) {
		if !m.Retained() {
			winks <- string(m.Payload())
		}
	}))
	conf := config{group: group, broker: broker, wink: true}
	c := newCatalog(group, nil)
	tr := &transport{conf: conf, catalog: c}
	ctx, cancel := context.WithCancel(context.Background())
	done := make(chan struct{})
	go func() { defer close(done); tr.run(ctx) }()
	defer func() {
		cancel()
		select {
		case <-done:
		case <-time.After(8 * time.Second):
			t.Error("transport did not stop")
		}
	}()
	until(t, func() bool {
		s := c.snapshot(time.Now())
		return s.Connected && len(s.Lamps) == 1 && s.Lamps[0].Mood != nil && s.Lamps[0].ReportedStatus != nil
	})
	s := c.snapshot(time.Now())
	if s.Online != 0 || s.Lamps[0].LastSeen != nil {
		t.Fatal("retained values not distinguished")
	}
	if err := tr.wink(); err != errNotReady {
		t.Fatal("wink should require live lamp")
	}
	check(fixture.Publish(base+"heartbeat", 1, true, "0"))
	until(t, func() bool { return c.snapshot(time.Now()).Online == 1 })
	if err := tr.wink(); err != nil {
		t.Fatalf("wink: %v", err)
	}
	select {
	case v := <-winks:
		if v != "dashboard" {
			t.Fatal(v)
		}
	case <-time.After(3 * time.Second):
		t.Fatal("did not observe wink")
	}
	if err := tr.wink(); err != errRate {
		t.Fatal("rate limiting not enforced")
	}
	check(fixture.Publish(base+"status", 1, true, "offline"))
	until(t, func() bool { return c.snapshot(time.Now()).Lamps[0].Presence == "offline" })
	if len(c.snapshot(time.Now()).Lamps) != 1 {
		t.Fatal("phantom dashboard lamp")
	}
	cancel()
	select {
	case <-done:
	case <-time.After(8 * time.Second):
		t.Fatal("shutdown timeout")
	}
	if c.snapshot(time.Now()).Connected {
		t.Fatal("shutdown status still ready")
	}
}
