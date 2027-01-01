package com.amansi.promotions.domain;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;
import java.util.stream.IntStream;

final class OneFreeDish {

    private OneFreeDish() {
    }

    static List<LineDiscount> linesOf(UUID promotionId, UUID dish, List<OrderedDish> ordered) {
        var cheapestFirst = IntStream.range(0, ordered.size())
            .filter(line -> ordered.get(line).productId().equals(dish))
            .boxed()
            .sorted(Comparator.comparingLong(line -> ordered.get(line).unitPrice()))
            .toList();
        var free = cheapestFirst.stream().mapToInt(line -> ordered.get(line).quantity()).sum() / 2;
        var lines = new ArrayList<LineDiscount>();
        for (var line : cheapestFirst) {
            var freeHere = Math.min(free, ordered.get(line).quantity());
            var amount = freeHere * ordered.get(line).unitPrice();
            if (amount > 0) {
                lines.add(new LineDiscount(line, promotionId, amount));
            }
            free -= freeHere;
        }
        return lines;
    }
}
