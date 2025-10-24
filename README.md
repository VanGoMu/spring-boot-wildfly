# Spring Boot REST API Example

Este proyecto es una aplicación Spring Boot 3.1.5 que demuestra cómo crear una API RESTful con arquitectura en capas. La aplicación utiliza SQLite como base de datos y puede migrar a PostgreSQL fácilmente.

**✨ Ahora compatible con despliegue en WildFly Application Server!**

## ⚡ Quick Start

### Despliegue en WildFly (Recomendado)

```bash
# 1. Configurar WildFly automáticamente
./setup-wildfly.sh

# 2. Compilar WAR
mvn clean package -DskipTests

# 3. Iniciar WildFly (en terminal 1)
cd ~/wildfly/wildfly-27.0.1.Final
./bin/standalone.sh

# 4. Configurar DataSource (en terminal 2)
cd ~/wildfly/wildfly-27.0.1.Final
./bin/jboss-cli.sh --file=~/wildfly/configure-datasource.cli

# 5. Desplegar
cp target/spring-boot-rest-api-0.0.1-SNAPSHOT.war \
   ~/wildfly/wildfly-27.0.1.Final/standalone/deployments/

# 6. Validar
./validate-wildfly-deployment.sh
```

📚 **Documentación detallada**: [NEXT_STEPS.md](NEXT_STEPS.md) | [WILDFLY_DEPLOYMENT.md](WILDFLY_DEPLOYMENT.md)

---

## 🎯 Características

- ✅ **Spring Boot 3.1.5** con Jakarta EE 9+
- ✅ **API RESTful** completa con operaciones CRUD
- ✅ **SQLite** como base de datos embebida (con dialecto de Hibernate Community)
- ✅ **JPA/Hibernate 6** para persistencia
- ✅ **Arquitectura en capas** (Controller → Service → Repository)
- ✅ **Tests unitarios** incluidos
- ✅ Soporte para **PostgreSQL**
- ✅ **Despliegue en WildFly** (empaquetado como WAR)
- ✅ **Modo standalone** (empaquetado como JAR ejecutable con Tomcat embebido)

## 📁 Estructura del Proyecto

```
wildfly-dummy/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/
│   │   │       └── example/
│   │   │           └── restapi/
│   │   │               ├── RestApiApplication.java
│   │   │               ├── ServletInitializer.java
│   │   │               ├── controller/
│   │   │               │   └── ApiController.java
│   │   │               ├── service/
│   │   │               │   └── ApiService.java
│   │   │               ├── repository/
│   │   │               │   └── EntityRepository.java
│   │   │               ├── model/
│   │   │               │   └── Entity.java
│   │   │               └── config/
│   │   │                   ├── SQLiteDialect.java
│   │   │                   └── WildFlyDataSourceConfig.java
│   │   ├── resources/
│   │   │   ├── application.properties
│   │   │   ├── application-sqlite.properties
│   │   │   ├── application-postgres.properties
│   │   │   ├── application-wildfly-sqlite.properties
│   │   │   └── application-wildfly-postgres.properties
│   │   └── webapp/
│   │       └── WEB-INF/
│   │           └── jboss-web.xml
│   └── test/
│       └── java/
│           └── com/
│               └── example/
│                   └── restapi/
│                       └── RestApiApplicationTests.java
├── data/                           # Base de datos SQLite (ignorado en git)
├── target/                         # Archivos compilados
├── pom.xml
├── README.md
├── MIGRATION_SUMMARY.md
├── NEXT_STEPS.md
├── WILDFLY_DEPLOYMENT.md
├── setup-wildfly.sh
├── validate-wildfly-deployment.sh
├── test-api.sh
└── .gitignore
```

## 🏗️ Arquitectura

### Diagrama de Clases

```mermaid
classDiagram
    class RestApiApplication {
        +main(String[] args)
    }
    
    class ServletInitializer {
        +configure(SpringApplicationBuilder application)
    }
    
    class ApiController {
        -ApiService apiService
        +getAllEntities() List~Entity~
        +getEntityById(Long id) ResponseEntity~Entity~
        +createEntity(Entity entity) Entity
        +updateEntity(Long id, Entity entity) ResponseEntity~Entity~
        +deleteEntity(Long id) ResponseEntity~Void~
    }
    
    class ApiService {
        -EntityRepository entityRepository
        +getAllEntities() List~Entity~
        +getEntityById(Long id) ResponseEntity~Entity~
        +createEntity(Entity entity) Entity
        +updateEntity(Long id, Entity entityDetails) ResponseEntity~Entity~
        +deleteEntity(Long id) ResponseEntity~Void~
    }
    
    class EntityRepository {
        <<interface>>
        +findAll() List~Entity~
        +findById(Long id) Optional~Entity~
        +save(Entity entity) Entity
        +delete(Entity entity)
    }
    
    class Entity {
        -Long id
        -String name
        -String description
        +getId()
        +setId(Long id)
        +getName()
        +setName(String name)
        +getDescription()
        +setDescription(String description)
    }

    class WildFlyDataSourceConfig {
        +dataSource() DataSource
    }
    
    RestApiApplication --> ApiController
    ServletInitializer --|> SpringBootServletInitializer
    ApiController --> ApiService
    ApiService --> EntityRepository
    EntityRepository --> Entity
    WildFlyDataSourceConfig --> DataSource
```

