# Resumen de Migración a WildFly

## 📋 Cambios Realizados

### 1. Archivos Modificados

#### `pom.xml`
- ✅ Cambio de packaging: `jar` → `war`
- ✅ Spring Boot 3.1.5 con Jakarta EE 9+
- ✅ Tomcat embebido con scope `provided`
- ✅ Agregado `jakarta.servlet-api` con scope `provided`
- ✅ Agregado `hibernate-community-dialects` para SQLite
- ✅ Logging deshabilitado (usa WildFly logging)

### 2. Archivos Nuevos Creados

#### Código Java
- ✅ `ServletInitializer.java` - Inicializador para despliegue en servidor
- ✅ `WildFlyDataSourceConfig.java` - Configuración JNDI para WildFly

#### Configuración
- ✅ `application-wildfly-sqlite.properties` - Perfil WildFly con SQLite
- ✅ `application-wildfly-postgres.properties` - Perfil WildFly con PostgreSQL
- ✅ `jboss-web.xml` - Configuración de context root `/api` para WildFly

#### Scripts de Automatización
- ✅ `setup-wildfly.sh` - Script automatizado de instalación y configuración de WildFly
- ✅ `validate-wildfly-deployment.sh` - Script de validación del despliegue

#### Documentación
- ✅ `WILDFLY_DEPLOYMENT.md` - Guía completa de despliegue
- ✅ `NEXT_STEPS.md` - Guía rápida de primeros pasos
- ✅ `README.md` actualizado con información de WildFly y diagramas Mermaid

### 3. Archivos Modificados en el Código

#### `Entity.java`
- ✅ Cambio de `javax.persistence` → `jakarta.persistence`
- ✅ Cambio de `@GenericGenerator` → `@GeneratedValue(strategy = GenerationType.IDENTITY)`
- ✅ Compatible con Hibernate 6.x

#### `application.properties`
- ✅ Actualizado para usar perfil `wildfly-sqlite` por defecto
- ✅ Configuración de dialecto para Hibernate Community

## 🎯 Impacto de los Cambios

### ¿Qué sigue funcionando igual?

✅ **Código de negocio** - Sin cambios  
✅ **Controllers, Services, Repositories** - Sin cambios  
✅ **Modelos y Entidades** - Solo cambio de imports (javax → jakarta)  
✅ **Tests** - Sin cambios  
✅ **API REST endpoints** - Mismos endpoints, misma funcionalidad  

### ¿Qué cambia?

⚠️ **Empaquetado**: JAR → WAR  
⚠️ **Servidor**: Tomcat embebido → WildFly Server  
⚠️ **DataSource**: Spring Boot auto-config → JNDI lookup  
⚠️ **URL base**: Agrega context path `/api`  
⚠️ **Perfiles**: Nuevos perfiles para WildFly  
⚠️ **Jakarta EE**: Cambio de namespace de `javax` a `jakarta`  
⚠️ **Dialecto SQLite**: Usa `org.hibernate.community.dialect.SQLiteDialect`  

## 🔄 Compatibilidad Dual

### La aplicación ahora soporta DOS modos:

#### Modo 1: Standalone (Ejecutable)
```bash
# El WAR es ejecutable gracias a spring-boot-maven-plugin
# Ejecutar
java -jar target/spring-boot-rest-api-0.0.1-SNAPSHOT.war.original

# O con Maven
mvn spring-boot:run

# Acceder
http://localhost:8080/data/entities
```

**Perfiles**: `sqlite`, `postgres`  
**DataSource**: Auto-configuración de Spring Boot  
**Servidor**: Tomcat embebido

#### Modo 2: WildFly (Desplegable)
```bash
# Compilar
mvn clean package -DskipTests

# Desplegar en WildFly
cp target/spring-boot-rest-api-0.0.1-SNAPSHOT.war \
   $WILDFLY_HOME/standalone/deployments/

# Acceder
http://localhost:8080/api/data/entities
```

**Perfiles**: `wildfly-sqlite`, `wildfly-postgres`  
**DataSource**: JNDI Lookup  
**Servidor**: WildFly 27

## 📊 Matriz de Compatibilidad

| Característica | SQLite | PostgreSQL | Notas |
|---------------|--------|-----------|-------|
| **Modo Standalone** | ✅ | ✅ | Perfiles: `sqlite`, `postgres` |
| **Modo WildFly** | ✅ | ✅ | Perfiles: `wildfly-sqlite`, `wildfly-postgres` |
| **CRUD Completo** | ✅ | ✅ | Mismo código, ambas bases |
| **Tests** | ✅ | ✅ | Tests funcionan en ambos modos |
| **Transacciones** | ✅ | ✅ | JPA/Hibernate 6 |
| **Dialecto** | Hibernate Community | Nativo | SQLite requiere dialecto custom |
| **GenerationType.IDENTITY** | ✅ | ✅ | Compatible con ambas BD |

## 🚀 Proceso de Despliegue en WildFly

### Opción A: Instalación Automatizada (Recomendado)

