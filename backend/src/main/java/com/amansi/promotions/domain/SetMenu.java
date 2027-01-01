package com.amansi.promotions.domain;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.UUID;

public final class SetMenu {

    private SetMenu() {
    }

    public static long savingOn(long priceOfItsDishes, long menuPrice) {
        return Math.max(0, Math.min(priceOfItsDishes - menuPrice, RestaurantDiscountLimit.of(priceOfItsDishes)));
    }

    static List<LineDiscount> linesOf(UUID promotionId, List<UUID> dishes, long menuPrice, List<OrderedDish> ordered) {
        var toTake = new HashMap<UUID, Integer>();
        var menus = dishes.stream().mapToInt(dish -> quantityOf(dish, ordered)).min().orElse(0);
        dishes.forEach(dish -> toTake.put(dish, menus));
        var priceOfDishes = dishes.stream().mapToLong(dish -> basePriceOf(dish, ordered)).sum();
        var saving = Math.multiplyExact(savingOn(priceOfDishes, menuPrice), (long) menus);
        if (saving == 0) {
            return List.of();
        }
        var lines = new ArrayList<LineDiscount>();
        var priceOfMenus = Math.multiplyExact(priceOfDishes, (long) menus);
        var counted = 0L;
        var shared = 0L;
        for (var index = 0; index < ordered.size(); index++) {
            var dish = ordered.get(index);
            var taken = Math.min(toTake.getOrDefault(dish.productId(), 0), dish.quantity());
            counted += taken * dish.basePrice();
            var amount = Math.floorDiv(Math.multiplyExact(saving, counted), priceOfMenus) - shared;
            if (amount > 0) {
                lines.add(new LineDiscount(index, promotionId, amount));
                shared += amount;
            }
            toTake.merge(dish.productId(), -taken, Integer::sum);
        }
        return lines;
    }

    private static int quantityOf(UUID dish, List<OrderedDish> ordered) {
        return ordered.stream().filter(line -> line.productId().equals(dish)).mapToInt(OrderedDish::quantity).sum();
    }

    private static long basePriceOf(UUID dish, List<OrderedDish> ordered) {
        return ordered.stream().filter(line -> line.productId().equals(dish)).mapToLong(OrderedDish::basePrice).max().orElse(0);
    }
}
