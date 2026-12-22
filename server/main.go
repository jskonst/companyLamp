package main

import (
	"context"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"
)

func demo(ctx context.Context, c *catalog) {
	gen := c.begin()
	c.subscribed(gen)
	seed := func(id, key, value string, retained bool) {
		c.observe(gen, "lamp/"+c.group+"/"+id+"/"+key, []byte(value), retained, time.Now())
	}
	seed("a1b2c3", "status", "online", false)
	seed("a1b2c3", "dnd", "1", true)
	seed("a1b2c3", "mood", "87", true)
	seed("a1b2c3", "pomodoro", "work:20", true)
	seed("d4e5f6", "status", "online", false)
	seed("d4e5f6", "dnd", "0", true)
	seed("d4e5f6", "mood", "62", true)
	seed("d4e5f6", "pomodoro", "break", true)
	seed("0f1e2d", "status", "away", true)
	seed("f0e1d2", "status", "offline", true)
	go func() {
		ticker := time.NewTicker(5 * time.Second)
		defer ticker.Stop()
		defer c.end(gen)
		for {
			select {
			case <-ctx.Done():
				return
			case <-ticker.C:
				seed("a1b2c3", "heartbeat", "0", false)
				seed("d4e5f6", "heartbeat", "0", false)
			}
		}
	}()
}

func main() {
	conf, err := loadConfig()
	if err != nil {
		log.Fatal(err)
	}
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	c := newCatalog(conf.group, conf.expected)
	t := &transport{conf: conf, catalog: c}
	d, err := newDashboard(conf, c, t.wink)
	if err != nil {
		log.Fatal("dashboard initialization failed")
	}
	server := &http.Server{
		Addr: conf.listen, Handler: d,
		ReadHeaderTimeout: 5 * time.Second, ReadTimeout: 8 * time.Second,
		WriteTimeout: 8 * time.Second, IdleTimeout: 30 * time.Second, MaxHeaderBytes: 8192,
	}
	if conf.demo {
		demo(ctx, c)
	} else {
		go t.run(ctx)
	}
	go func() {
		<-ctx.Done()
		shutdown, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		_ = server.Shutdown(shutdown)
	}()
	log.Printf("companyLamp dashboard listening on http://%s", conf.listen)
	if err := server.ListenAndServe(); err != nil && err != http.ErrServerClosed {
		log.Fatal("HTTP listener failed")
	}
}
