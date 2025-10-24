package com.example.restapi.controller;

import com.example.restapi.model.Entity;
import com.example.restapi.service.ApiService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/data")
public class ApiController {

    @Autowired
    private ApiService apiService;

    @GetMapping("/entities")
    public List<Entity> getAllEntities() {
        return apiService.getAllEntities();
    }

    @GetMapping("/entities/{id}")
    public ResponseEntity<Entity> getEntityById(@PathVariable Long id) {
        return apiService.getEntityById(id);
    }

    @PostMapping("/entities")
    public Entity createEntity(@RequestBody Entity entity) {
        return apiService.createEntity(entity);
    }

    @PutMapping("/entities/{id}")
    public ResponseEntity<Entity> updateEntity(@PathVariable Long id, @RequestBody Entity entity) {
        return apiService.updateEntity(id, entity);
    }

    @DeleteMapping("/entities/{id}")
    public ResponseEntity<Void> deleteEntity(@PathVariable Long id) {
        return apiService.deleteEntity(id);
    }
}