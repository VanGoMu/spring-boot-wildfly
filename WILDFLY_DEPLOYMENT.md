# Guía de Despliegue en WildFly

Esta guía te ayudará a desplegar la aplicación Spring Boot en WildFly.

## 📋 Prerrequisitos

1. **WildFly 27.0.1+** (o superior)
2. **Java 17+**
3. **Maven 3.6+**

## 🚀 Pasos de Instalación

### 1. Descargar e Instalar WildFly

```bash
# Descargar WildFly
cd ~
mkdir -p wildfly
cd wildfly
wget https://github.com/wildfly/wildfly/releases/download/27.0.1.Final/wildfly-27.0.1.Final.zip

# Descomprimir
unzip wildfly-27.0.1.Final.zip
cd wildfly-27.0.1.Final

# Configurar variable de entorno
export JBOSS_HOME=$(pwd)

# Iniciar WildFly
./bin/standalone.sh
```

WildFly estará disponible en: `http://localhost:8080`

### 2. Configurar DataSource en WildFly

#### Opción A: SQLite DataSource

**Paso 1:** Crear módulo SQLite JDBC

```bash
cd $JBOSS_HOME
mkdir -p modules/org/xerial/sqlite/main
cd modules/org/xerial/sqlite/main

# Copiar JAR desde repositorio Maven local (después de compilar el proyecto)
cp ~/.m2/repository/org/xerial/sqlite-jdbc/3.43.0.0/sqlite-jdbc-3.43.0.0.jar .
```

**Paso 2:** Crear `module.xml` para SQLite

Crear archivo `modules/org/xerial/sqlite/main/module.xml`:

```xml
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
```

**Paso 3:** Configurar el DataSource en WildFly

Conectarse al CLI de WildFly:

```bash
cd $JBOSS_HOME
./bin/jboss-cli.sh --connect
```

Ejecutar los siguientes comandos:

```bash
# Agregar el driver SQLite
/subsystem=datasources/jdbc-driver=sqlite:add(\
  driver-name=sqlite, \
  driver-module-name=org.xerial.sqlite, \
  driver-class-name=org.sqlite.JDBC)

# Crear el DataSource
data-source add \
  --name=SQLiteDS \
  --jndi-name=java:jboss/datasources/SQLiteDS \
  --driver-name=sqlite \
  --connection-url=jdbc:sqlite:/tmp/wildfly-api.db \
  --enabled=true

# Verificar conexión
/subsystem=datasources/data-source=SQLiteDS:test-connection-in-pool

# Guardar configuración
reload

# Salir
exit
```

#### Opción B: PostgreSQL DataSource

**Paso 1:** Descargar el driver JDBC de PostgreSQL

```bash
cd $JBOSS_HOME
mkdir -p modules/org/postgresql/main
cd modules/org/postgresql/main

# Descargar PostgreSQL JDBC driver
wget https://jdbc.postgresql.org/download/postgresql-42.6.0.jar
```

**Paso 2:** Crear `module.xml` para PostgreSQL

Crear archivo `modules/org/postgresql/main/module.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<module xmlns="urn:jboss:module:1.9" name="org.postgresql">
    <resources>
        <resource-root path="postgresql-42.6.0.jar"/>
    </resources>
    <dependencies>
        <module name="javax.api"/>
        <module name="javax.transaction.api"/>
    </dependencies>
</module>
```

**Paso 3:** Configurar el DataSource en WildFly CLI

```bash
cd $JBOSS_HOME
./bin/jboss-cli.sh --connect
```

Ejecutar:

```bash
# Agregar el driver PostgreSQL
/subsystem=datasources/jdbc-driver=postgresql:add(\
  driver-name=postgresql, \
  driver-module-name=org.postgresql, \
  driver-class-name=org.postgresql.Driver)

# Crear el DataSource
/subsystem=datasources/data-source=PostgresDS:add(\
  jndi-name=java:jboss/datasources/PostgresDS, \
  driver-name=postgresql, \
  connection-url=jdbc:postgresql://localhost:5432/yourdb, \
  user-name=postgres, \
  password=yourpassword)

# Habilitar el DataSource
/subsystem=datasources/data-source=PostgresDS:enable

# Verificar conexión
/subsystem=datasources/data-source=PostgresDS:test-connection-in-pool

# Guardar configuración
reload

# Salir
exit
```

### 3. Compilar la Aplicación como WAR

```bash
cd /path/to/wildfly-dummy
mvn clean package -DskipTests
```

Esto generará: `target/spring-boot-rest-api-0.0.1-SNAPSHOT.war` (~56 MB)

### 4. Desplegar en WildFly

#### Opción A: Despliegue Automático (Hot Deploy)

