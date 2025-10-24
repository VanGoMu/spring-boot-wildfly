#!/bin/bash

echo "==================================="
echo "Probando REST API - Spring Boot"
echo "==================================="
echo ""

echo "1. Verificando que la API esté activa..."
curl -s http://localhost:8080/api/entities
echo -e "\n"

echo "2. Creando la primera entidad..."
curl -X POST http://localhost:8080/api/entities \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Entidad Test 1",
    "description": "Primera entidad de prueba"
  }'
echo -e "\n"

echo "3. Creando la segunda entidad..."
curl -X POST http://localhost:8080/api/entities \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Entidad Test 2",
    "description": "Segunda entidad de prueba"
  }'
echo -e "\n"

echo "4. Listando todas las entidades..."
curl -s http://localhost:8080/api/entities
echo -e "\n"

echo "5. Obteniendo la entidad con ID 1..."
curl -s http://localhost:8080/api/entities/1
echo -e "\n"

echo "6. Actualizando la entidad con ID 1..."
curl -X PUT http://localhost:8080/api/entities/1 \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Entidad Actualizada",
    "description": "Esta entidad ha sido modificada"
  }'
echo -e "\n"

echo "7. Verificando la actualización..."
curl -s http://localhost:8080/api/entities/1
echo -e "\n"

echo "8. Eliminando la entidad con ID 2..."
curl -X DELETE http://localhost:8080/api/entities/2
echo -e "\n"

echo "9. Listando todas las entidades (debe quedar solo 1)..."
curl -s http://localhost:8080/api/entities
echo -e "\n"

echo "==================================="
echo "Pruebas completadas!"
echo "==================================="
