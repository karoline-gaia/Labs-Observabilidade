# Arquitetura do Sistema

## Visão Geral

Sistema distribuído de consulta de temperatura por CEP com rastreamento distribuído usando OpenTelemetry e Zipkin.

## Componentes

### 1. Service A (Input Validation)
**Porta**: 8080  
**Responsabilidades**:
- Receber requisições POST com CEP
- Validar formato do CEP (8 dígitos numéricos)
- Encaminhar requisições válidas para o Service B
- Retornar erros apropriados (422 para CEP inválido)

**Endpoint**: `POST /cep`

**Spans OpenTelemetry**:
- `handleCEP`: Span principal da requisição
- `validateCEP`: Span de validação
- `forwardToServiceB`: Span de comunicação com Service B

### 2. Service B (Weather Orchestration)
**Porta**: 8081  
**Responsabilidades**:
- Receber CEP do Service A
- Buscar dados de localização via ViaCEP API
- Buscar dados de temperatura via WeatherAPI
- Converter temperaturas (C → F, C → K)
- Retornar resposta formatada

**Endpoint**: `POST /weather`

**Spans OpenTelemetry**:
- `handleWeather`: Span principal da requisição
- `fetchCEPData`: Span de busca no ViaCEP
- `fetchWeatherData`: Span de busca no WeatherAPI
- `calculateTemperatures`: Span de cálculo de conversões

### 3. OpenTelemetry Collector
**Portas**: 4317 (gRPC), 4318 (HTTP)  
**Responsabilidades**:
- Receber traces dos serviços via OTLP
- Processar traces em batch
- Exportar para Zipkin
- Logging de traces para debug

### 4. Zipkin
**Porta**: 9411  
**Responsabilidades**:
- Armazenar traces
- Fornecer UI para visualização
- Análise de latência e dependências

## Fluxo de Dados

```
Cliente
  ↓
  POST /cep {"cep": "01310100"}
  ↓
Service A (porta 8080)
  ↓ [validação]
  ↓
  POST /weather {"cep": "01310100"}
  ↓
Service B (porta 8081)
  ↓ [busca CEP]
  ↓
ViaCEP API
  ↓ [retorna localidade]
  ↓
Service B
  ↓ [busca clima]
  ↓
WeatherAPI
  ↓ [retorna temperatura]
  ↓
Service B
  ↓ [converte temperaturas]
  ↓
  {"city": "São Paulo", "temp_C": 28.5, "temp_F": 83.3, "temp_K": 301.5}
  ↓
Service A
  ↓
Cliente
```

## Fluxo de Traces

```
Service A
  ↓ [gRPC OTLP]
  ↓
OTEL Collector
  ↓ [HTTP]
  ↓
Zipkin

Service B
  ↓ [gRPC OTLP]
  ↓
OTEL Collector
  ↓ [HTTP]
  ↓
Zipkin
```

## Propagação de Contexto

O contexto de trace é propagado entre Service A e Service B usando:
- **W3C Trace Context**: Headers HTTP padrão
- **Baggage**: Metadados adicionais

Headers propagados:
- `traceparent`: Identificador do trace e span
- `tracestate`: Estado adicional do trace

## Códigos de Resposta HTTP

### Service A
- `200 OK`: CEP válido, resposta do Service B retornada
- `422 Unprocessable Entity`: CEP com formato inválido
- `404 Not Found`: CEP não encontrado (do Service B)
- `500 Internal Server Error`: Erro de comunicação

### Service B
- `200 OK`: Sucesso na busca de CEP e clima
- `422 Unprocessable Entity`: CEP com formato inválido
- `404 Not Found`: CEP não encontrado no ViaCEP
- `500 Internal Server Error`: Erro nas APIs externas

## Conversões de Temperatura

### Celsius para Fahrenheit
```
F = C × 1.8 + 32
```

### Celsius para Kelvin
```
K = C + 273
```

## APIs Externas

### ViaCEP
- **URL**: `https://viacep.com.br/ws/{cep}/json/`
- **Método**: GET
- **Timeout**: 10 segundos
- **Retorna**: Dados de endereço incluindo localidade

### WeatherAPI
- **URL**: `http://api.weatherapi.com/v1/current.json`
- **Método**: GET
- **Parâmetros**: 
  - `key`: API Key
  - `q`: Nome da cidade
  - `aqi`: no
- **Timeout**: 10 segundos
- **Retorna**: Temperatura atual em Celsius

## Variáveis de Ambiente

### Service A
- `PORT`: Porta do servidor (padrão: 8080)
- `SERVICE_B_URL`: URL do Service B (padrão: http://service-b:8081)
- `OTEL_COLLECTOR_URL`: URL do collector (padrão: otel-collector:4317)

### Service B
- `PORT`: Porta do servidor (padrão: 8081)
- `WEATHER_API_KEY`: Chave da WeatherAPI (obrigatória)
- `OTEL_COLLECTOR_URL`: URL do collector (padrão: otel-collector:4317)

## Rede Docker

Todos os serviços estão na rede `weather-network` (bridge driver) permitindo comunicação entre containers por nome.

## Observabilidade

### Métricas Rastreadas
- Tempo de validação de CEP
- Tempo de busca no ViaCEP
- Tempo de busca no WeatherAPI
- Tempo de conversão de temperaturas
- Tempo total de requisição

### Atributos de Span
- `cep`: CEP consultado
- `city`: Cidade encontrada
- `temp.celsius`, `temp.fahrenheit`, `temp.kelvin`: Temperaturas
- `service_b.status_code`: Status HTTP do Service B
- `viacep.status_code`: Status HTTP do ViaCEP
- `weatherapi.status_code`: Status HTTP do WeatherAPI

## Resiliência

### Timeouts
- Cliente HTTP: 30 segundos (Service A → Service B)
- ViaCEP API: 10 segundos
- WeatherAPI: 10 segundos

### Restart Policy
- Service A: `unless-stopped`
- Service B: `unless-stopped`

### Health Checks
- OTEL Collector: Porta 13133

## Segurança

- API Key do WeatherAPI via variável de ambiente
- Sem hardcoding de credenciais
- Comunicação interna via rede Docker isolada
- Apenas portas necessárias expostas ao host