```bash
# Copiar el WAR al directorio de despliegue
cp target/spring-boot-rest-api-0.0.1-SNAPSHOT.war $JBOSS_HOME/standalone/deployments/
```

WildFly detectará y desplegará automáticamente. Verificar que se cree el archivo `.deployed`.

#### Opción B: Usando CLI

```bash
cd $JBOSS_HOME
./bin/jboss-cli.sh --connect

# Desplegar
deploy /path/to/wildfly-dummy/target/spring-boot-rest-api-0.0.1-SNAPSHOT.war

# Verificar despliegue
deployment-info

# Salir
exit
```

#### Opción C: Consola de Administración Web

1. Crear usuario admin (si no existe):
```bash
cd $JBOSS_HOME
./bin/add-user.sh
```

2. Acceder a: `http://localhost:9990/console`
3. Ir a: **Deployments → Add**
4. Seleccionar el archivo WAR y desplegar

### 5. Activar el Perfil Correcto

La aplicación necesita el perfil Spring correcto según el DataSource configurado.

#### Opción A: Variable de entorno en WildFly

Editar `$JBOSS_HOME/bin/standalone.conf` (Linux/Mac) o `standalone.conf.bat` (Windows):

```bash
# Para SQLite
JAVA_OPTS="$JAVA_OPTS -Dspring.profiles.active=wildfly-sqlite"

# Para PostgreSQL
JAVA_OPTS="$JAVA_OPTS -Dspring.profiles.active=wildfly-postgres"
```

#### Opción B: Al iniciar WildFly

```bash
./bin/standalone.sh -Dspring.profiles.active=wildfly-sqlite
```

#### Opción C: Modificar application.properties

Editar `src/main/resources/application.properties`:

```properties
spring.profiles.active=wildfly-sqlite
```

Luego recompilar y redesplegar.

### 6. Verificar el Despliegue

**Verificar logs:**

```bash
tail -f $JBOSS_HOME/standalone/log/server.log
```

Buscar líneas como:
```
Deployed "spring-boot-rest-api-0.0.1-SNAPSHOT.war"
Started RestApiApplication in X seconds
```

**Probar la API:**

```bash
# Listar entidades
curl http://localhost:8080/api/data/entities

# Crear entidad
curl -X POST http://localhost:8080/api/data/entities \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test WildFly",
    "description": "Desplegado en WildFly"
  }'

# O usar el script de validación
cd /path/to/wildfly-dummy
./validate-wildfly-deployment.sh
```

**URLs importantes:**
- **API Base**: `http://localhost:8080/api/data/entities`
- **WildFly Console**: `http://localhost:9990/console`
- **Context Root**: `/api` (definido en `jboss-web.xml`)

## 🔧 Configuración Avanzada

### Cambiar el Context Root

El context root está definido en `src/main/webapp/WEB-INF/jboss-web.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<jboss-web>
    <context-root>/api</context-root>
</jboss-web>
```

Para cambiar, edita este archivo y redespliega.

### Configurar Puerto de WildFly

Editar `$JBOSS_HOME/standalone/configuration/standalone.xml`:

```xml
<socket-binding name="http" port="${jboss.http.port:8080}"/>
```

Cambiar 8080 por el puerto deseado, o iniciar con:

```bash
./bin/standalone.sh -Djboss.http.port=9090
```

### Configurar Pool de Conexiones

Editar el DataSource con CLI:

```bash
./bin/jboss-cli.sh --connect

/subsystem=datasources/data-source=SQLiteDS:write-attribute(name=min-pool-size, value=5)
/subsystem=datasources/data-source=SQLiteDS:write-attribute(name=max-pool-size, value=20)

reload
exit
```

## 📊 Monitoreo y Administración

### Consola de Administración

- URL: `http://localhost:9990/console`
- Crear usuario admin:

```bash
$JBOSS_HOME/bin/add-user.sh
```

### Comandos Útiles del CLI

```bash
cd $JBOSS_HOME
./bin/jboss-cli.sh --connect

# Ver deployments
deployment-info

# Redesplegar
undeploy spring-boot-rest-api-0.0.1-SNAPSHOT.war
deploy /path/to/spring-boot-rest-api-0.0.1-SNAPSHOT.war

# Ver logs en tiempo real
/subsystem=logging/log-file=server.log:read-log-file(lines=100, tail=true)

# Ver DataSources configurados
/subsystem=datasources:read-resource(recursive=true)

# Probar conexión de DataSource
/subsystem=datasources/data-source=SQLiteDS:test-connection-in-pool

# Ver información del deployment
/deployment=spring-boot-rest-api-0.0.1-SNAPSHOT.war:read-resource(include-runtime=true)

# Salir
exit
```

