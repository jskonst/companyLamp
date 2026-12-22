package main

import (
	"testing"
	"time"
)

func TestPresenceRetainedAndDisconnect(t *testing.T) {
	now := time.Date(2026, 1, 1, 0, 0, 0, 0, time.UTC)
	c := newCatalog("office", []string{"a1b2c3"})
	gen := c.begin()
	add := func(topic, value string, retained bool) {
		t.Helper()
		if !c.observe(gen, "lamp/office/a1b2c3/"+topic, []byte(value), retained, now) {
			t.Fatalf("rejected %s", topic)
		}
	}
	add("status", "online", true)
	add("heartbeat", "1", true)
	add("dnd", "0", true)
	add("mood", "0", true)
	add("pomodoro", "work:255", true)
	c.subscribed(gen)
	s := c.snapshot(now)
	if s.Online != 0 || s.Lamps[0].LastSeen != nil || s.Lamps[0].Presence != "unknown" {
		t.Fatalf("retained replay treated fresh: %+v", s)
	}
	l := s.Lamps[0]
	if l.Mood == nil || *l.Mood != 0 || l.DND == nil || *l.DND || l.Pomodoro == nil || *l.Pomodoro != "work:255" {
		t.Fatal("valid zero values lost")
	}
	add("heartbeat", "0", false)
	s = c.snapshot(now)
	if s.Online != 1 || s.AverageMood == nil || *s.AverageMood != 0 {
		t.Fatal("live heartbeat not counted")
	}
	if c.snapshot(now.Add(18 * time.Second)).Lamps[0].Presence != "stale" {
		t.Fatal("stale not recognized")
	}
	add("status", "offline", false)
	if c.snapshot(now).Lamps[0].Presence != "offline" {
		t.Fatal("explicit LWT ignored")
	}
	add("status", "away", true)
	add("heartbeat", "0", false)
	if c.snapshot(now).Lamps[0].Presence != "away" {
		t.Fatal("away overridden by heartbeat")
	}
	c.end(gen)
	if c.snapshot(now).Connected || c.snapshot(now).Lamps[0].Presence != "stale" {
		t.Fatal("disconnection not stale")
	}
	gen2 := c.begin()
	if c.observe(gen, "lamp/office/a1b2c3/heartbeat", []byte("0"), false, now) {
		t.Fatal("old epoch accepted")
	}
	c.subscribed(gen2)
	s = c.snapshot(now)
	if s.Online != 0 || s.Lamps[0].Mood != nil {
		t.Fatal("old epoch state retained as current")
	}
}

func TestValidationAndAggregation(t *testing.T) {
	c := newCatalog("office", nil)
	gen := c.begin()
	c.subscribed(gen)
	now := time.Now()
	for _, x := range []struct{ topic, val string }{
		{"lamp/other/a1b2c3/status", "online"},
		{"lamp/office/dashboard/meeting", "dashboard"},
		{"lamp/office/a1b2c3/status/extra", "online"},
		{"lamp/office/a1b2c3/mood", "121"},
		{"lamp/office/a1b2c3/mood", "-1"},
		{"lamp/office/a1b2c3/mood", "+1"},
		{"lamp/office/a1b2c3/dnd", "yes"},
		{"lamp/office/a1b2c3/pomodoro", "work:256"},
		{"lamp/office/a1b2c3/heartbeat", "garbage"},
		{"lamp/office/a1b2c3/meeting", "someone"},
	} {
		if c.observe(gen, x.topic, []byte(x.val), false, now) {
			t.Fatalf("accepted %v", x)
		}
	}
	if len(c.snapshot(now).Lamps) != 0 {
		t.Fatal("phantom lamps created")
	}
	for _, x := range []struct{ topic, val string }{
		{"a1b2c3/mood", "81"}, {"a1b2c3/heartbeat", "0"},
		{"d4e5f6/mood", "40"}, {"d4e5f6/status", "online"},
		{"000000/mood", "120"}, {"000000/status", "away"},
		{"abcdef/status", "online"},
	} {
		if !c.observe(gen, "lamp/office/"+x.topic, []byte(x.val), false, now) {
			t.Fatalf("rejected %v", x)
		}
	}
	s := c.snapshot(now)
	if s.Online != 3 || s.MoodCount != 2 || *s.AverageMood != 60 {
		t.Fatalf("wrong aggregation: %+v", s)
	}
	if !c.observe(gen, "lamp/office/a1b2c3/mood", nil, false, now) || c.snapshot(now).MoodCount != 1 {
		t.Fatal("retained deletion ignored")
	}
}
