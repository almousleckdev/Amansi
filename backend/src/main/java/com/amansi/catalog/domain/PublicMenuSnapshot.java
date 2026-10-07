package com.amansi.catalog.domain;


import java.util.List;

public record PublicMenuSnapshot(List<PublicMenuGroupSnapshot> menuGroups, List<PublicProductSnapshot> uncategorized) {
}
