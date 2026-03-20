.PHONY: help build up down restart logs clean shell test health

# Default target
help:
	@echo "Comandos disponíveis:"
	@echo "  make build    - Constrói a imagem Docker"
	@echo "  make up       - Sobe os containers em background"
	@echo "  make down     - Para e remove os containers"
	@echo "  make restart  - Reinicia os containers"
	@echo "  make logs     - Mostra os logs em tempo real"
	@echo "  make clean    - Remove containers, imagens e volumes"
	@echo "  make shell    - Acessa o shell do container"
	@echo "  make test     - Executa testes de saúde"
	@echo "  make health   - Verifica saúde dos serviços"
	@echo "  make dev      - Sobe para desenvolvimento com logs"

# Build Docker image
build:
	@echo "🔨 Construindo imagem Docker..."
	docker-compose build

# Start containers in background
up:
	@echo "🚀 Subindo containers..."
	docker-compose up -d --build --force-recreate
	@echo "✅ Containers rodando. Acesse: http://localhost:8000"

# Stop and remove containers
down:
	@echo "⏹️  Parando containers..."
	docker-compose down

# Restart containers
restart: down up
	@echo "🔄 Containers reiniciados"

# Show logs
logs:
	@echo "📋 Mostrando logs..."
	docker-compose logs -f

# Clean up everything
clean:
	@echo "🧹 Limpando ambiente Docker..."
	docker-compose down -v --rmi all --remove-orphans
	docker system prune -f
	@echo "✅ Limpeza concluída"

# Access container shell
shell:
	@echo "🐚 Acessando shell do container..."
	docker-compose exec agno-agent /bin/bash

# Run health checks
health:
	@echo "🏥 Verificando saúde dos serviços..."
	@curl -f http://localhost:8000/health 2>/dev/null && echo "✅ API saudável" || echo "❌ API não está respondendo"
	@docker-compose ps

# Test the setup
test: build up health
	@echo "🧪 Testando configuração..."
	@sleep 5
	@make health

# Development mode with logs
dev: build
	@echo "🛠️  Iniciando modo desenvolvimento..."
	docker-compose up

# Quick restart without rebuild
quick-restart:
	@echo "⚡ Reinício rápido..."
	docker-compose restart

# View container status
status:
	@echo "📊 Status dos containers:"
	docker-compose ps

# Access database
db:
	@echo "💿 Acessando banco de dados..."
	docker-compose exec agno-agent sqlite3 agno.db

# Export database
export-db:
	@echo "📤 Exportando banco de dados..."
	docker-compose exec agno-agent cp agno.db /app/data/agno_$(shell date +%Y%m%d_%H%M%S).db
	@echo "✅ Banco exportado para ./data/"

# Install dependencies locally
install:
	@echo "📦 Instalando dependências locais..."
	pip install -r requirements.txt

# Run locally without Docker
local:
	@echo "🏠 Rodando localmente..."
	@if [ ! -f .env ]; then echo "❌ Crie um arquivo .env primeiro"; exit 1; fi
	@source .env && python main.py

# Production deployment
deploy-prod:
	@echo "🚀 Deploy para produção..."
	docker-compose --profile production up -d --build

# Backup data
backup:
	@echo "💾 Fazendo backup dos dados..."
	mkdir -p ./backups
	docker-compose exec agno-agent tar -czf /app/data/backup_$(shell date +%Y%m%d_%H%M%S).tar.gz /app/agno.db
	cp ./data/backup_*.tar.gz ./backups/
	@echo "✅ Backup salvo em ./backups/"