```bash
# 1. Ejecutar script de setup
./setup-wildfly.sh

# 2. Compilar aplicación
mvn clean package -DskipTests

# 3. Iniciar WildFly (terminal 1)
cd ~/wildfly/wildfly-27.0.1.Final
./bin/standalone.sh

# 4. Configurar DataSource (terminal 2)
cd ~/wildfly/wildfly-27.0.1.Final
./bin/jboss-cli.sh --file=~/wildfly/configure-datasource.cli

# 5. Desplegar
cp target/spring-boot-rest-api-0.0.1-SNAPSHOT.war \
   ~/wildfly/wildfly-27.0.1.Final/standalone/deployments/

# 6. Validar
./validate-wildfly-deployment.sh
```

### Opción B: Instalación Manual

#### Paso 1: Preparar WildFly
```bash
# Descargar WildFly
cd ~
wget https://github.com/wildfly/wildfly/releases/download/27.0.1.Final/wildfly-27.0.1.Final.zip
unzip wildfly-27.0.1.Final.zip
cd wildfly-27.0.1.Final
export JBOSS_HOME=$(pwd)
```

#### Paso 2: Configurar DataSource

**Para SQLite:**
```bash
# Crear módulo
mkdir -p $JBOSS_HOME/modules/org/xerial/sqlite/main
cd $JBOSS_HOME/modules/org/xerial/sqlite/main

# Copiar JAR desde repositorio Maven local
cp ~/.m2/repository/org/xerial/sqlite-jdbc/3.43.0.0/sqlite-jdbc-3.43.0.0.jar .

# Crear module.xml
cat > module.xml << 'EOF'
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

# Configurar en WildFly CLI
cd $JBOSS_HOME
./bin/jboss-cli.sh --connect

# Ejecutar comandos
/subsystem=datasources/jdbc-driver=sqlite:add(\
  driver-name=sqlite, \
  driver-module-name=org.xerial.sqlite, \
  driver-class-name=org.sqlite.JDBC)

data-source add \
  --name=SQLiteDS \
  --jndi-name=java:jboss/datasources/SQLiteDS \
  --driver-name=sqlite \
  --connection-url=jdbc:sqlite:/tmp/wildfly-api.db \
  --enabled=true

exit
```

**Para PostgreSQL:**
```bash
# Crear módulo
mkdir -p $JBOSS_HOME/modules/org/postgresql/main
cd $JBOSS_HOME/modules/org/postgresql/main
wget https://jdbc.postgresql.org/download/postgresql-42.6.0.jar

# Crear module.xml
cat > module.xml << 'EOF'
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
EOF

# Configurar en WildFly CLI
cd $JBOSS_HOME
./bin/jboss-cli.sh --connect

/subsystem=datasources/jdbc-driver=postgresql:add(\
  driver-name=postgresql, \
  driver-module-name=org.postgresql, \
  driver-class-name=org.postgresql.Driver)

/subsystem=datasources/data-source=PostgresDS:add(\
  jndi-name=java:jboss/datasources/PostgresDS, \
  driver-name=postgresql, \
  connection-url=jdbc:postgresql://localhost:5432/yourdb, \
  user-name=postgres, \
  password=yourpassword)

/subsystem=datasources/data-source=PostgresDS:enable

exit
```

#### Paso 3: Compilar Aplicación
```bash
cd /path/to/wildfly-dummy
mvn clean package -DskipTests
```

#### Paso 4: Desplegar
```bash
cp target/spring-boot-rest-api-0.0.1-SNAPSHOT.war \
   $JBOSS_HOME/standalone/deployments/
```

#### Paso 5: Validar
```bash
# Usar script de validación
./validate-wildfly-deployment.sh

# O probar manualmente
curl http://localhost:8080/api/data/entities
```

## ✅ Validación del Despliegue

### Checklist de Verificación

- [ ] WildFly instalado y corriendo en puerto 8080
- [ ] Módulo JDBC (SQLite o PostgreSQL) instalado
- [ ] DataSource configurado y habilitado
- [ ] DataSource probado con: `test-connection-in-pool`
- [ ] WAR compilado sin errores (tamaño ~56 MB)
- [ ] WAR copiado a `$JBOSS_HOME/standalone/deployments/`
- [ ] Archivo `.deployed` creado (despliegue exitoso)
- [ ] Logs sin errores: `tail -f $JBOSS_HOME/standalone/log/server.log`
- [ ] Endpoint accesible: `curl http://localhost:8080/api/data/entities`
- [ ] CRUD funcional: Script de validación pasa todos los tests

### Comandos de Verificación

```bash
# Verificar DataSource
cd $JBOSS_HOME
./bin/jboss-cli.sh --connect
/subsystem=datasources/data-source=SQLiteDS:read-resource
/subsystem=datasources/data-source=SQLiteDS:test-connection-in-pool

# Verificar deployment
deployment-info

# Ver logs en tiempo real
tail -f standalone/log/server.log

# Probar API
curl http://localhost:8080/api/data/entities
```

