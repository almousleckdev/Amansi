package com.amansi.platformadmin.application;

import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@NamedInterface
@Service
public class ActiveAdminQuery {

    private final AdminUserRepository admins;

    public ActiveAdminQuery(AdminUserRepository admins) {
        this.admins = admins;
    }

    @Transactional(readOnly = true)
    public List<UUID> activeAdminIds() {
        return admins.findAll().stream().filter(AdminUser::isActive).map(AdminUser::id).toList();
    }
}
