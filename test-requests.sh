#!/bin/bash

echo "=== Testing Weather CEP System ==="
echo ""

echo "1. Testing valid CEP (01310100 - São Paulo)"
curl -X POST http://localhost:8080/cep \
  -H "Content-Type: application/json" \
  -d '{"cep": "01310100"}' \
  -w "\nHTTP Status: %{http_code}\n\n"

sleep 1

echo "2. Testing invalid CEP format (123)"
curl -X POST http://localhost:8080/cep \
  -H "Content-Type: application/json" \
  -d '{"cep": "123"}' \
  -w "\nHTTP Status: %{http_code}\n\n"

sleep 1

echo "3. Testing invalid CEP format (letters)"
curl -X POST http://localhost:8080/cep \
  -H "Content-Type: application/json" \
  -d '{"cep": "abcd1234"}' \
  -w "\nHTTP Status: %{http_code}\n\n"

sleep 1

echo "4. Testing valid CEP (29902555 - Linhares, ES)"
curl -X POST http://localhost:8080/cep \
  -H "Content-Type: application/json" \
  -d '{"cep": "29902555"}' \
  -w "\nHTTP Status: %{http_code}\n\n"

sleep 1

echo "5. Testing valid CEP (20040020 - Rio de Janeiro)"
curl -X POST http://localhost:8080/cep \
  -H "Content-Type: application/json" \
  -d '{"cep": "20040020"}' \
  -w "\nHTTP Status: %{http_code}\n\n"

echo ""
echo "=== Tests completed! ==="
echo "Access Zipkin UI at: http://localhost:9411"
