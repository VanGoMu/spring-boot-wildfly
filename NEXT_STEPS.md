# 🚀 Próximos Pasos - Despliegue en WildFly

## ✅ Completado

- ✅ Proyecto convertido a WAR packaging
- ✅ ServletInitializer creado
- ✅ Configuración JNDI para WildFly lista
- ✅ Perfiles para SQLite y PostgreSQL configurados
- ✅ Documentación completa generada
- ✅ Script de validación creado
- ✅ Archivo WAR generado: `target/spring-boot-rest-api-0.0.1-SNAPSHOT.war` (56 MB)

## 📝 Instrucciones para Despliegue

### 1️⃣ Instalar WildFly

```bash
# Descargar WildFly 27+
cd ~
wget https://github.com/wildfly/wildfly/releases/download/27.0.1.Final/wildfly-27.0.1.Final.zip

# Extraer
unzip wildfly-27.0.1.Final.zip
cd wildfly-27.0.1.Final

# Iniciar WildFly
./bin/standalone.sh
```

### 2️⃣ Configurar SQLite en WildFly

**A. Crear módulo SQLite JDBC:**

```bash
# Crear directorio del módulo
mkdir -p $JBOSS_HOME/modules/org/xerial/sqlite/main

# Copiar JAR de SQLite
cp ~/.m2/repository/org/xerial/sqlite-jdbc/3.43.0.0/sqlite-jdbc-3.43.0.0.jar \
   $JBOSS_HOME/modules/org/xerial/sqlite/main/

# Crear module.xml
cat > $JBOSS_HOME/modules/org/xerial/sqlite/main/module.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<module xmlns="urn:jboss:module:1.9" name="org.xerial.sqlite">
    <resources>
        <resource-root path="sqlite-jdbc-3.43.0.0.jar"/>
    </resources>
    <dependencies>
        <module name="javax.api"/>
        <module name="javax.transaction.api"/>
    </dependencies>
</module>
EOF
```

**B. Configurar DataSource con CLI:**

```bash
# Conectar al CLI (con WildFly corriendo)
./bin/jboss-cli.sh --connect

# Instalar driver
/subsystem=datasources/jdbc-driver=sqlite:add(\
  driver-name=sqlite, \
  driver-module-name=org.xerial.sqlite, \
  driver-class-name=org.sqlite.JDBC)

# Crear DataSource
data-source add \
  --name=SQLiteDS \
  --jndi-name=java:jboss/datasources/SQLiteDS \
  --driver-name=sqlite \
  --connection-url=jdbc:sqlite:/tmp/wildfly-api.db \
  --enabled=true

# Salir
exit
```

### 3️⃣ Desplegar la Aplicación

```bash
# Copiar WAR a deployments
cp target/spring-boot-rest-api-0.0.1-SNAPSHOT.war \
   $JBOSS_HOME/standalone/deployments/

# WildFly detectará y desplegará automáticamente
```

### 4️⃣ Validar el Despliegue

```bash
# Dar permisos al script
chmod +x validate-wildfly-deployment.sh

# Ejecutar validación
./validate-wildfly-deployment.sh
```

**URLs de prueba:**
- **Lista entidades**: http://localhost:8080/api/api/entities
- **Crear entidad**: POST http://localhost:8080/api/api/entities
- **Obtener por ID**: http://localhost:8080/api/api/entities/1

⚠️ **Nota**: La URL incluye `/api/api` porque:
- Primer `/api` → context-root definido en `jboss-web.xml`
- Segundo `/api` → base path del controller

## 🔍 Verificar Estado

### Ver logs de WildFly
```bash
tail -f $JBOSS_HOME/standalone/log/server.log
```

### Ver aplicaciones desplegadas
```bash
./bin/jboss-cli.sh --connect --command="deployment-info"
```

## 🐛 Troubleshooting

| Problema | Solución |
|----------|----------|
| Error "DataSource not found" | Verificar JNDI name: `java:jboss/datasources/SQLiteDS` |
| Error "Module not found" | Verificar `module.xml` y ruta del módulo SQLite |
| Deployment failed | Revisar `server.log` para detalles |
| 404 en endpoints | Verificar context-root en `jboss-web.xml` |

## 📚 Documentación Detallada

- **Guía completa**: [WILDFLY_DEPLOYMENT.md](WILDFLY_DEPLOYMENT.md)
- **Resumen de cambios**: [MIGRATION_SUMMARY.md](MIGRATION_SUMMARY.md)
- **README actualizado**: [README.md](README.md)

## 🔄 Modo Alternativo: PostgreSQL

Si prefieres usar PostgreSQL en lugar de SQLite, consulta la sección "PostgreSQL" en [WILDFLY_DEPLOYMENT.md](WILDFLY_DEPLOYMENT.md).

---

**¿Necesitas ayuda?** Revisa los logs de WildFly y el troubleshooting en la documentación.