## 🐛 Troubleshooting

### Problema: ClassNotFoundException para JDBC Driver

**Causa**: Módulo no configurado correctamente  
**Solución**: Verificar que existan:
- `modules/org/xerial/sqlite/main/sqlite-jdbc-3.43.0.0.jar`
- `modules/org/xerial/sqlite/main/module.xml`

```bash
ls -la $JBOSS_HOME/modules/org/xerial/sqlite/main/
```

### Problema: DataSource no encontrado

**Causa**: Nombre JNDI incorrecto o DataSource no habilitado  
**Solución**: Verificar configuración

```bash
./bin/jboss-cli.sh --connect
/subsystem=datasources/data-source=SQLiteDS:read-resource
/subsystem=datasources/data-source=SQLiteDS:enable
reload
exit
```

### Problema: Error de permisos en SQLite

**Causa**: WildFly no tiene permisos de escritura  
**Solución**: Asegurar permisos en el directorio

```bash
chmod 777 /tmp
# O cambiar la ruta en connection-url a una con permisos
```

### Problema: HTTP 404 en endpoints

**Causa**: Context path incorrecto o aplicación no desplegada  
**Solución**: 
- Verificar URL: `http://localhost:8080/api/data/entities`
- Verificar archivo `.deployed` existe en `deployments/`
- Revisar logs: `tail -f $JBOSS_HOME/standalone/log/server.log`

### Problema: WAR no se despliega

**Causa**: Errores en la aplicación o configuración  
**Solución**:
1. Revisar logs para errores específicos
2. Verificar que el perfil Spring esté activo
3. Verificar que el DataSource JNDI exista

```bash
# Ver deployment status
./bin/jboss-cli.sh --connect
deployment-info
# Si aparece "failed", ver detalles en logs
exit
```

### Ver logs detallados

```bash
# Habilitar logging DEBUG
./bin/jboss-cli.sh --connect

/subsystem=logging/logger=org.hibernate:add(level=DEBUG)
/subsystem=logging/logger=org.springframework:add(level=DEBUG)
/subsystem=logging/logger=com.example.restapi:add(level=DEBUG)

reload
exit
```

## 📝 Checklist de Despliegue

- [ ] WildFly 27.0.1+ instalado y ejecutándose
- [ ] Módulo JDBC driver instalado (SQLite o PostgreSQL)
- [ ] `module.xml` creado correctamente
- [ ] DataSource configurado en WildFly
- [ ] DataSource probado con `test-connection-in-pool`
- [ ] Aplicación compilada como WAR
- [ ] Perfil Spring correcto configurado (`wildfly-sqlite` o `wildfly-postgres`)
- [ ] WAR desplegado en `$JBOSS_HOME/standalone/deployments/`
- [ ] Archivo `.deployed` creado (despliegue exitoso)
- [ ] Endpoints accesibles en `http://localhost:8080/api/data/entities`
- [ ] Logs sin errores
- [ ] CRUD funcional (usar `validate-wildfly-deployment.sh`)

## 🔄 Revertir a Spring Boot Standalone

Si necesitas volver al modo standalone de Spring Boot:

1. **Cambiar packaging** en `pom.xml`:
```xml
<packaging>jar</packaging>
```

2. **Eliminar scope provided** de tomcat:
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-tomcat</artifactId>
    <!-- Quitar: <scope>provided</scope> -->
</dependency>
```

3. **Recompilar y ejecutar**:
```bash
mvn clean package
java -jar target/spring-boot-rest-api-0.0.1-SNAPSHOT.jar
```

4. **Cambiar perfil** a `sqlite` o `postgres` en `application.properties`

## 📚 Referencias

- [WildFly 27 Documentation](https://docs.wildfly.org/27/)
- [Spring Boot on WildFly](https://spring.io/guides/gs/convert-jar-to-war/)
- [WildFly DataSources Configuration](https://docs.wildfly.org/27/Admin_Guide.html#DataSource)
- [WildFly CLI Guide](https://docs.wildfly.org/27/Admin_Guide.html#Command_Line_Interface)
- [README.md](README.md) - Documentación completa del proyecto
- [MIGRATION_SUMMARY.md](MIGRATION_SUMMARY.md) - Resumen de cambios
- [NEXT_STEPS.md](NEXT_STEPS.md) - Guía rápida

## 🚀 Script de Automatización

Para facilitar el proceso, usa el script incluido:

```bash
# Instalar y configurar WildFly automáticamente
./setup-wildfly.sh

# Validar despliegue
./validate-wildfly-deployment.sh
```

Ver detalles en [NEXT_STEPS.md](NEXT_STEPS.md).
