package main

import "C"
import (
	"log"
	"strings"
	"time"
	chclient "github.com/jpillora/chisel/client"
	chserver "github.com/jpillora/chisel/server"
)

//export RunChisel
func RunChisel(cArgs *C.char) {
	goString := C.GoString(cArgs)
	args := strings.Fields(goString)

	if len(args) < 2 {
		log.Println("Invalid arguments. Usage: 'client [options]' or 'server [options]'")
		return
	}

	mode := args[0]

	if mode == "client" {
		// Minimum expected: client <server-url> <remote>
		if len(args) < 3 {
			log.Println("Client mode requires a server URL and remote specification.")
			return
		}
		
		config := &chclient.Config{
			Server:    args[1],
			Remotes:   args[2:],
			KeepAlive: 25 * time.Second,
		}

		c, err := chclient.NewClient(config)
		if err != nil {
			log.Printf("Failed to initialize client: %v", err)
			return
		}

		go func() {
			if err := c.Run(); err != nil {
				log.Printf("Client runtime error: %v", err)
			}
		}()

	} else if mode == "server" {
		config := &chserver.Config{
			Reverse: true, // Allows reverse port forwarding connections
		}

		s, err := chserver.NewServer(config)
		if err != nil {
			log.Printf("Failed to initialize server: %v", err)
			return
		}

		// Bind to the port provided (e.g., "8080") or default to "8080"
		port := "8080"
		if len(args) > 1 {
			port = args[1]
		}

		go func() {
			if err := s.Run("0.0.0.0", port); err != nil {
				log.Printf("Server runtime error: %v", err)
			}
		}()
	}

	// Brief pause to ensure goroutine initializes cleanly before unblocking C#
	time.Sleep(50 * time.Millisecond)
}

//export TestMe
func TestMe() {
    println("[+] Go execution runtime successfully hit inside memory space!")
}

func main() {
	// Left empty; required for c-shared buildmode compilation
}