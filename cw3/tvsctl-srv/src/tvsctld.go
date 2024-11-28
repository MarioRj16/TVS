package main

import (
	"bufio"
	"fmt"
	"net"
	"os"
	"os/exec"
	"strings"
)

var commandMap = map[string]string{
	"reset":    "/opt/isel/tvs/tvsapp/scripts/tvsapp-reset.sh",
	"inc":      "/opt/isel/tvs/tvsapp/scripts/tvsapp-inc.sh",
	"dec":      "/opt/isel/tvs/tvsapp/scripts/tvsapp-dec.sh",
	"stop":     "/opt/isel/tvs/tvsapp/scripts/tvsapp-stop.sh",
	"stop -db": "/opt/isel/tvs/tvsapp/scripts/tvsapp-stop.sh -db",
	"start":    "/opt/isel/tvs/tvsapp/scripts/tvsapp-start.sh",
	"status":   "/opt/isel/tvs/tvsapp/scripts/tvsapp-status.sh",
}

func handleRequest(conn net.Conn) {
	defer conn.Close()

	reader := bufio.NewReader(conn)
	commandLine, err := reader.ReadString('\n')
	if err != nil {
		fmt.Fprintln(conn, "Error reading command:", err)
		return
	}
	commandLine = strings.TrimSpace(commandLine)

	parts := strings.SplitN(commandLine, " ", 2)
	command := parts[0]
	args := ""
	if len(parts) > 1 {
		args = parts[1]
	}

	baseScript, ok := commandMap[command]
	if !ok {
		fmt.Fprintln(conn, "Unknown command:", command)
		return
	}

	script := baseScript
	if args != "" {
		script = fmt.Sprintf("%s %s", baseScript, args)
	}

	cmd := exec.Command("bash", "-c", script)
	output, err := cmd.CombinedOutput()
	if err != nil {
		fmt.Fprintf(conn, "Error executing command: %s\n", err)
	}
	fmt.Fprint(conn, string(output))

	conn.(*net.UnixConn).CloseWrite()
}

func main() {
	listener, err := net.FileListener(os.NewFile(3, "unix"))
	if err != nil {
		fmt.Println("Error using systemd socket:", err)
		os.Exit(1)
	}
	defer listener.Close()

	for {
		conn, err := listener.Accept()
		if err != nil {
			fmt.Println("Error accepting connection:", err)
			continue
		}
		go handleRequest(conn)
	}
}
