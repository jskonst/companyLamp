package main

import (
	"crypto/rand"
	"crypto/sha256"
	"crypto/subtle"
	_ "embed"
	"encoding/hex"
	"encoding/json"
	"errors"
	"html/template"
	"net"
	"net/http"
	"strings"
	"time"
)

//go:embed dashboard.html
var dashboardHTML string

type dashboard struct {
	conf         config
	catalog      *catalog
	wink         func() error
	csrf         string
	tpl          *template.Template
	passwordHash [32]byte
}

func newDashboard(conf config, c *catalog, wink func() error) (*dashboard, error) {
	var secret [32]byte
	if _, err := rand.Read(secret[:]); err != nil {
		return nil, err
	}
	tpl, err := template.New("dashboard").Funcs(template.FuncMap{
		"presence": func(s string) string {
			if v, ok := map[string]string{"online": "В сети", "away": "Офлайн-режим", "offline": "Не в сети", "stale": "Нет свежего сигнала", "unknown": "Неизвестно"}[s]; ok {
				return v
			}
			return "Неизвестно"
		},
		"reported": func(p *string) string {
			if p == nil {
				return "—"
			}
			return *p
		},
		"mood": func(p *int) any {
			if p == nil {
				return "—"
			}
			return *p
		},
		"dnd": func(p *bool) string {
			if p == nil {
				return "—"
			}
			if *p {
				return "Не беспокоить"
			}
			return "Нет"
		},
		"phase": func(p *string) string {
			if p == nil {
				return "—"
			}
			if *p == "idle" {
				return "Ожидание / пауза"
			}
			if *p == "break" {
				return "Перерыв"
			}
			return "Работа · цвет " + strings.TrimPrefix(*p, "work:")
		},
		"seen": func(p *time.Time) string {
			if p == nil {
				return "—"
			}
			return p.UTC().Format("02.01 15:04:05 UTC")
		},
	}).Parse(dashboardHTML)
	if err != nil {
		return nil, err
	}
	return &dashboard{conf: conf, catalog: c, wink: wink, csrf: hex.EncodeToString(secret[:]), tpl: tpl, passwordHash: sha256.Sum256([]byte(conf.password))}, nil
}

func loopbackHost(host string) bool {
	h, _, err := net.SplitHostPort(host)
	if err != nil {
		h = host
	}
	h = strings.Trim(h, "[]")
	return h == "localhost" || (net.ParseIP(h) != nil && net.ParseIP(h).IsLoopback())
}

func (d *dashboard) snapshot() Overview {
	s := d.catalog.snapshot(time.Now())
	s.Demo = d.conf.demo
	if s.Demo {
		s.Connected = false
	}
	s.WinkEnabled = !s.Demo && d.conf.wink && d.wink != nil
	return s
}

func (d *dashboard) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Cache-Control", "no-store")
	w.Header().Set("X-Content-Type-Options", "nosniff")
	w.Header().Set("X-Frame-Options", "DENY")
	w.Header().Set("Referrer-Policy", "no-referrer")
	w.Header().Set("Content-Security-Policy", "default-src 'none'; style-src 'unsafe-inline'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'")
	if !loopbackHost(r.Host) {
		http.Error(w, "invalid host", http.StatusBadRequest)
		return
	}
	user, pass, ok := r.BasicAuth()
	gotUser := sha256.Sum256([]byte(user))
	wantUser := sha256.Sum256([]byte("lamp"))
	gotPass := sha256.Sum256([]byte(pass))
	if !ok || (subtle.ConstantTimeCompare(gotUser[:], wantUser[:])&subtle.ConstantTimeCompare(gotPass[:], d.passwordHash[:])) != 1 {
		w.Header().Set("WWW-Authenticate", `Basic realm="companyLamp", charset="UTF-8"`)
		http.Error(w, "authentication required", http.StatusUnauthorized)
		return
	}
	switch r.URL.Path {
	case "/":
		if r.Method != http.MethodGet {
			w.Header().Set("Allow", "GET")
			http.Error(w, "method not allowed", 405)
			return
		}
		w.Header().Set("Content-Type", "text/html; charset=utf-8")
		_ = d.tpl.Execute(w, struct {
			Overview
			CSRF string
			Sent bool
		}{d.snapshot(), d.csrf, r.URL.Query().Get("result") == "sent"})
	case "/api/group":
		if r.Method != http.MethodGet {
			w.Header().Set("Allow", "GET")
			http.Error(w, "method not allowed", 405)
			return
		}
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(d.snapshot())
	case "/wink":
		if r.Method != http.MethodPost {
			w.Header().Set("Allow", "POST")
			http.Error(w, "method not allowed", 405)
			return
		}
		if d.conf.demo || !d.conf.wink || d.wink == nil {
			http.Error(w, "wink disabled", 403)
			return
		}
		r.Body = http.MaxBytesReader(w, r.Body, 1024)
		if err := r.ParseForm(); err != nil || len(r.PostForm["csrf"]) != 1 || len(r.PostForm["confirm"]) != 1 ||
			subtle.ConstantTimeCompare([]byte(r.PostForm.Get("csrf")), []byte(d.csrf)) != 1 || r.PostForm.Get("confirm") != "yes" {
			http.Error(w, "explicit confirmation required", 403)
			return
		}
		switch err := d.wink(); {
		case err == nil:
			http.Redirect(w, r, "/?result=sent", http.StatusSeeOther)
		case errors.Is(err, errRate):
			http.Error(w, "Wait 10 seconds before another wink", 429)
		case errors.Is(err, errDisabled):
			http.Error(w, "wink disabled", 403)
		case errors.Is(err, errUncertain):
			http.Error(w, "Send outcome uncertain; do not retry automatically", 502)
		default:
			http.Error(w, "MQTT not ready or no online lamps", 503)
		}
	default:
		http.NotFound(w, r)
	}
}
