package com.example.restapi.service;

import com.example.restapi.model.Entity;
import com.example.restapi.repository.EntityRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class ApiService {

    @Autowired
    private EntityRepository entityRepository;

    public List<Entity> getAllEntities() {
        return entityRepository.findAll();
    }

    public ResponseEntity<Entity> getEntityById(Long id) {
        return entityRepository.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    public Entity createEntity(Entity entity) {
        return entityRepository.save(entity);
    }

    public ResponseEntity<Entity> updateEntity(Long id, Entity entityDetails) {
        return entityRepository.findById(id)
                .map(entity -> {
                    entity.setName(entityDetails.getName());
                    entity.setDescription(entityDetails.getDescription());
                    return ResponseEntity.ok(entityRepository.save(entity));
                })
                .orElse(ResponseEntity.notFound().build());
    }

    public ResponseEntity<Void> deleteEntity(Long id) {
        return entityRepository.findById(id)
                .map(entity -> {
                    entityRepository.delete(entity);
                    return ResponseEntity.ok().<Void>build();
                })
                .orElse(ResponseEntity.notFound().build());
    }
}