# Docker image name
IMAGE_NAME := "sulla-websocket"
DOCKER_USER := "byrdziak"

# Default: show help
default:
	@just --list --unsorted

# Build image
build:
	docker build -t {{IMAGE_NAME}}:latest .

# Run locally (maps host 8080 → container 8080)
run:
	docker run -d -p 8080:8080 --name ws-broadcast {{IMAGE_NAME}}:latest

# Run with volume if you add static files later
run-with-www:
	docker run -d -p 8080:8080 -v $(pwd)/www:/app/www --name ws-broadcast {{IMAGE_NAME}}:latest

# Test broadcast (use websocat or your HTML tester)
test:
	#!/usr/bin/env bash
	echo "Testing broadcast server..."
	which websocat >/dev/null 2>&1 || echo "Install websocat: cargo install websocat"
	echo "Connect & send → open second terminal/tab and connect again to verify broadcast"
	websocat ws://localhost:8080/

# Quick HTTP check (ws lib doesn't serve HTTP, so expect connection refused or empty)
test-http:
	curl -s http://localhost:8080/ || echo "No HTTP endpoint (normal for pure WS)"

# Logs
logs:
	docker logs -f ws-broadcast

# Stop & remove
stop:
	docker stop ws-broadcast || true
	docker rm ws-broadcast || true

# Restart (with optional build)
restart args="":
	#!/usr/bin/env bash
	just stop
	[[ "{{args}}" == *"build"* ]] && just build
	just run

# Docker Hub push flow
login:
	docker login

tag:
	docker tag {{IMAGE_NAME}}:latest {{DOCKER_USER}}/{{IMAGE_NAME}}:latest

push: tag
	docker push {{DOCKER_USER}}/{{IMAGE_NAME}}:latest

build-and-push: build login push
	@echo "Pushed {{DOCKER_USER}}/{{IMAGE_NAME}}:latest"

# Clean
clean:
	docker stop ws-broadcast 2>/dev/null || true
	docker rm ws-broadcast 2>/dev/null || true
	docker rmi {{IMAGE_NAME}}:latest 2>/dev/null || true
	docker rmi {{DOCKER_USER}}/{{IMAGE_NAME}}:latest 2>/dev/null || true
	@echo "Cleaned"