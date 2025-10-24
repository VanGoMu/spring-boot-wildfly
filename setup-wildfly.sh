#!/bin/bash

# ============================================================================
# Script de Configuración de WildFly para Spring Boot REST API
# ============================================================================

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
WILDFLY_VERSION="27.0.1.Final"
WILDFLY_ZIP="wildfly-${WILDFLY_VERSION}.zip"
WILDFLY_URL="https://github.com/wildfly/wildfly/releases/download/${WILDFLY_VERSION}/${WILDFLY_ZIP}"
INSTALL_DIR="${HOME}/wildfly"
SQLITE_VERSION="3.43.0.0"

echo -e "${BLUE}============================================${NC}"
echo -e "${BLUE}WildFly Setup for Spring Boot REST API${NC}"
echo -e "${BLUE}============================================${NC}\n"

# Function to print step header
print_step() {
    echo -e "\n${YELLOW}>>> $1${NC}"
}

# Function to print success
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

# Function to print error
print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Check if WildFly is already installed
if [ -d "${INSTALL_DIR}/wildfly-${WILDFLY_VERSION}" ]; then
    echo -e "${YELLOW}WildFly ${WILDFLY_VERSION} already installed at ${INSTALL_DIR}${NC}"
    read -p "Do you want to reinstall? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        export JBOSS_HOME="${INSTALL_DIR}/wildfly-${WILDFLY_VERSION}"
        echo -e "${GREEN}Using existing installation: ${JBOSS_HOME}${NC}"
        SKIP_INSTALL=true
    else
        rm -rf "${INSTALL_DIR}/wildfly-${WILDFLY_VERSION}"
        SKIP_INSTALL=false
    fi
else
    SKIP_INSTALL=false
fi

# Step 1: Download and install WildFly
if [ "$SKIP_INSTALL" = false ]; then
    print_step "Step 1: Installing WildFly ${WILDFLY_VERSION}"
    
    mkdir -p "${INSTALL_DIR}"
    cd "${INSTALL_DIR}"
    
    if [ ! -f "${WILDFLY_ZIP}" ]; then
        echo "Downloading WildFly..."
        wget "${WILDFLY_URL}"
        print_success "Download complete"
    else
        print_success "WildFly ZIP already downloaded"
    fi
    
    echo "Extracting WildFly..."
    unzip -q "${WILDFLY_ZIP}"
    print_success "WildFly extracted to ${INSTALL_DIR}/wildfly-${WILDFLY_VERSION}"
fi

export JBOSS_HOME="${INSTALL_DIR}/wildfly-${WILDFLY_VERSION}"

# Step 2: Install SQLite JDBC Module
print_step "Step 2: Installing SQLite JDBC Module"

SQLITE_MODULE_DIR="${JBOSS_HOME}/modules/org/xerial/sqlite/main"
mkdir -p "${SQLITE_MODULE_DIR}"

# Find SQLite JAR in Maven local repository
SQLITE_JAR="${HOME}/.m2/repository/org/xerial/sqlite-jdbc/${SQLITE_VERSION}/sqlite-jdbc-${SQLITE_VERSION}.jar"

if [ ! -f "${SQLITE_JAR}" ]; then
    print_error "SQLite JDBC not found in Maven repository"
    echo "Please run: mvn dependency:resolve"
    exit 1
fi

cp "${SQLITE_JAR}" "${SQLITE_MODULE_DIR}/"
print_success "SQLite JDBC driver copied"

# Create module.xml
cat > "${SQLITE_MODULE_DIR}/module.xml" << 'EOF'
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

print_success "module.xml created"

# Step 3: Create CLI configuration script
print_step "Step 3: Creating WildFly configuration script"

cat > "${INSTALL_DIR}/configure-datasource.cli" << 'EOFCLI'
# Connect to WildFly
connect

# Install SQLite JDBC Driver
/subsystem=datasources/jdbc-driver=sqlite:add(\
  driver-name=sqlite, \
  driver-module-name=org.xerial.sqlite, \
  driver-class-name=org.sqlite.JDBC)

# Create SQLite DataSource
data-source add \
  --name=SQLiteDS \
  --jndi-name=java:jboss/datasources/SQLiteDS \
  --driver-name=sqlite \
  --connection-url=jdbc:sqlite:/tmp/wildfly-api.db \
  --enabled=true

# Exit
exit
EOFCLI

print_success "Configuration script created: ${INSTALL_DIR}/configure-datasource.cli"

# Step 4: Instructions
print_step "Step 4: Next Steps"

echo -e "\n${GREEN}WildFly has been installed successfully!${NC}\n"

echo -e "${BLUE}To complete the setup:${NC}\n"

echo "1. Start WildFly:"
echo -e "   ${YELLOW}cd ${JBOSS_HOME}${NC}"
echo -e "   ${YELLOW}./bin/standalone.sh${NC}\n"

echo "2. In a new terminal, configure the DataSource:"
echo -e "   ${YELLOW}cd ${JBOSS_HOME}${NC}"
echo -e "   ${YELLOW}./bin/jboss-cli.sh --file=${INSTALL_DIR}/configure-datasource.cli${NC}\n"

echo "3. Deploy the application:"
echo -e "   ${YELLOW}cp target/spring-boot-rest-api-0.0.1-SNAPSHOT.war ${JBOSS_HOME}/standalone/deployments/${NC}\n"

echo "4. Validate deployment:"
echo -e "   ${YELLOW}./validate-wildfly-deployment.sh${NC}\n"

echo -e "${BLUE}Environment variables:${NC}"
echo -e "   JBOSS_HOME=${JBOSS_HOME}\n"

echo -e "${GREEN}Setup complete! ✓${NC}"
