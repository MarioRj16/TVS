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
    echo "The number of servers to remove must be a positive integer."
    exit 1
fi

TOTAL_SERVERS=$(awk "/upstream $UPSTREAM_NAME {/,/}/" "/etc/nginx/sites-available/$CONFIG_FILE" | grep -oP 'localhost:\K[0-9]+' | wc -l)

if [ "$TOTAL_SERVERS" -eq 0 ]; then
    echo "No servers found in the 'upstream $UPSTREAM_NAME' block."
    exit 1
fi

SERVERS_TO_KEEP=$((TOTAL_SERVERS - DELTA))

if [ "$SERVERS_TO_KEEP" -lt 1 ]; then
    echo "Cannot remove $DELTA server(s). Only $TOTAL_SERVERS server(s) are available."
    exit 1
fi

PORTS_TO_REMOVE=$(awk "/upstream $UPSTREAM_NAME {/,/}/" "/etc/nginx/sites-available/$CONFIG_FILE" \
    | grep -oP 'localhost:\K[0-9]+' \
    | tail -n "$DELTA")

for PORT in $PORTS_TO_REMOVE; do
    SERVICE_NAME="tvsapp@$PORT"
    echo "Stopping service for port $PORT..."
    systemctl stop "$SERVICE_NAME"
done

NEW_UPSTREAM=$(awk "/upstream $UPSTREAM_NAME {/,/}/" "/etc/nginx/sites-available/$CONFIG_FILE" \
    | grep -oP 'localhost:\K[0-9]+' \
    | head -n "$SERVERS_TO_KEEP" \
    | awk '{print "    server localhost:" $0 ";"}' \
    | sed ':a;N;$!ba;s/\n/\\n/g')

sed -i "/upstream $UPSTREAM_NAME {/,/}/c\\upstream $UPSTREAM_NAME {\n$NEW_UPSTREAM\n}" "/etc/nginx/sites-available/$CONFIG_FILE"

echo "Reloading Nginx..."
systemctl reload nginx

echo "Removed $DELTA server(s) from the 'upstream $UPSTREAM_NAME' block in /etc/nginx/sites-available/$CONFIG_FILE."
