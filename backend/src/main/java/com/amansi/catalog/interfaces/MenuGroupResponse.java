package com.amansi.catalog.interfaces;

import com.amansi.catalog.domain.MenuGroup;

import java.util.List;
import java.util.UUID;

public record MenuGroupResponse(UUID id, String name, int displayOrder, List<UUID> productIds) {

    public static MenuGroupResponse from(MenuGroup menuGroup) {
        return new MenuGroupResponse(
            menuGroup.id(), menuGroup.name(), menuGroup.displayOrder(), List.copyOf(menuGroup.productIds()));
    }
}
