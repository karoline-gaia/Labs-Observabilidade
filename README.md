# Sistema de Temperatura por CEP com OpenTelemetry e Zipkin

Sistema distribuído em Go que recebe um CEP brasileiro, identifica a cidade e retorna o clima atual (temperatura em Celsius, Fahrenheit e Kelvin) com rastreamento distribuído usando OpenTelemetry e Zipkin.

## Arquitetura

O sistema é composto por dois serviços:

- **Service A**: Responsável pela validação do input (CEP)
- **Service B**: Responsável pela orquestração (busca de CEP e clima)
- **OpenTelemetry Collector**: Coleta e processa traces
- **Zipkin**: Visualização de traces distribuídos

## Requisitos

- Docker
- Docker Compose
- Chave de API do WeatherAPI (gratuita)

## Configuração

1. Clone o repositório e navegue até o diretório do projeto

2. Obtenha uma chave de API gratuita do WeatherAPI:
   - Acesse https://www.weatherapi.com/
   - Crie uma conta gratuita
   - Copie sua API Key

3. Crie um arquivo `.env` na raiz do projeto:
```bash
cp .env.example .env
```

4. Edite o arquivo `.env` e adicione sua chave de API:
```
WEATHER_API_KEY=sua_chave_aqui
```

## Como Executar

### Opção 1: Usando Makefile (Recomendado)

```bash
# Criar arquivo .env
make env

# Editar .env e adicionar sua WEATHER_API_KEY

# Iniciar serviços
make up

# Executar testes
make test

# Ver logs
make logs

# Parar serviços
make down
```

Para ver todos os comandos disponíveis:
```bash
make help
```

### Opção 2: Usando Docker Compose diretamente

1. Build e inicialização dos serviços:
```bash
docker-compose up --build
```

2. Os serviços estarão disponíveis em:
   - Service A: http://localhost:8080
   - Service B: http://localhost:8081
   - Zipkin UI: http://localhost:9411

## Testando a Aplicação

### Caso de Sucesso

```bash
curl -X POST http://localhost:8080/cep \
  -H "Content-Type: application/json" \
  -d '{"cep": "01310100"}'
```

Resposta esperada (200 OK):
```json
{
  "city": "São Paulo",
  "temp_C": 28.5,
  "temp_F": 83.3,
  "temp_K": 301.5
}
```

### CEP Inválido (formato incorreto)

```bash
curl -X POST http://localhost:8080/cep \
  -H "Content-Type: application/json" \
  -d '{"cep": "123"}'
```

Resposta esperada (422 Unprocessable Entity):
```json
{
  "message": "invalid zipcode"
}
```

### CEP Não Encontrado

```bash
curl -X POST http://localhost:8080/cep \
  -H "Content-Type: application/json" \
  -d '{"cep": "99999999"}'
```

Resposta esperada (404 Not Found):
```json
{
  "message": "can not find zipcode"
}
```

## Visualizando Traces no Zipkin

1. Acesse http://localhost:9411
2. Clique em "Run Query" para ver todos os traces
3. Clique em um trace específico para ver detalhes
4. Você verá:
   - Span do Service A (validação e forwarding)
   - Span do Service B (busca de CEP e clima)
   - Tempo de resposta de cada operação
   - Propagação de contexto entre serviços

## Estrutura do Projeto

```
.
├── service-a/              # Serviço A - Validação de input
│   ├── main.go
│   ├── go.mod
│   ├── go.sum
│   └── Dockerfile
├── service-b/              # Serviço B - Orquestração
│   ├── main.go
│   ├── go.mod
│   ├── go.sum
│   └── Dockerfile
├── otel-collector-config.yaml
├── docker-compose.yml
├── .env.example
└── README.md
```

## Funcionalidades Implementadas

### Service A
- ✅ Validação de CEP (8 dígitos, string)
- ✅ Encaminhamento para Service B via HTTP
- ✅ Retorno de erros apropriados (422 para CEP inválido)
- ✅ Instrumentação OpenTelemetry com spans

### Service B
- ✅ Recebimento de CEP válido
- ✅ Busca de localização via ViaCEP API
- ✅ Busca de temperatura via WeatherAPI
- ✅ Conversão de temperaturas (C, F, K)
- ✅ Retorno de erros apropriados (422, 404)
- ✅ Instrumentação OpenTelemetry com spans

### OpenTelemetry + Zipkin
- ✅ Tracing distribuído entre Service A e Service B
- ✅ Spans para medir tempo de busca de CEP
- ✅ Spans para medir tempo de busca de temperatura
- ✅ Propagação de contexto entre serviços
- ✅ Exportação de traces para Zipkin

## Parando os Serviços

```bash
docker-compose down
```

Para remover volumes também:
```bash
docker-compose down -v
```

## Troubleshooting

### Erro de conexão com OTEL Collector
- Verifique se todos os containers estão rodando: `docker-compose ps`
- Verifique os logs: `docker-compose logs otel-collector`

### Erro ao buscar clima
- Verifique se a chave de API está configurada corretamente no `.env`
- Verifique os logs do Service B: `docker-compose logs service-b`

### CEP não encontrado
- Certifique-se de usar um CEP válido brasileiro
- Alguns CEPs podem não existir na base do ViaCEP

## APIs Utilizadas

- **ViaCEP**: https://viacep.com.br/ - Busca de endereços por CEP
- **WeatherAPI**: https://www.weatherapi.com/ - Dados meteorológicos

## Tecnologias

- Go 1.21
- OpenTelemetry
- Zipkin
- Docker & Docker Compose
- ViaCEP API
- WeatherAPI
