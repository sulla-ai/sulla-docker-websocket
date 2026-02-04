# Docker image name
IMAGE_NAME := "sulla-websocket"
DOCKER_USER := "byrdziak"

# Default: show help and list all commands
default:
    @echo "WebSocket Echo Server - Docker Commands"
    @echo "========================================"
    @echo ""
    @just --list --unsorted

# Build the Docker image
build:
    docker build -t {{IMAGE_NAME}}:latest .

# Run the container locally
run:
    docker run -d -p 8080:8080 --name websocketd-echo {{IMAGE_NAME}}:latest

# Run with a local www directory mounted
run-with-www:
    docker run -d -p 8080:8080 -v $(pwd)/www:/www --name websocketd-echo {{IMAGE_NAME}}:latest

# Test the WebSocket endpoint
test:
    #!/usr/bin/env bash
    echo "Testing WebSocket connection..."
    which websocat > /dev/null 2>&1 || echo "Install websocat: cargo install websocat"
    echo "Send a message and see the echo:"
    websocat ws://localhost:8080/ || echo "WebSocket test failed - is the container running?"

# Test with curl (HTTP check)
test-http:
    curl -s http://localhost:8080/ || echo "HTTP check failed - is the container running?"

# Stop the running container
stop:
    docker stop websocketd-echo || true
    docker rm websocketd-echo || true

# Restart the container (use 'build' to rebuild, 'www' to mount www directory)
restart args="":
    #!/usr/bin/env bash
    just stop
    if [[ "{{args}}" == *"build"* ]]; then
        echo "Rebuilding image..."
        just build
    fi
    if [[ "{{args}}" == *"www"* ]]; then
        just run-with-www
    else
        just run
    fi

# View container logs
logs:
    docker logs -f websocketd-echo

# Login to Docker Hub
login:
    docker login

# Tag image for Docker Hub
tag:
    docker tag {{IMAGE_NAME}}:latest {{DOCKER_USER}}/{{IMAGE_NAME}}:latest

# Push to Docker Hub
push: tag
    docker push {{DOCKER_USER}}/{{IMAGE_NAME}}:latest

# Build and push in one command
build-and-push: build login push
    echo "Image built and pushed to {{DOCKER_USER}}/{{IMAGE_NAME}}:latest"

# Clean up
clean:
    docker stop websocketd-echo 2>/dev/null || true
    docker rm websocketd-echo 2>/dev/null || true
    docker rmi {{IMAGE_NAME}}:latest 2>/dev/null || true
    docker rmi {{DOCKER_USER}}/{{IMAGE_NAME}}:latest 2>/dev/null || true
    echo "Cleaned up containers and images"
