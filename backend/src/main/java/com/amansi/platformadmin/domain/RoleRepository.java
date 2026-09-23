package com.amansi.platformadmin.domain;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface RoleRepository {
    Optional<Role> findById(UUID id);
    List<Role> findAll();
    void save(Role role);
}
