#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "This script must be run as root. Exiting."
    exit 1
fi

SCALE=${1:-1}
BASE=${2:-35000}
CONFIG_FILE="/etc/nginx/sites-available/tvsapp"
PORTS=$(seq $BASE $((BASE + SCALE - 1)))

if [ $BASE -lt 1 ]; then
    echo "Base port must be a positive integer."
    exit 1
fi

if [ $SCALE -lt 1 ]; then
    echo "Scale must be a positive integer."
    exit 1
fi

if [ ! -f "$CONFIG_FILE" ]; then
    echo "Configuration file '$CONFIG_FILE' not found!"
    exit 1
fi

echo "Stopping currently running services from existing upstream..."
CURRENT_PORTS=$(sed -n '/upstream cluster {/,/}/p' "$CONFIG_FILE" | grep -oP 'localhost:\K[0-9]+')

for PORT in $CURRENT_PORTS; do
    SERVICE="tvsapp$PORT.service"
    if systemctl is-active --quiet $SERVICE; then
        echo "Stopping $SERVICE..."
        systemctl stop $SERVICE
    else
        echo "$SERVICE is not running."
    fi
done

echo "Generating new upstream configuration..."
NEW_UPSTREAM="upstream cluster {\n"
for PORT in $PORTS; do
    NEW_UPSTREAM+="    server localhost:$PORT;\n"
done
NEW_UPSTREAM+="}"

echo "Updating Nginx configuration..."
sed -i "/upstream cluster {/,/}/c\\$NEW_UPSTREAM" "$CONFIG_FILE"


CURRENT_PORTS=$(sed -n '/upstream cluster {/,/}/p' "$CONFIG_FILE" | grep -oP 'localhost:\K[0-9]+')
for PORT in $PORTS; do
    SERVICE_NAME="tvsapp@$PORT.service"
    echo "Starting $SERVICE_NAME..."
    systemctl start "$SERVICE_NAME"
done

echo "Restarting Nginx..."
systemctl restart nginx

echo "Script completed successfully."
