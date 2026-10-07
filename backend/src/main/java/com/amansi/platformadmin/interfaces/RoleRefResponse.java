package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.RoleRef;
import java.util.UUID;

public record RoleRefResponse(UUID id, String name) {

    static RoleRefResponse from(RoleRef role) {
        return new RoleRefResponse(role.id(), role.name());
    }
}