### Diagrama de Secuencia - Crear Entidad

```mermaid
sequenceDiagram
    participant Client
    participant ApiController
    participant ApiService
    participant EntityRepository
    participant Database

    Client->>ApiController: POST /data/entities
    ApiController->>ApiService: createEntity(entity)
    ApiService->>EntityRepository: save(entity)
    EntityRepository->>Database: INSERT INTO entities
    Database-->>EntityRepository: Entity saved
    EntityRepository-->>ApiService: Entity
    ApiService-->>ApiController: Entity
    ApiController-->>Client: 200 OK + Entity
```

### Diagrama de Secuencia - Obtener Todas las Entidades

```mermaid
sequenceDiagram
    participant Client
    participant ApiController
    participant ApiService
    participant EntityRepository
    participant Database

    Client->>ApiController: GET /data/entities
    ApiController->>ApiService: getAllEntities()
    ApiService->>EntityRepository: findAll()
    EntityRepository->>Database: SELECT * FROM entities
    Database-->>EntityRepository: List of entities
    EntityRepository-->>ApiService: List~Entity~
    ApiService-->>ApiController: List~Entity~
    ApiController-->>Client: 200 OK + List~Entity~
```

## 🚀 Instrucciones de Configuración

### Prerrequisitos

- Java 17 o superior
- Maven 3.6+
- WildFly 27.0.1 (opcional, para despliegue en servidor)

### Clonar el repositorio

```bash
git clone <repository-url>
cd wildfly-dummy
```

### Compilar el proyecto

```bash
# Compilar WAR para WildFly
mvn clean package -DskipTests

# Compilar y ejecutar tests
mvn clean package
```

### Ejecutar en modo standalone (JAR)

```bash
# Ejecutar directamente con Maven
mvn spring-boot:run

# O ejecutar el JAR
java -jar target/spring-boot-rest-api-0.0.1-SNAPSHOT.war.original
```

## 📡 Endpoints de la API

### Modo Standalone
Base URL: `http://localhost:8080`

### Modo WildFly
Base URL: `http://localhost:8080/api`

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/data/entities` | Obtener todas las entidades |
| GET | `/data/entities/{id}` | Obtener entidad por ID |
| POST | `/data/entities` | Crear nueva entidad |
| PUT | `/data/entities/{id}` | Actualizar entidad existente |
| DELETE | `/data/entities/{id}` | Eliminar entidad |

### Ejemplos de uso

#### Standalone Mode

```bash
# Listar todas las entidades
curl http://localhost:8080/data/entities

# Crear una nueva entidad
curl -X POST http://localhost:8080/data/entities \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Mi Entidad",
    "description": "Descripción de ejemplo"
  }'

# Obtener entidad por ID
curl http://localhost:8080/data/entities/1

# Actualizar entidad
curl -X PUT http://localhost:8080/data/entities/1 \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Entidad Actualizada",
    "description": "Nueva descripción"
  }'

# Eliminar entidad
curl -X DELETE http://localhost:8080/data/entities/1
```

#### WildFly Mode

```bash
# Listar todas las entidades
curl http://localhost:8080/api/data/entities

# Crear una nueva entidad
curl -X POST http://localhost:8080/api/data/entities \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Mi Entidad",
    "description": "Descripción de ejemplo"
  }'

# Usar el script de pruebas (ajustado para WildFly)
# Editar test-api.sh y agregar /api al path
./test-api.sh
```

## 🗄️ Configuración de Base de Datos

### SQLite (Desarrollo - Modo Standalone)

Por defecto, la aplicación usa SQLite en modo standalone:

```properties
# application-sqlite.properties
spring.datasource.url=jdbc:sqlite:./data/database.db
spring.datasource.driver-class-name=org.sqlite.JDBC
spring.jpa.database-platform=org.hibernate.community.dialect.SQLiteDialect
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true
```

### SQLite en WildFly

Requiere configuración JNDI (ver [NEXT_STEPS.md](NEXT_STEPS.md)):

```properties
# application-wildfly-sqlite.properties
spring.datasource.jndi-name=java:jboss/datasources/SQLiteDS
spring.jpa.database-platform=org.hibernate.community.dialect.SQLiteDialect
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true
```

### PostgreSQL (Producción)

Para migrar a PostgreSQL:

#### Modo Standalone

```bash
# Activar perfil postgres
export SPRING_PROFILES_ACTIVE=postgres

