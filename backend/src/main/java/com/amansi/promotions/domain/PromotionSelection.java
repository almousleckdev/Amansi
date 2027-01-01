package com.amansi.promotions.domain;

import java.util.List;
import java.util.UUID;

public record PromotionSelection(SelectionKind kind, List<UUID> itemIds) {

    public PromotionSelection {
        itemIds = itemIds.stream().distinct().sorted().toList();
        if ((kind == SelectionKind.MENU) != itemIds.isEmpty()) {
            throw new IllegalArgumentException("choose at least one dish or group, and none for the whole menu");
        }
    }

    public static PromotionSelection wholeMenu() {
        return new PromotionSelection(SelectionKind.MENU, List.of());
    }

    public static PromotionSelection groups(List<UUID> groupIds) {
        return new PromotionSelection(SelectionKind.GROUPS, groupIds);
    }

    public static PromotionSelection dishes(List<UUID> dishIds) {
        return new PromotionSelection(SelectionKind.DISHES, dishIds);
    }

    public boolean isWholeMenu() {
        return kind == SelectionKind.MENU;
    }

    public boolean covers(OrderedDish dish) {
        return switch (kind) {
            case MENU -> true;
            case GROUPS -> itemIds.stream().anyMatch(dish.groupIds()::contains);
            case DISHES -> itemIds.contains(dish.productId());
        };
    }
}
