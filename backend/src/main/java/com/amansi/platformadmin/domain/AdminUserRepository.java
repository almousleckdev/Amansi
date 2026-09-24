package com.amansi.platformadmin.domain;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface AdminUserRepository {
    Optional<AdminUser> findById(UUID id);
    Optional<AdminUser> findByUsername(String username);
    List<AdminUser> findAll();
    long count();
    void save(AdminUser adminUser);
}
