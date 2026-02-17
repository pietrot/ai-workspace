# Justfile for dev

# Show this help
@default:
	just --list

# Show this help
help:
  @just --list

# ============================================================================
# Docker Services Commands
# ============================================================================

# Start all Docker containers (postgres, redis, litellm)
up:
	echo "Spinning up containers..."
	docker compose -f local/docker-compose.yml up -d --remove-orphans
	echo "Spinning up containers...done!"
	echo ""
	echo "Services running at:"
	echo "  PostgreSQL: localhost:5433"
	echo "  Redis:      localhost:6380"
	echo "  LiteLLM:    localhost:4000"
	echo "  Ollama:     localhost:11434"

# Stop all Docker containers
down:
	echo "Stopping containers..."
	docker compose -f local/docker-compose.yml stop
	echo "Stopping containers...done!"

# Restart all Docker containers
restart:
	just down
	just up

# Destroy containers (stop and remove)
destroy:
	echo "Destroying containers..."
	docker compose -f local/docker-compose.yml stop
	docker compose -f local/docker-compose.yml rm -f
	echo "Destroying containers...done!"

# List all running containers
ps:
	docker ps

# View logs from all containers
logs:
	docker compose -f local/docker-compose.yml logs -f

# View logs from specific container
logs-db:
	docker logs -f dev-postgres

logs-redis:
	docker logs -f dev-redis

logs-litellm:
	docker logs -f dev-litellm

logs-ollama:
	docker logs -f dev-ollama

# Purge ALL unused or dangling images, containers, volumes, and networks
system-prune:
	docker system prune -a
	docker volume prune

# ============================================================================
# Database Commands
# ============================================================================

# Access PostgreSQL container shell
ssh-db:
	echo "Accessing database container..."
	docker exec -it dev-postgres /bin/bash

# Connect to PostgreSQL with psql
psql:
	docker exec -it dev-postgres psql -U admin -d main_db

# Reset database (WARNING: destroys all data)
db-reset:
	echo "⚠️  WARNING: This will destroy all database data!"
	echo "Press Ctrl+C to cancel, or Enter to continue..."
	@read
	docker compose -f local/docker-compose.yml stop postgres
	docker compose -f local/docker-compose.yml rm -f postgres
	rm -rf local/data/postgresql
	docker compose -f local/docker-compose.yml up -d postgres
	sleep 5
	just migrate
	echo "Database reset complete!"

# ============================================================================
# Redis Commands
# ============================================================================

# Access Redis container shell
ssh-redis:
	echo "Accessing redis container..."
	docker exec -it dev-redis /bin/sh

# Connect to Redis CLI
redis-cli:
	docker exec -it dev-redis redis-cli -a secureme

# Flush Redis cache
redis-flush:
	docker exec -it dev-redis redis-cli -a secureme FLUSHALL

# ============================================================================
# LiteLLM Commands
# ============================================================================

# Check LiteLLM health
litellm-health:
	curl http://localhost:4000/health

# Open LiteLLM UI
litellm-ui:
	open http://localhost:4000/ui

# Restart LiteLLM (useful after config changes)
litellm-restart:
	docker compose -f local/docker-compose.yml restart litellm

# ============================================================================
# Ollama Commands
# ============================================================================

# Pull required Ollama models
ollama-pull:
	echo "Pulling Ollama models..."
	docker exec dev-ollama ollama pull qwen3:latest llama3.2:latest
	echo "Models pulled successfully!"

# List installed Ollama models
ollama-list:
	docker exec dev-ollama ollama list

# Check Ollama health
ollama-health:
	curl http://localhost:11434/

# Restart Ollama
ollama-restart:
	docker compose -f local/docker-compose.yml restart ollama

# ============================================================================
# GCS Emulator Commands
# ============================================================================

# Check GCS emulator health
gcs-health:
	curl -s http://localhost:4443/storage/v1/b | jq

# List buckets in GCS emulator
gcs-list-buckets:
	curl -s http://localhost:4443/storage/v1/b | jq '.items[].name'

# List files in dev bucket
gcs-list-files:
	curl -s http://localhost:4443/storage/v1/b/dev/o | jq '.items[] | {name: .name, size: .size}'

# Restart GCS emulator
gcs-restart:
	docker compose -f local/docker-compose.yml restart gcs-emulator

# ============================================================================
# Data Management
# ============================================================================

# Clear all data volumes (WARNING: destroys all data)
clear-data:
	echo "⚠️  WARNING: This will destroy all data!"
	echo "Press Ctrl+C to cancel, or Enter to continue..."
	@read
	echo "Clearing data..."
	rm -rf local/data/*
	echo "Data cleared!"

# Backup database to file
backup:
	mkdir -p backups
	docker exec dev-postgres pg_dump -U admin main_db > backups/backup-$(date +%Y%m%d-%H%M%S).sql
	echo "Backup created in backups/ directory"

# Restore database from backup file (usage: just restore backups/backup-20240101-120000.sql)
restore BACKUP_FILE:
	cat {{BACKUP_FILE}} | docker exec -i dev-postgres psql -U admin main_db
	echo "Database restored from {{BACKUP_FILE}}"

# ============================================================================
# Setup Commands
# ============================================================================

# Complete setup for new developers
setup:
	echo "🚀 Setting up development environment..."
	echo ""
	echo "Step 1: Starting Docker services..."
	just up
	echo ""
	echo "Step 2: Waiting for services to be ready..."
	sleep 10
	echo ""
	echo "✅ Setup complete!"
	echo ""
	echo "Next steps:"
	echo "  1. Copy .example.env to .env if not already done"
	echo "  2. Configure TEXT_MODEL (ollama-qwen3 is free and already set up)"
	echo "  3. Add your IMAGE_MODEL API key (e.g., GEMINI_API_KEY) or use IMAGE_MODE=placeholder"
	echo ""
	echo "See docs/setup.md for detailed instructions"

# Check if all services are healthy
health:
	echo "Checking service health..."
	echo ""
	echo "PostgreSQL:"
	@docker exec dev-postgres pg_isready -U admin || echo "❌ PostgreSQL not ready"
	echo ""
	echo "Redis:"
	@docker exec dev-redis redis-cli -a secureme ping || echo "❌ Redis not ready"
	echo ""
	echo "LiteLLM:"
	@curl -s http://localhost:4000/health > /dev/null && echo "✅ LiteLLM is healthy" || echo "❌ LiteLLM not ready"
	echo ""
	echo "Ollama:"
	@curl -s http://localhost:11434/ > /dev/null && echo "✅ Ollama is healthy" || echo "❌ Ollama not ready"
