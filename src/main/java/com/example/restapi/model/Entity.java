package com.example.restapi.model;

import jakarta.persistence.*;

import org.hibernate.annotations.GenericGenerator;

@jakarta.persistence.Entity
@Table(name = "entities")
public class Entity {

    @Id
    @GeneratedValue(generator = "increment")
    @GenericGenerator(name = "increment", strategy = "increment")
    private Long id;

    @Column(nullable = false)
    private String name;

    private String description;

    // Constructors
    public Entity() {}

    public Entity(String name, String description) {
        this.name = name;
        this.description = description;
    }

    // Getters and Setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }
}