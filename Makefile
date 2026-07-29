# Variables to avoid repetition
IMAGE_NAME = ubuntu:22.04
CONTAINER_NAME = edison-builder
WORKSPACE_DIR = $(HOME)/edison-yocto-workspace

.PHONY: help run start stop exec clean

# Default target shows available commands
help:
	@echo "Available commands:"
	@echo "  make run    - Create and run the container for the first time"
	@echo "  make start  - Start the container if it exists but is stopped"
	@echo "  make exec   - Open a new bash session inside the running container"
	@echo "  make stop   - Stop the running container"
	@echo "  make clean  - Stop and remove the container"

# Ensure the workspace directory exists locally, then run the container
run:
	@mkdir -p $(WORKSPACE_DIR)
	docker run -it \
		--name $(CONTAINER_NAME) \
		--privileged \
		-v /dev/bus/usb:/dev/bus/usb \
		-v $(WORKSPACE_DIR):/workspace \
		$(IMAGE_NAME) /bin/bash

# Start the container if it already exists but is stopped
start:
	docker start -ai $(CONTAINER_NAME)

# Open an extra bash terminal into the already running container
exec:
	docker exec -it $(CONTAINER_NAME) /bin/bash

# Stop the container
stop:
	docker stop $(CONTAINER_NAME)

# Stop and completely remove the container
clean:
	@docker stop $(CONTAINER_NAME) 2>/dev/null || true
	@docker rm $(CONTAINER_NAME) 2>/dev/null || true
	@echo "Container $(CONTAINER_NAME) removed."
