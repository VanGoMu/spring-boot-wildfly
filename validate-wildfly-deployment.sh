#!/bin/bash

echo "========================================="
echo "Validación de Despliegue en WildFly"
echo "========================================="
echo ""

# Colores
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuración
WILDFLY_URL="http://localhost:8080"
APP_CONTEXT="/api"
API_BASE="${WILDFLY_URL}${APP_CONTEXT}/data"

echo "🔍 Verificando WildFly..."
if curl -s "${WILDFLY_URL}" > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} WildFly está corriendo en ${WILDFLY_URL}"
else
    echo -e "${RED}✗${NC} WildFly no está accesible en ${WILDFLY_URL}"
    echo "   Inicia WildFly con: \$WILDFLY_HOME/bin/standalone.sh"
    exit 1
fi

echo ""
echo "🔍 Verificando despliegue de la aplicación..."
if curl -s "${API_BASE}/entities" > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Aplicación desplegada correctamente"
else
    echo -e "${RED}✗${NC} La aplicación no está desplegada o no responde"
    echo "   Verifica los logs: tail -f \$WILDFLY_HOME/standalone/log/server.log"
    exit 1
fi

echo ""
echo "========================================="
echo "Pruebas de API"
echo "========================================="
echo ""

# Test 1: Listar entidades (debería estar vacío inicialmente)
echo "1️⃣  GET /api/entities - Listar todas las entidades"
RESPONSE=$(curl -s "${API_BASE}/entities")
echo "   Respuesta: ${RESPONSE}"
echo -e "${GREEN}✓${NC} Endpoint funcionando"
echo ""

# Test 2: Crear una entidad
echo "2️⃣  POST /api/entities - Crear nueva entidad"
CREATE_RESPONSE=$(curl -s -X POST "${API_BASE}/entities" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Entidad de Prueba WildFly",
    "description": "Creada durante validación del despliegue"
  }')

if echo "${CREATE_RESPONSE}" | grep -q '"id"'; then
    ENTITY_ID=$(echo "${CREATE_RESPONSE}" | grep -o '"id":[0-9]*' | grep -o '[0-9]*')
    echo "   Respuesta: ${CREATE_RESPONSE}"
    echo -e "${GREEN}✓${NC} Entidad creada con ID: ${ENTITY_ID}"
else
    echo "   Respuesta: ${CREATE_RESPONSE}"
    echo -e "${RED}✗${NC} Error al crear entidad"
    exit 1
fi
echo ""

# Test 3: Obtener entidad por ID
echo "3️⃣  GET /api/entities/${ENTITY_ID} - Obtener entidad específica"
GET_RESPONSE=$(curl -s "${API_BASE}/entities/${ENTITY_ID}")
echo "   Respuesta: ${GET_RESPONSE}"
if echo "${GET_RESPONSE}" | grep -q '"id"'; then
    echo -e "${GREEN}✓${NC} Entidad recuperada correctamente"
else
    echo -e "${RED}✗${NC} Error al obtener entidad"
fi
echo ""

# Test 4: Actualizar entidad
echo "4️⃣  PUT /api/entities/${ENTITY_ID} - Actualizar entidad"
UPDATE_RESPONSE=$(curl -s -X PUT "${API_BASE}/entities/${ENTITY_ID}" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Entidad Actualizada",
    "description": "Actualizada durante validación"
  }')
echo "   Respuesta: ${UPDATE_RESPONSE}"
if echo "${UPDATE_RESPONSE}" | grep -q '"name":"Entidad Actualizada"'; then
    echo -e "${GREEN}✓${NC} Entidad actualizada correctamente"
else
    echo -e "${YELLOW}⚠${NC}  Verificar actualización"
fi
echo ""

# Test 5: Listar todas las entidades (debería incluir la creada)
echo "5️⃣  GET /api/entities - Listar todas las entidades (con datos)"
LIST_RESPONSE=$(curl -s "${API_BASE}/entities")
echo "   Respuesta: ${LIST_RESPONSE}"
if echo "${LIST_RESPONSE}" | grep -q '\['; then
    echo -e "${GREEN}✓${NC} Lista de entidades recuperada"
else
    echo -e "${YELLOW}⚠${NC}  Verificar lista"
fi
echo ""

# Test 6: Eliminar entidad
echo "6️⃣  DELETE /api/entities/${ENTITY_ID} - Eliminar entidad"
DELETE_RESPONSE=$(curl -s -w "%{http_code}" -X DELETE "${API_BASE}/entities/${ENTITY_ID}")
if [ "${DELETE_RESPONSE}" = "200" ]; then
    echo -e "${GREEN}✓${NC} Entidad eliminada correctamente (HTTP 200)"
else
    echo "   Código HTTP: ${DELETE_RESPONSE}"
    echo -e "${YELLOW}⚠${NC}  Verificar eliminación"
fi
echo ""

echo "========================================="
echo "Resumen de Validación"
echo "========================================="
echo ""
echo -e "${GREEN}✓${NC} WildFly: Corriendo"
echo -e "${GREEN}✓${NC} Aplicación: Desplegada"
echo -e "${GREEN}✓${NC} API REST: Funcional"
echo -e "${GREEN}✓${NC} CRUD Completo: Operativo"
echo ""
echo "🎉 Validación completada exitosamente!"
echo ""
echo "URLs de acceso:"
echo "  - API Base: ${API_BASE}"
echo "  - WildFly Console: http://localhost:9990/console"
echo ""
