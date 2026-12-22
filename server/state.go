package main

import (
	"regexp"
	"sort"
	"strconv"
	"strings"
	"sync"
	"time"
)

const staleAfter = 18 * time.Second
const maxLamps = 256

var groupPattern = regexp.MustCompile(`^[A-Za-z0-9-]{1,20}$`)
var lampPattern = regexp.MustCompile(`^[0-9a-f]{6}$`)

type Lamp struct {
	ID             string     `json:"id"`
	Presence       string     `json:"presence"`
	ReportedStatus *string    `json:"reported_status"`
	Mood           *int       `json:"mood"`
	DND            *bool      `json:"dnd"`
	Pomodoro       *string    `json:"pomodoro"`
	LastSeen       *time.Time `json:"last_seen"`
	currentSeen    time.Time
}

type Overview struct {
	Group       string `json:"group"`
	Connected   bool   `json:"broker_ready"`
	Demo        bool   `json:"demo"`
	WinkEnabled bool   `json:"wink_enabled"`
	Online      int    `json:"online"`
	MoodCount   int    `json:"mood_count"`
	AverageMood *int   `json:"average_mood"`
	Lamps       []Lamp `json:"lamps"`
}

type catalog struct {
	mu            sync.Mutex
	group         string
	generation    uint64
	active, ready bool
	lamps         map[string]Lamp
}

func newCatalog(group string, expected []string) *catalog {
	c := &catalog{group: group, lamps: make(map[string]Lamp)}
	for _, id := range expected {
		c.lamps[id] = Lamp{ID: id}
	}
	return c
}

// Each transport attempt gets a separate epoch. The previous report remains visible
// as stale when disconnected. During a new attempt, only newly received values count.
func (c *catalog) begin() uint64 {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.generation++
	c.active = true
	c.ready = false
	for id, lamp := range c.lamps {
		c.lamps[id] = Lamp{ID: id, LastSeen: lamp.LastSeen}
	}
	return c.generation
}

func (c *catalog) subscribed(gen uint64) bool {
	c.mu.Lock()
	defer c.mu.Unlock()
	if gen != c.generation || !c.active {
		return false
	}
	c.ready = true
	return true
}
func (c *catalog) end(gen uint64) {
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.generation == gen {
		c.active, c.ready = false, false
	}
}

func parseNumber(v string, max int) (int, bool) {
	if v == "" || len(v) > 3 {
		return 0, false
	}
	for _, ch := range v {
		if ch < '0' || ch > '9' {
			return 0, false
		}
	}
	n, err := strconv.Atoi(v)
	return n, err == nil && n <= max
}

func (c *catalog) observe(gen uint64, topic string, payload []byte, retained bool, now time.Time) bool {
	p := strings.Split(topic, "/")
	if len(p) != 4 || p[0] != "lamp" || p[1] != c.group || !lampPattern.MatchString(p[2]) || len(payload) > 128 {
		return false
	}
	c.mu.Lock()
	defer c.mu.Unlock()
	if gen != c.generation || !c.active {
		return false
	}
	lamp, exists := c.lamps[p[2]]
	if !exists {
		if len(c.lamps) >= maxLamps {
			return false
		}
		lamp = Lamp{ID: p[2]}
	}
	v := string(payload)
	live := false
	// An empty retained publication clears a field on the broker.
	// MQTT delivers a retained deletion to live subscribers with RETAIN=0.
	if len(payload) == 0 && !exists {
		return false
	}
	switch p[3] {
	case "status":
		switch v {
		case "":
			lamp.ReportedStatus = nil
			lamp.currentSeen = time.Time{}
		case "online":
			lamp.ReportedStatus = &v
			live = true
		case "away", "offline":
			lamp.ReportedStatus = &v
			lamp.currentSeen = time.Time{}
		default:
			return false
		}
	case "heartbeat":
		if v == "" {
			lamp.currentSeen = time.Time{}
		} else if v != "0" && v != "1" {
			return false
		} else {
			live = true
		}
		// Presence heartbeat only; the PIR activity bit is not kept.
	case "mood":
		if v == "" {
			lamp.Mood = nil
		} else {
			n, ok := parseNumber(v, 120)
			if !ok {
				return false
			}
			lamp.Mood = &n
		}
	case "dnd":
		if v == "" {
			lamp.DND = nil
		} else {
			if v != "0" && v != "1" {
				return false
			}
			b := v == "1"
			lamp.DND = &b
		}
	case "pomodoro":
		if v == "" {
			lamp.Pomodoro = nil
		} else {
			if v != "idle" && v != "break" {
				if !strings.HasPrefix(v, "work:") {
					return false
				}
				if _, ok := parseNumber(strings.TrimPrefix(v, "work:"), 255); !ok {
					return false
				}
			}
			lamp.Pomodoro = &v
		}
	default:
		// Never invent lamps for meeting events, service senders or future extensions.
		return false
	}
	if live && !retained {
		t := now.UTC()
		lamp.LastSeen = &t
		lamp.currentSeen = t
	}
	c.lamps[lamp.ID] = lamp
	return true
}

func (c *catalog) snapshot(now time.Time) Overview {
	c.mu.Lock()
	defer c.mu.Unlock()
	out := Overview{Group: c.group, Connected: c.ready, Lamps: []Lamp{}}
	total := 0
	for _, lamp := range c.lamps {
		lamp.Presence = "unknown"
		switch {
		case !c.ready:
			if lamp.LastSeen != nil || lamp.ReportedStatus != nil || lamp.Pomodoro != nil || lamp.DND != nil || lamp.Mood != nil {
				lamp.Presence = "stale"
			}
		case lamp.ReportedStatus != nil && (*lamp.ReportedStatus == "away" || *lamp.ReportedStatus == "offline"):
			lamp.Presence = *lamp.ReportedStatus
		case !lamp.currentSeen.IsZero() && now.Sub(lamp.currentSeen) >= 0 && now.Sub(lamp.currentSeen) < staleAfter:
			lamp.Presence = "online"
		case !lamp.currentSeen.IsZero() || lamp.LastSeen != nil:
			lamp.Presence = "stale"
		}
		if lamp.Presence == "online" {
			out.Online++
			if lamp.Mood != nil {
				total += *lamp.Mood
				out.MoodCount++
			}
		}
		out.Lamps = append(out.Lamps, lamp)
	}
	if out.MoodCount > 0 {
		avg := total / out.MoodCount
		out.AverageMood = &avg
	}
	sort.Slice(out.Lamps, func(i, j int) bool { return out.Lamps[i].ID < out.Lamps[j].ID })
	return out
}
