#!/bin/bash

# Config
APP_NAME="lyric_api"
LOG_FILE="deployment_logs/deployments.log"
HEALTH_URL="http://localhost:8000/health"

# Function to check health
check_health() {
    STATUS=$(curl -s -o /dev/null -w "%{http_code}" $HEALTH_URL)
    if [ "$STATUS" -eq 200 ]; then
        return 0
    else
        return 1
    fi
}

# Function to get last successful version
last_good_version() {
    tail -n 1 $LOG_FILE | awk '{print $2}'
}

# Function to rollback
rollback() {
    echo "Health check failed! Rolling back safely..."
    LAST_VERSION=$(last_good_version)
    echo "Rolling back to version $LAST_VERSION"
    
    docker stop $APP_NAME
    docker rm $APP_NAME
    docker run -d --name $APP_NAME -p 8000:8000 $APP_NAME:$LAST_VERSION
}

# Deploy new version
NEW_VERSION=$1
echo "$(date) $NEW_VERSION" >> $LOG_FILE

# Build & run
docker compose build --build-arg VERSION=$NEW_VERSION
docker compose up -d

sleep 5

if ! check_health; then
    rollback
else
    echo "Deployment $NEW_VERSION successful!"
fi
