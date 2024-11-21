#!/bin/bash

CONFIG_FILE="/etc/nginx/sites-available/tvsapp"
UPSTREAM_NAME="cluster"
NGINX_ENDPOINT="http://localhost:44444"

if [ ! -f "$CONFIG_FILE" ]; then
    echo "Nginx configuration file '$CONFIG_FILE' not found!"
    exit 1
fi

if systemctl is-active --quiet nginx; then
    NGINX_STATUS="Nginx: active"
else
    NGINX_STATUS="Nginx: inactive"
fi

WEB_APP_PORTS=$(awk "/upstream $UPSTREAM_NAME {/,/}/" "$CONFIG_FILE" | grep -oP 'localhost:\K[0-9]+')

if [ -z "$WEB_APP_PORTS" ]; then
    echo "No web applications found in the 'upstream $UPSTREAM_NAME' block of '$CONFIG_FILE'."
    exit 1
fi

RUNNING_COUNT=0
TOTAL_COUNT=0
WEB_APPS_DETAILS=""

for PORT in $WEB_APP_PORTS; do
    SERVICE_NAME="tvsapp@$PORT"
    TOTAL_COUNT=$((TOTAL_COUNT + 1))
    WEB_APPS_DETAILS+="\t • "
    if systemctl is-active --quiet "$SERVICE_NAME"; then
        WEB_APPS_DETAILS+="$SERVICE_NAME: active\n"
        RUNNING_COUNT=$((RUNNING_COUNT + 1))
    else
        WEB_APPS_DETAILS+="$SERVICE_NAME: inactive\n"
    fi
done

WEB_APPS_SUMMARY="Web Apps Running: $RUNNING_COUNT/$TOTAL_COUNT"

DB_STATUS="Database (elasticsearch): "
if systemctl is-active --quiet elasticsearch; then
    DB_STATUS+="active"
else
    DB_STATUS+="inactive"
fi

if [[ "$NGINX_STATUS" == "Nginx: active" && "$RUNNING_COUNT" -gt 1 ]]; then
    echo "Testing Nginx load balancing..."
    BALANCING_RESULTS=$(seq 32 | xargs -I{} curl -s "$NGINX_ENDPOINT/" | grep "PORT" |
        sed "s/<\/\?[a-z]\+>//g" | sed "s/^[[:space:]]*//" | sort | uniq -c)
    echo "Load Balancing Test Results:"
    echo "$BALANCING_RESULTS"
else
    echo "Load balancing test skipped (either Nginx is inactive or not enough running web apps)."
fi

echo "$NGINX_STATUS"
echo "$DB_STATUS"
echo "$WEB_APPS_SUMMARY"
echo -e "$WEB_APPS_DETAILS"
