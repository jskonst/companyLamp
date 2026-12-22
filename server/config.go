package main

import (
	"fmt"
	"net"
	"net/url"
	"os"
	"strconv"
	"strings"
)

type config struct {
	group, listen, password, broker, user, brokerPassword string
	expected                                              []string
	demo, wink                                            bool
}

func envFlag(key string) (bool, error) {
	switch os.Getenv(key) {
	case "", "0":
		return false, nil
	case "1":
		return true, nil
	default:
		return false, fmt.Errorf("%s must be 0 or 1", key)
	}
}

func loadConfig() (config, error) {
	c := config{
		group: os.Getenv("LAMP_GROUP"), listen: os.Getenv("LAMP_LISTEN"),
		password: os.Getenv("LAMP_HTTP_PASSWORD"), broker: os.Getenv("LAMP_MQTT_URL"),
		user: os.Getenv("LAMP_MQTT_USER"), brokerPassword: os.Getenv("LAMP_MQTT_PASSWORD"),
	}
	var err error
	if c.demo, err = envFlag("LAMP_DEMO"); err != nil {
		return c, err
	}
	if c.wink, err = envFlag("LAMP_ENABLE_WINK"); err != nil {
		return c, err
	}
	if c.listen == "" {
		c.listen = "127.0.0.1:8080"
	}
	if c.group == "" && c.demo {
		c.group = "demo"
	}
	if !groupPattern.MatchString(c.group) {
		return c, fmt.Errorf("LAMP_GROUP: expected 1–20 letters, digits or hyphen")
	}
	if len(c.password) < 16 {
		return c, fmt.Errorf("LAMP_HTTP_PASSWORD: set a password of at least 16 characters")
	}
	host, port, err := net.SplitHostPort(c.listen)
	if err != nil || net.ParseIP(host) == nil || !net.ParseIP(host).IsLoopback() {
		return c, fmt.Errorf("LAMP_LISTEN must be a loopback IP and port")
	}
	if n, e := strconv.Atoi(port); e != nil || n < 1 || n > 65535 {
		return c, fmt.Errorf("LAMP_LISTEN port is invalid")
	}
	if s := os.Getenv("LAMP_EXPECTED_IDS"); s != "" {
		seen := map[string]bool{}
		for _, id := range strings.Split(s, ",") {
			id = strings.TrimSpace(id)
			if !lampPattern.MatchString(id) || seen[id] || len(c.expected) >= maxLamps {
				return c, fmt.Errorf("LAMP_EXPECTED_IDS: use unique six-digit lowercase hex IDs, up to 256")
			}
			seen[id] = true
			c.expected = append(c.expected, id)
		}
	}
	if c.demo {
		if c.wink || c.broker != "" || c.user != "" || c.brokerPassword != "" {
			return c, fmt.Errorf("demo is isolated: unset MQTT configuration and wink")
		}
		return c, nil
	}
	u, err := url.Parse(c.broker)
	if err != nil || u.Hostname() == "" || u.Port() == "" || u.User != nil || u.RawQuery != "" ||
		u.Fragment != "" || u.Path != "" || (u.Scheme != "tcp" && u.Scheme != "ssl") {
		return c, fmt.Errorf("LAMP_MQTT_URL: use ssl://host:port or tcp://loopback:port (no credentials in URL)")
	}
	if n, e := strconv.Atoi(u.Port()); e != nil || n < 1 || n > 65535 {
		return c, fmt.Errorf("LAMP_MQTT_URL port is invalid")
	}
	ip := net.ParseIP(u.Hostname())
	local := ip != nil && ip.IsLoopback()
	if u.Scheme == "tcp" && !local {
		return c, fmt.Errorf("plain MQTT allowed only on loopback; use TLS or a local tunnel")
	}
	if (c.user == "") != (c.brokerPassword == "") || (!local && c.user == "") {
		return c, fmt.Errorf("set LAMP_MQTT_USER and LAMP_MQTT_PASSWORD together; required for a remote broker")
	}
	return c, nil
}
