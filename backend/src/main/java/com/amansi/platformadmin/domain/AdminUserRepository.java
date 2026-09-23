package com.amansi.platformadmin.domain;

import java.util.Optional;
import java.util.UUID;

public interface AdminUserRepository {
    Optional<AdminUser> findById(UUID id);
    Optional<AdminUser> findByUsername(String username);
    long count();
    void save(AdminUser adminUser);
}
