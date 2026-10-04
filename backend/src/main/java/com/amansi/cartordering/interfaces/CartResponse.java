package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.CartView;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record CartResponse(
    @Nullable Location location,
    List<Line> lines,
    Price subtotal,
    boolean canOrder,
    @Nullable String cannotOrderReason) {

    public record Location(UUID id, String name, String businessDisplayName) {
    }

    public record Option(UUID id, @Nullable String name) {
    }

    public record Line(
        UUID id,
        UUID productId,
        @Nullable String productName,
        @Nullable String imageUrl,
        List<Option> options,
        int quantity,
        Price unitPrice,
        @Nullable Price currentUnitPrice,
        boolean priceChanged,
        @Nullable Price lineTotal,
        boolean available) {
    }

    public record Price(long amountMinorUnits, String currency) {

        static @Nullable Price from(@Nullable Money money) {
            return money == null ? null : new Price(money.amountMinorUnits(), money.currency().name());
        }
    }

    public static CartResponse from(CartView view) {
        return new CartResponse(
            view.location() == null
                ? null
                : new Location(view.location().id(), view.location().name(), view.location().businessDisplayName()),
            view.lines().stream().map(CartResponse::lineOf).toList(),
            Price.from(view.subtotal()),
            view.canOrder(),
            view.cannotOrderReason());
    }

    private static Line lineOf(CartView.LineView line) {
        return new Line(
            line.id(), line.productId(), line.productName(), line.imageUrl(),
            line.options().stream().map(option -> new Option(option.id(), option.name())).toList(),
            line.quantity(), Price.from(line.unitPrice()), Price.from(line.currentUnitPrice()), line.priceChanged(),
            Price.from(line.lineTotal()), line.available());
    }
}
