# Guia Rápido de Inicialização

## Passo 1: Configurar a API Key

1. Obtenha uma chave gratuita em https://www.weatherapi.com/
2. Crie o arquivo `.env`:
```bash
cp .env.example .env
```
3. Edite `.env` e adicione sua chave:
```
WEATHER_API_KEY=sua_chave_aqui
```

## Passo 2: Iniciar os Serviços

```bash
docker-compose up --build
```

Aguarde até ver as mensagens:
- `Service A starting on port 8080`
- `Service B starting on port 8081`

## Passo 3: Testar

Execute o script de testes:
```bash
./test-requests.sh
```

Ou teste manualmente:
```bash
curl -X POST http://localhost:8080/cep \
  -H "Content-Type: application/json" \
  -d '{"cep": "01310100"}'
```

## Passo 4: Visualizar Traces

Abra no navegador: http://localhost:9411

Clique em "Run Query" para ver os traces distribuídos.

## Endpoints Disponíveis

- **Service A**: http://localhost:8080/cep
- **Service B**: http://localhost:8081/weather (uso interno)
- **Zipkin UI**: http://localhost:9411
- **OTEL Collector**: localhost:4317 (gRPC), localhost:4318 (HTTP)

## Exemplos de CEPs para Teste

- `01310100` - São Paulo, SP
- `20040020` - Rio de Janeiro, RJ
- `30130100` - Belo Horizonte, MG
- `29902555` - Linhares, ES
- `80010000` - Curitiba, PR

## Parar os Serviços

```bash
docker-compose down
```
