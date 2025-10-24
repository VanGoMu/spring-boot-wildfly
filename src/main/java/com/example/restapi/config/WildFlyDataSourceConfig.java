package com.example.restapi.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;
import org.springframework.jdbc.datasource.lookup.JndiDataSourceLookup;

import javax.sql.DataSource;

/**
 * Configuración de DataSource para WildFly usando JNDI
 */
@Configuration
@EnableJpaRepositories(basePackages = "com.example.restapi.repository")
@Profile({"wildfly-sqlite", "wildfly-postgres"})  // Only active for WildFly modes
public class WildFlyDataSourceConfig {

    /**
     * DataSource para SQLite en WildFly
     */
    @Bean
    @Profile("wildfly-sqlite")
    public DataSource sqliteDataSource() {
        JndiDataSourceLookup dataSourceLookup = new JndiDataSourceLookup();
        return dataSourceLookup.getDataSource("java:jboss/datasources/SQLiteDS");
    }

    /**
     * DataSource para PostgreSQL en WildFly
     */
    @Bean
    @Profile("wildfly-postgres")
    public DataSource postgresDataSource() {
        JndiDataSourceLookup dataSourceLookup = new JndiDataSourceLookup();
        return dataSourceLookup.getDataSource("java:jboss/datasources/PostgresDS");
    }
}
