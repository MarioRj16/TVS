#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "This script must be run as root. Exiting."
    exit 1
fi

CONFIG_FILE="tvsapp"
UPSTREAM_NAME="cluster"
DELTA=${1:-1}

if [ ! -L "/etc/nginx/sites-enabled/$CONFIG_FILE" ]; then
    echo "The site '$CONFIG_FILE' is not enabled. Exiting without making changes."
    exit 1
fi

if [ ! -f "/etc/nginx/sites-available/$CONFIG_FILE" ]; then
    echo "Configuration file '/etc/nginx/sites-available/$CONFIG_FILE' not found!"
    exit 1
fi

if [ "$DELTA" -lt 1 ]; then
    echo "The number of servers to add must be a positive integer."
    exit 1
fi

LAST_PORT=$(awk "/upstream $UPSTREAM_NAME {/,/}/" "/etc/nginx/sites-available/$CONFIG_FILE" | grep -oP 'localhost:\K[0-9]+' | tail -n 1)

if [ -z "$LAST_PORT" ]; then
    echo "No existing servers found in the 'upstream $UPSTREAM_NAME' block. Starting from port 3500."
    LAST_PORT=3499
fi

NEW_SERVERS=""
NEW_PORTS=""
for ((i = 1; i <= DELTA; i++)); do
    NEXT_PORT=$((LAST_PORT + i))
    NEW_SERVERS+="    server localhost:$NEXT_PORT;\n"
    NEW_PORTS+="$NEXT_PORT "
done

# Update the upstream block with the new servers
sed -i "/upstream $UPSTREAM_NAME {/,/}/s/}/$NEW_SERVERS}/" "/etc/nginx/sites-available/$CONFIG_FILE"

# Start the services for the new ports
for PORT in $NEW_PORTS; do
    # Assuming your services are named like "service-name-port" (adjust as needed)
    SERVICE_NAME="tvsapp@$PORT"
    echo "Starting service for port $PORT..."
    systemctl start "$SERVICE_NAME"
done

# Reload Nginx to apply changes
echo "Reloading Nginx..."
systemctl reload nginx

echo "Added $DELTA server(s) to the 'upstream $UPSTREAM_NAME' block in /etc/nginx/sites-available/$CONFIG_FILE, and started corresponding services."
