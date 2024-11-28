package main

import (
	"fmt"
	"net"
	"os"
	"strings"
)

const socketPath = "/run/isel/tvsctld/request"

func main() {
	if len(os.Args) < 2 {
		fmt.Println("Usage: tvsctl <command>")
		os.Exit(1)
	}

	command := strings.Join(os.Args[1:], " ")

	conn, err := net.Dial("unix", socketPath)
	if err != nil {
		fmt.Println("Error connecting to socket:", err)
		os.Exit(1)
	}
	defer conn.Close()

	_, err = conn.Write([]byte(command + "\n"))
	if err != nil {
		fmt.Println("Error sending command:", err)
		os.Exit(1)
	}

	buf := make([]byte, 4096)
	n, err := conn.Read(buf)
	if err != nil && err.Error() != "EOF" {
		fmt.Println("Error reading response:", err)
		os.Exit(1)
	}

	fmt.Print(string(buf[:n]))
}
