.PHONY: help build up down logs test clean zipkin

help: ## Mostra esta mensagem de ajuda
	@echo "Comandos disponíveis:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

build: ## Build dos containers
	docker-compose build

up: ## Inicia todos os serviços
	docker-compose up -d
	@echo "Aguardando serviços iniciarem..."
	@sleep 5
	@echo "✓ Serviços iniciados!"
	@echo "  - Service A: http://localhost:8080"
	@echo "  - Service B: http://localhost:8081"
	@echo "  - Zipkin UI: http://localhost:9411"

down: ## Para todos os serviços
	docker-compose down

logs: ## Mostra logs de todos os serviços
	docker-compose logs -f

logs-a: ## Mostra logs do Service A
	docker-compose logs -f service-a

logs-b: ## Mostra logs do Service B
	docker-compose logs -f service-b

logs-otel: ## Mostra logs do OTEL Collector
	docker-compose logs -f otel-collector

test: ## Executa testes de requisição
	@chmod +x test-requests.sh
	@./test-requests.sh

zipkin: ## Abre Zipkin no navegador
	@echo "Abrindo Zipkin UI..."
	@xdg-open http://localhost:9411 2>/dev/null || open http://localhost:9411 2>/dev/null || echo "Acesse: http://localhost:9411"

clean: ## Remove containers, volumes e imagens
	docker-compose down -v
	docker-compose rm -f

restart: down up ## Reinicia todos os serviços

rebuild: down build up ## Rebuild e reinicia todos os serviços

status: ## Mostra status dos containers
	docker-compose ps

env: ## Cria arquivo .env a partir do exemplo
	@if [ ! -f .env ]; then \
		cp .env.example .env; \
		echo "✓ Arquivo .env criado. Configure sua WEATHER_API_KEY!"; \
	else \
		echo "✗ Arquivo .env já existe."; \
	fi
