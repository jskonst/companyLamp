package main

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"net/url"
	"strings"
	"testing"
	"time"
)

func TestHTTPAuthenticationAndWink(t *testing.T) {
	conf := config{group: "office", password: "synthetic-test-password", wink: true}
	c := newCatalog(conf.group, []string{"a1b2c3"})
	gen := c.begin()
	c.subscribed(gen)
	c.observe(gen, "lamp/office/a1b2c3/heartbeat", []byte("0"), false, time.Now())
	calls := 0
	d, err := newDashboard(conf, c, func() error { calls++; return nil })
	if err != nil {
		t.Fatal(err)
	}
	do := func(method, path, form string, auth bool) *httptest.ResponseRecorder {
		r := httptest.NewRequest(method, "http://127.0.0.1:8080"+path, strings.NewReader(form))
		if auth {
			r.SetBasicAuth("lamp", conf.password)
		}
		if form != "" {
			r.Header.Set("Content-Type", "application/x-www-form-urlencoded")
		}
		w := httptest.NewRecorder()
		d.ServeHTTP(w, r)
		return w
	}
	if w := do("GET", "/api/group", "", false); w.Code != 401 {
		t.Fatalf("unauthorized %d", w.Code)
	}
	if w := do("GET", "/", "", true); w.Code != 200 || !strings.Contains(w.Body.String(), "a1b2c3") || !strings.Contains(w.Body.String(), "Подмигнуть") {
		t.Fatalf("dashboard not rendered: %d", w.Code)
	}
	if w := do("GET", "/api/group", "", true); w.Code != 200 {
		t.Fatal(w.Code)
	} else {
		var s Overview
		if err := json.Unmarshal(w.Body.Bytes(), &s); err != nil || s.Online != 1 || len(s.Lamps) != 1 || s.Lamps[0].Mood != nil {
			t.Fatalf("bad snapshot %+v %v", s, err)
		}
		if w.Header().Get("Cache-Control") != "no-store" {
			t.Fatal("cache header missing")
		}
	}
	if w := do("GET", "/wink", "", true); w.Code != 405 {
		t.Fatal("GET could act")
	}
	if w := do("POST", "/wink", "confirm=yes", true); w.Code != 403 {
		t.Fatal("CSRF bypass")
	}
	if w := do("POST", "/wink?csrf="+d.csrf, "confirm=yes", true); w.Code != 403 {
		t.Fatal("query token accepted")
	}
	if w := do("POST", "/wink", "csrf="+d.csrf, true); w.Code != 403 {
		t.Fatal("confirmation bypass")
	}
	if calls != 0 {
		t.Fatal("unauthorized command ran")
	}
	form := url.Values{"csrf": {d.csrf}, "confirm": {"yes"}}.Encode()
	if w := do("POST", "/wink", form, true); w.Code != 303 || w.Header().Get("Location") != "/?result=sent" {
		t.Fatalf("valid wink %d", w.Code)
	}
	if calls != 1 {
		t.Fatal("expected one explicit command")
	}
	r := httptest.NewRequest("GET", "http://rebind.example/api/group", nil)
	r.SetBasicAuth("lamp", conf.password)
	w := httptest.NewRecorder()
	d.ServeHTTP(w, r)
	if w.Code != 400 {
		t.Fatal("non-local Host accepted")
	}
	d.conf.wink = false
	if w := do("POST", "/wink", form, true); w.Code != 403 || calls != 1 {
		t.Fatal("disabled command ran")
	}
}

func TestConfig(t *testing.T) {
	for _, k := range []string{"LAMP_GROUP", "LAMP_LISTEN", "LAMP_HTTP_PASSWORD", "LAMP_MQTT_URL", "LAMP_MQTT_USER", "LAMP_MQTT_PASSWORD", "LAMP_EXPECTED_IDS", "LAMP_DEMO", "LAMP_ENABLE_WINK"} {
		t.Setenv(k, "")
	}
	t.Setenv("LAMP_DEMO", "1")
	t.Setenv("LAMP_HTTP_PASSWORD", "synthetic-test-password")
	if conf, err := loadConfig(); err != nil || !conf.demo || conf.wink || conf.group != "demo" {
		t.Fatalf("demo config %v", err)
	}
	t.Setenv("LAMP_ENABLE_WINK", "1")
	if _, err := loadConfig(); err == nil {
		t.Fatal("demo wink allowed")
	}
	t.Setenv("LAMP_ENABLE_WINK", "")
	t.Setenv("LAMP_DEMO", "")
	t.Setenv("LAMP_GROUP", "office")
	t.Setenv("LAMP_MQTT_URL", "tcp://127.0.0.1:1883")
	if _, err := loadConfig(); err != nil {
		t.Fatal(err)
	}
	t.Setenv("LAMP_LISTEN", "0.0.0.0:8080")
	if _, err := loadConfig(); err == nil {
		t.Fatal("non-loopback HTTP")
	}
	t.Setenv("LAMP_LISTEN", "")
	t.Setenv("LAMP_MQTT_URL", "tcp://example.org:1883")
	if _, err := loadConfig(); err == nil {
		t.Fatal("non-local cleartext broker")
	}
	t.Setenv("LAMP_MQTT_URL", "ssl://example.org:8883")
	t.Setenv("LAMP_MQTT_USER", "panel")
	t.Setenv("LAMP_MQTT_PASSWORD", "synthetic-broker-password")
	if _, err := loadConfig(); err != nil {
		t.Fatal(err)
	}
	t.Setenv("LAMP_GROUP", "office/#")
	if _, err := loadConfig(); err == nil {
		t.Fatal("wildcard group accepted")
	}
}

var _ http.Handler = (*dashboard)(nil)