## 🐛 Troubleshooting Común

### Error: ClassNotFoundException para JDBC Driver
**Causa**: Módulo no configurado correctamente  
**Solución**: Verificar `module.xml` y path del JAR en `modules/org/xerial/sqlite/main/`

### Error: Datasource 'java:jboss/datasources/SQLiteDS' not found
**Causa**: DataSource no está habilitado o nombre JNDI incorrecto  
**Solución**: 
```bash
./bin/jboss-cli.sh --connect
/subsystem=datasources/data-source=SQLiteDS:enable
reload
```

### Error: HTTP 404 en endpoints
**Causa**: Context path incorrecto o aplicación no desplegada  
**Solución**: 
- URL correcta: `http://localhost:8080/api/data/entities`
- Verificar archivo `.deployed` en directorio `deployments/`
- Revisar logs: `tail -f standalone/log/server.log`

### Error: SQLite database locked
**Causa**: Permisos o múltiples conexiones  
**Solución**: 
```bash
chmod 777 /tmp
# En connection-url, agregar parámetros:
jdbc:sqlite:/tmp/wildfly-api.db?journal_mode=WAL
```

### Error: Module org.xerial.sqlite not found
**Causa**: Módulo no instalado correctamente  
**Solución**:
```bash
# Verificar estructura
ls -la $JBOSS_HOME/modules/org/xerial/sqlite/main/
# Debe contener: sqlite-jdbc-3.43.0.0.jar y module.xml
```

### WAR no se despliega automáticamente
**Causa**: Hot deployment deshabilitado  
**Solución**:
```bash
# Opción 1: Usar CLI
./bin/jboss-cli.sh --connect
deploy /path/to/spring-boot-rest-api-0.0.1-SNAPSHOT.war

# Opción 2: Crear marker file
touch $JBOSS_HOME/standalone/deployments/spring-boot-rest-api-0.0.1-SNAPSHOT.war.dodeploy
```

## 📈 Ventajas de WildFly

✅ **Gestión centralizada** de aplicaciones  
✅ **DataSources compartidos** entre aplicaciones  
✅ **Clustering** y alta disponibilidad  
✅ **Monitoreo** integrado con consola web  
✅ **Hot deployment** - redespliegue sin reiniciar servidor  
✅ **Seguridad** avanzada con dominios y roles  
✅ **Pool de conexiones** gestionado por el servidor  
✅ **Módulos** - dependencias compartidas entre aplicaciones  
✅ **Logging centralizado** - no conflictos con librerías de logging  

## 📚 Recursos Adicionales

- [Documentación WildFly 27](https://docs.wildfly.org/27/)
- [Spring Boot on WildFly](https://spring.io/guides/gs/convert-jar-to-war/)
- [WildFly CLI Guide](https://docs.wildfly.org/27/Admin_Guide.html#Command_Line_Interface)
- [WildFly DataSources](https://docs.wildfly.org/27/Admin_Guide.html#DataSource)
- [WILDFLY_DEPLOYMENT.md](WILDFLY_DEPLOYMENT.md) - Guía detallada del proyecto
- [NEXT_STEPS.md](NEXT_STEPS.md) - Guía rápida de primeros pasos
- [README.md](README.md) - Documentación completa del proyecto

## 🎓 Próximos Pasos

1. ✅ **Configurar PostgreSQL** en WildFly (para producción)
2. ⏳ **Agregar seguridad** (Spring Security + WildFly Security Domains)
3. ⏳ **Configurar clustering** (para alta disponibilidad)
4. ⏳ **Implementar CI/CD** con despliegue automatizado a WildFly
5. ⏳ **Agregar health checks** y métricas con Spring Actuator
6. ⏳ **Configurar logging** centralizado (ELK Stack)
7. ⏳ **Implementar tests de integración** para endpoints
8. ⏳ **Agregar validación de datos** con Bean Validation

## 📝 Notas Importantes

⚠️ **SQLite en producción**: No recomendado para entornos de alta carga o concurrencia. Usar PostgreSQL.

⚠️ **Context Path**: 
- **Standalone**: `http://localhost:8080/data/entities`
- **WildFly**: `http://localhost:8080/api/data/entities` (nota el `/api`)

⚠️ **Perfiles Spring**: Asegúrate de usar el perfil correcto:
- **Standalone**: `sqlite` o `postgres`
- **WildFly**: `wildfly-sqlite` o `wildfly-postgres`

⚠️ **Jakarta vs Javax**: Spring Boot 3.x usa Jakarta EE 9+, lo que implica cambio de namespaces.

✅ **Compatibilidad**: El código es 100% compatible con ambos modos de ejecución (standalone y WildFly).

✅ **WAR Ejecutable**: El archivo `.war.original` puede ejecutarse directamente con `java -jar` gracias al plugin de Spring Boot.

✅ **Script de Setup**: Usa `./setup-wildfly.sh` para configuración automatizada de WildFly con todos los módulos necesarios.
