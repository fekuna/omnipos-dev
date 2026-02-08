.PHONY: help up down logs ps build clean all infra services user-service gateway

# Default target
help:
	@echo "OmniPOS Docker Compose Commands"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Available targets:"
	@echo "  all           - Start all services (postgres, user-service, gateway)"
	@echo "  infra         - Start only infrastructure (postgres)"
	@echo "  services      - Start only application services (user-service, gateway)"
	@echo "  user-service  - Start only user-service (and postgres)"
	@echo "  gateway       - Start only gateway (and dependencies)"
	@echo ""
	@echo "  up            - Start all services (same as 'all')"
	@echo "  down          - Stop and remove all containers"
	@echo "  logs          - View logs for all running services"
	@echo "  ps            - List running containers"
	@echo "  build         - Rebuild all Docker images"
	@echo "  clean         - Remove all containers, volumes, and images"
	@echo ""
	@echo "Examples:"
	@echo "  make infra              # Run only postgres"
	@echo "  make services           # Run only app services"
	@echo "  make user-service       # Run user-service only"
	@echo "  make logs               # View all logs"
	@echo "  make logs s=gateway     # View gateway logs only"

# Start all services
all:
	docker-compose --profile all up

up: all

# Start only infrastructure
infra:
	docker-compose --profile infra up

# Start only application services
services:
	docker-compose --profile services up

# Start only user-service
user-service:
	docker-compose --profile user-service up

# Start only gateway
# Start only gateway
gateway:
	docker-compose --profile gateway up

# Start only product-service
product-service:
	docker-compose --profile product-service up


# Stop and remove containers
down:
	docker-compose --profile all down

# View logs (use 's=service-name' to view specific service)
logs:
	@if [ -z "$(s)" ]; then \
		docker-compose --profile all logs -f; \
	else \
		docker-compose --profile all logs -f $(s); \
	fi

# List running containers
ps:
	docker-compose ps

# Rebuild all images
build:
	docker-compose --profile all build

# Clean everything (containers, volumes, images)
clean:
	docker-compose --profile all down --remove-orphans

# Start all services in detached mode
up-d:
	docker-compose --profile all up -d

# Start infra in detached mode
infra-d:
	docker-compose --profile infra up -d

# Start services in detached mode
services-d:
	docker-compose --profile services up -d
