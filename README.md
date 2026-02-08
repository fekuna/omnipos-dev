# OmniPOS Docker Development Setup with Air Hot-Reloading

This repository serves as a meta-repository for the OmniPOS microservice architecture.

## Services

| Service                                                 | Description                                 | Repository                                                                     |
| ------------------------------------------------------- | ------------------------------------------- | ------------------------------------------------------------------------------ |
| [omnipos-gateway](../omnipos-gateway)                   | API Gateway and gRPC-Web proxy              | [omnipos-gateway](https://github.com/fekuna/omnipos-gateway)                   |
| [omnipos-user-service](../omnipos-user-service)         | User, Merchant, and Role management         | [omnipos-user-service](https://github.com/fekuna/omnipos-user-service)         |
| [omnipos-product-service](../omnipos-product-service)   | Product, Category, and Inventory management | [omnipos-product-service](https://github.com/fekuna/omnipos-product-service)   |
| [omnipos-order-service](../omnipos-order-service)       | Order processing and management             | [omnipos-order-service](https://github.com/fekuna/omnipos-order-service)       |
| [omnipos-customer-service](../omnipos-customer-service) | Customer profiles and loyalty               | [omnipos-customer-service](https://github.com/fekuna/omnipos-customer-service) |
| [omnipos-store-service](../omnipos-store-service)       | Store and location management               | [omnipos-store-service](https://github.com/fekuna/omnipos-store-service)       |
| [omnipos-audit-service](../omnipos-audit-service)       | Audit logging and history                   | [omnipos-audit-service](https://github.com/fekuna/omnipos-audit-service)       |
| [omnipos-payment-service](../omnipos-payment-service)   | Payment processing integration              | [omnipos-payment-service](https://github.com/fekuna/omnipos-payment-service)   |

## Shared Libraries & Development

| Project                                 | Description                                    | Repository                                                     |
| --------------------------------------- | ---------------------------------------------- | -------------------------------------------------------------- |
| [omnipos-pkg](../omnipos-pkg)           | Shared Go packages and utilities               | [omnipos-pkg](https://github.com/fekuna/omnipos-pkg)           |
| [omnipos-proto](../omnipos-proto)       | Protocol Buffer definitions                    | [omnipos-proto](https://github.com/fekuna/omnipos-proto)       |
| [omnipos-dev](../omnipos-dev)           | Local development environment (Docker Compose) | [omnipos-dev](https://github.com/fekuna/omnipos-dev)           |
| [omnipos-frontend](../omnipos-frontend) | Frontend Web Application                       | [omnipos-frontend](https://github.com/fekuna/omnipos-frontend) |

---

This README explains how to use Docker Compose to run the OmniPOS development environment with hot-reloading support via [Air](https://github.com/cosmtrek/air).

## Prerequisites

- Docker Engine 20.10+
- Docker Compose V2.0+

## Services

The docker-compose setup includes:

1. **postgres** - PostgreSQL 16 database
2. **user-service** - gRPC service for user/merchant management (port 8080)
3. **gateway** - HTTP/gRPC-Gateway service (port 8081)

## Docker Compose Profiles

The setup uses profiles for flexible service management:

| Profile        | Services Included               | Use Case                                      |
| -------------- | ------------------------------- | --------------------------------------------- |
| `infra`        | postgres                        | Run only infrastructure for local development |
| `services`     | postgres, user-service, gateway | Run all services (complete stack)             |
| `user-service` | postgres, user-service          | Run user-service with its dependencies        |
| `gateway`      | postgres, user-service, gateway | Run gateway with all its dependencies         |
| `all`          | All services                    | Run everything (same as services)             |

### Profile Usage Examples

```bash
# Run only infrastructure (postgres)
docker-compose --profile infra up

# Run all services (postgres, user-service, gateway)
docker-compose --profile services up

# Run user-service (automatically includes postgres)
docker-compose --profile user-service up

# Run gateway (automatically includes postgres and user-service)
docker-compose --profile gateway up

# Run everything (same as --profile services)
docker-compose --profile all up

# Note: Dependencies are automatically included in profiles
# When you run gateway, you get postgres + user-service + gateway
```

### Makefile Shortcuts

For convenience, use the provided Makefile:

```bash
# View all available commands
make help

# Quick shortcuts
make all           # Start all services
make infra         # Start only postgres
make services      # Start only app services
make user-service  # Start user-service only
make gateway       # Start gateway only

# View logs
make logs          # All logs
make logs s=gateway  # Specific service logs

# Cleanup
make down          # Stop services
make clean         # Remove everything
```

### Practical Workflow Examples

**Scenario 1: Working on user-service only**

```bash
# Terminal 1: Run postgres in background
make infra-d

# Terminal 2: Run user-service with logs visible
make user-service
# Now edit Go files and see hot-reload in action
```

**Scenario 2: Full stack development**

```bash
# Start all services
make all

# Edit any service code - hot-reload works automatically
```

**Scenario 3: Testing gateway integration**

```bash
# Terminal 1: Run infra and user-service in detached mode
docker-compose --profile infra --profile user-service up -d

# Terminal 2: Run gateway with visible logs
make gateway
```

**Scenario 4: Local service development, Docker for dependencies**

```bash
# Run only infrastructure
make infra-d

# Run your Go services locally using .env configuration
cd ../omnipos-user-service && go run cmd/grpc/main.go
cd ../omnipos-gateway && go run cmd/http/main.go
```

## Quick Start

### 1. Start all services

```bash
cd omnipos-dev
docker-compose --profile all up
```

This will:

- Build Docker images with Air installed
- Start all services with hot-reloading enabled
- Mount source code as volumes for instant code changes

### 2. Start services in detached mode

```bash
docker-compose --profile all up -d
```

### 3. View logs

```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f user-service
docker-compose logs -f gateway
```

### 4. Stop services

```bash
# Stop but keep containers
docker-compose stop

# Stop and remove containers
docker-compose down

# Stop, remove containers, and cleanup volumes
docker-compose down -v
```

## Hot-Reloading

Air automatically detects file changes in your Go source code and rebuilds the services:

1. **Edit any `.go` file** in `omnipos-user-service` or `omnipos-gateway`
2. **Save the file**
3. **Watch the logs** - Air will detect the change, rebuild, and restart the service automatically

Example:

```bash
# Terminal 1: Watch logs
docker-compose logs -f user-service

# Terminal 2: Make changes to code
# Edit /home/fekuna/public_projects/omnipos/omnipos-user-service/cmd/grpc/main.go

# Terminal 1 will show:
# Air detects changes... rebuilding... restarting...
```

## Port Mappings

| Service      | Internal Port | External Port | Description           |
| ------------ | ------------- | ------------- | --------------------- |
| postgres     | 5432          | 5433          | PostgreSQL database   |
| user-service | 8080          | 8080          | gRPC service          |
| gateway      | 8081          | 8081          | HTTP/gRPC-Gateway API |

## Environment Configuration

Each service has two environment files:

- `.env` - For local development (without Docker)
- `.env.docker` - For Docker Compose (uses Docker service names for networking)

**Key differences in `.env.docker`:**

- `POSTGRES_HOST=postgres` (Docker service name)
- `USER_GRPC_ADDR=user-service:8080` (Docker service name for gateway)

## Volume Mounts

The setup uses three types of volumes:

1. **Source code volumes** - Your local code is mounted into containers for hot-reloading
   - `../omnipos-user-service:/app`
   - `../omnipos-gateway:/app`

2. **Go module cache volumes** - Speeds up builds by caching dependencies
   - `go_mod_cache_user`
   - `go_mod_cache_gateway`

3. **Database volume** - Persists PostgreSQL data
   - `postgres_data`

## Running Database Migrations

```bash
# From host machine (if golang-migrate is installed)
cd omnipos-user-service
make migrate_up

# Or from inside the container
docker-compose exec user-service sh
# Inside container:
# You'll need to install golang-migrate or run migrations via your app
```

## Rebuilding Services

If you change dependencies (go.mod) or Dockerfile:

```bash
# Rebuild all services
docker-compose build

# Rebuild specific service
docker-compose build user-service

# Rebuild and restart
docker-compose up --build
```

## Troubleshooting

### Service won't start / crashes immediately

Check the logs:

```bash
docker-compose logs user-service
docker-compose logs gateway
```

### Database connection errors

Ensure postgres is healthy:

```bash
docker-compose ps
# postgres should show "healthy"
```

### Air not detecting changes

1. Check if the file is in an excluded directory (vendor, tmp, etc.)
2. Verify volume mounts are working: `docker-compose exec user-service ls -la /app`
3. Check Air logs in the service output

### Port already in use

If ports 5433, 8080, or 8081 are already in use, modify `docker-compose.yaml`:

```yaml
ports:
  - "8090:8080" # Use external port 8090 instead
```

## Production Builds

For production, you'll want to:

1. Create `Dockerfile` (without Air) with multi-stage builds
2. Use production environment variables
3. Remove volume mounts for source code
4. Use proper secrets management

## Cross-Platform Compatibility

This Docker setup works on:

- ✅ Linux
- ✅ macOS (Intel and Apple Silicon)
- ✅ Windows (with WSL2 recommended)

Docker provides OS-level abstraction, ensuring consistent development experience across all platforms.