# O modificar application.properties
spring.profiles.active=postgres
```

#### Modo WildFly

Ver [WILDFLY_DEPLOYMENT.md](WILDFLY_DEPLOYMENT.md) para configuración completa de PostgreSQL en WildFly.

## 🧪 Testing

### Ejecutar tests

```bash
mvn test
```

### Cobertura de tests

El proyecto incluye tests para:
- ✅ Contexto de aplicación
- ✅ Carga de configuración

**Nota**: Los tests de controladores, servicios y repositorios están pendientes de implementación.

## 🛠️ Tecnologías Utilizadas

- **Spring Boot 3.1.5** - Framework principal
- **Spring Data JPA** - Capa de persistencia
- **Hibernate 6.2** - ORM
- **Hibernate Community Dialects** - Dialecto SQLite
- **SQLite 3.43.0** - Base de datos embebida
- **PostgreSQL Driver** - Soporte para PostgreSQL
- **Jakarta EE 9+** - Especificaciones Jakarta Persistence, Servlet
- **JUnit 5** - Framework de testing
- **Maven** - Gestión de dependencias
- **WildFly 27.0.1** - Application Server

## 📝 Notas Importantes

### Generación de IDs

El proyecto usa `GenerationType.IDENTITY` para generar IDs automáticamente, compatible tanto con SQLite como PostgreSQL:

```java
@Id
@GeneratedValue(strategy = GenerationType.IDENTITY)
private Long id;
```

### Dialecto SQLite

Se utiliza el dialecto de Hibernate Community (`org.hibernate.community.dialect.SQLiteDialect`) incluido en `hibernate-community-dialects`.

### Empaquetado Dual

- **WAR**: Para despliegue en WildFly
- **JAR ejecutable**: Generado como `.war.original` para ejecución standalone

### Context Path

- **Standalone**: Endpoints directamente en `/data/*`
- **WildFly**: Endpoints con context-root `/api` → `/api/data/*`

## 🔄 Mejoras Futuras

- [ ] Implementar paginación en endpoints
- [ ] Agregar validaciones con `@Valid`
- [ ] Implementar seguridad con Spring Security
- [ ] Agregar documentación con Swagger/OpenAPI
- [ ] Implementar caché con Redis
- [ ] Agregar manejo de excepciones global
- [ ] Implementar logging estructurado
- [ ] Agregar métricas con Actuator
- [x] **Soporte para despliegue en WildFly**
- [x] **Compatibilidad dual: SQLite y PostgreSQL**
- [ ] Implementar tests completos (controllers, services, repositories)

## 📚 Documentación Adicional

- **[WILDFLY_DEPLOYMENT.md](WILDFLY_DEPLOYMENT.md)** - Guía completa de despliegue en WildFly
  - Instalación de WildFly
  - Configuración de DataSources (SQLite y PostgreSQL)
  - Despliegue paso a paso
  - Troubleshooting y comandos útiles

- **[MIGRATION_SUMMARY.md](MIGRATION_SUMMARY.md)** - Resumen de cambios para WildFly
  - Cambios en archivos existentes
  - Archivos nuevos creados
  - Impacto de los cambios
  - Matriz de compatibilidad

- **[NEXT_STEPS.md](NEXT_STEPS.md)** - Guía rápida de despliegue
  - Pasos de instalación y configuración
  - Comandos de validación
  - Troubleshooting común

## 🔀 Diferencias entre Modos de Ejecución

| Aspecto | Standalone (JAR) | WildFly (WAR) |
|---------|------------------|---------------|
| **Empaquetado** | WAR ejecutable (`.war.original`) | WAR desplegable (`.war`) |
| **Servidor** | Tomcat embebido | WildFly 27 |
| **DataSource** | Auto-configuración Spring Boot | JNDI Lookup |
| **URL Base** | `http://localhost:8080/data/*` | `http://localhost:8080/api/data/*` |
| **Perfiles** | `sqlite`, `postgres` | `wildfly-sqlite`, `wildfly-postgres` |
| **Inicio** | `java -jar` o `mvn spring-boot:run` | Deploy en WildFly |
| **Logs** | Console/archivo local | WildFly logs (`server.log`) |

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo la licencia MIT.

## 👥 Contribuciones

Las contribuciones son bienvenidas. Por favor, abre un issue o pull request para sugerencias o mejoras.