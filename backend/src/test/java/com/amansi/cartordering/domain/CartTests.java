package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.ProductSpec;
import com.amansi.sharedkernel.ProductSpec.OptionGroupSpec;
import com.amansi.sharedkernel.ProductSpec.OptionSpec;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class CartTests {

    private static final Instant NOW = Instant.parse("2026-09-25T12:00:00Z");
    private static final UUID CUSTOMER = UUID.randomUUID();
    private static final UUID BUSINESS = UUID.randomUUID();
    private static final UUID LOCATION = UUID.randomUUID();
    private static final UUID REGULAR = UUID.randomUUID();
    private static final UUID LARGE = UUID.randomUUID();
    private static final UUID EGG = UUID.randomUUID();
    private static final CartLimits LIMITS = new CartLimits(20, 30);

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    private static final UUID RIZ = UUID.randomUUID();

    private static ProductSpec riz() {
        return new ProductSpec(RIZ, xof(2500), List.of(
            new OptionGroupSpec(UUID.randomUUID(), true, 1, 1,
                List.of(new OptionSpec(REGULAR, xof(0)), new OptionSpec(LARGE, xof(500)))),
            new OptionGroupSpec(UUID.randomUUID(), false, 0, 2, List.of(new OptionSpec(EGG, xof(200))))));
    }

    private static ProductSpec plain(long price) {
        return new ProductSpec(UUID.randomUUID(), xof(price), List.of());
    }

    private static Cart cart() {
        return Cart.start(CUSTOMER, BUSINESS, LOCATION, NOW);
    }

    @Test
    void startCreatesAnEmptyActiveCartForTheCustomerBusinessAndLocation() {
        var cart = cart();

        assertThat(cart.status()).isEqualTo(CartStatus.ACTIVE);
        assertThat(cart.customerId()).isEqualTo(CUSTOMER);
        assertThat(cart.businessId()).isEqualTo(BUSINESS);
        assertThat(cart.locationId()).isEqualTo(LOCATION);
        assertThat(cart.lines()).isEmpty();
        assertThat(cart.createdAt()).isEqualTo(NOW);
        assertThat(cart.updatedAt()).isEqualTo(NOW);
    }

    @Test
    void addLineStoresTheAddTimeUnitPriceIncludingOptionDeltas() {
        var cart = cart();

        var line = cart.addLine(LOCATION, riz(), List.of(LARGE, EGG), 2, LIMITS, NOW);

        assertThat(line.unitPrice()).isEqualTo(xof(3200));
        assertThat(line.quantity()).isEqualTo(2);
        assertThat(line.optionIds()).containsExactlyInAnyOrder(LARGE, EGG);
        assertThat(cart.lines()).containsExactly(line);
    }

    @Test
    void theSameProductAndOptionsMergeIntoOneLineAndKeepTheOriginalUnitPrice() {
        var cart = cart();
        var first = cart.addLine(LOCATION, riz(), List.of(REGULAR), 1, LIMITS, NOW);
        var later = NOW.plus(Duration.ofMinutes(5));

        var merged = cart.addLine(LOCATION, riz(), List.of(REGULAR), 2, LIMITS, later);

        assertThat(cart.lines()).hasSize(1);
        assertThat(merged).isSameAs(first);
        assertThat(merged.quantity()).isEqualTo(3);
        assertThat(merged.unitPrice()).isEqualTo(xof(2500));
        assertThat(merged.updatedAt()).isEqualTo(later);
        assertThat(cart.updatedAt()).isEqualTo(later);
    }

    @Test
    void aMergeKeepsTheOriginalUnitPriceEvenWhenTheProductPriceHasChanged() {
        var cart = cart();
        var original = new ProductSpec(RIZ, xof(2500), List.of(
            new OptionGroupSpec(UUID.randomUUID(), false, 0, 1, List.of(new OptionSpec(LARGE, xof(500))))));
        var repriced = new ProductSpec(RIZ, xof(2800), List.of(
            new OptionGroupSpec(UUID.randomUUID(), false, 0, 1, List.of(new OptionSpec(LARGE, xof(700))))));
        cart.addLine(LOCATION, original, List.of(LARGE), 1, LIMITS, NOW);

        var merged = cart.addLine(LOCATION, repriced, List.of(LARGE), 2, LIMITS, NOW.plusSeconds(60));

        assertThat(cart.lines()).hasSize(1);
        assertThat(merged.quantity()).isEqualTo(3);
        assertThat(merged.unitPrice()).isEqualTo(xof(3000));
    }

    @Test
    void anAddRejectedByOptionValidationLeavesAnExistingLineUntouched() {
        var cart = cart();
        var line = cart.addLine(LOCATION, riz(), List.of(REGULAR), 2, LIMITS, NOW);
        var unitPrice = line.unitPrice();

        assertThatThrownBy(() -> cart.addLine(LOCATION, riz(), List.of(), 1, LIMITS, NOW.plusSeconds(60)))
            .isInstanceOf(IllegalArgumentException.class);

        assertThat(cart.lines()).containsExactly(line);
        assertThat(line.quantity()).isEqualTo(2);
        assertThat(line.unitPrice()).isEqualTo(unitPrice);
        assertThat(line.updatedAt()).isEqualTo(NOW);
        assertThat(cart.updatedAt()).isEqualTo(NOW);
    }

    @Test
    void theOrderOfOptionsDoesNotChangeALinesIdentity() {
        var cart = cart();
        cart.addLine(LOCATION, riz(), List.of(LARGE, EGG), 1, LIMITS, NOW);

        cart.addLine(LOCATION, riz(), List.of(EGG, LARGE), 1, LIMITS, NOW);

        assertThat(cart.lines()).hasSize(1);
        assertThat(cart.lines().get(0).quantity()).isEqualTo(2);
    }

    @Test
    void differentOptionSetsAreSeparateLines() {
        var cart = cart();

        cart.addLine(LOCATION, riz(), List.of(REGULAR), 1, LIMITS, NOW);
        cart.addLine(LOCATION, riz(), List.of(LARGE), 1, LIMITS, NOW);
        cart.addLine(LOCATION, riz(), List.of(LARGE, EGG), 1, LIMITS, NOW);

        assertThat(cart.lines()).hasSize(3);
    }

    @Test
    void quantityMustBeBetweenOneAndTheLimit() {
        var cart = cart();

        assertThatThrownBy(() -> cart.addLine(LOCATION, plain(1000), List.of(), 0, LIMITS, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> cart.addLine(LOCATION, plain(1000), List.of(), 21, LIMITS, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThat(cart.addLine(LOCATION, plain(1000), List.of(), 20, LIMITS, NOW).quantity()).isEqualTo(20);
    }

    @Test
    void aMergedQuantityAboveTheLimitIsRejectedAndLeavesTheLineUnchanged() {
        var cart = cart();
        var product = plain(1000);
        cart.addLine(LOCATION, product, List.of(), 15, LIMITS, NOW);

        assertThatThrownBy(() -> cart.addLine(LOCATION, product, List.of(), 6, LIMITS, NOW))
            .isInstanceOf(IllegalArgumentException.class);

        assertThat(cart.lines().get(0).quantity()).isEqualTo(15);
    }

    @Test
    void aCartHoldsAtMostThirtyLines() {
        var cart = cart();
        for (int i = 0; i < 30; i++) {
            cart.addLine(LOCATION, plain(1000 + i), List.of(), 1, LIMITS, NOW);
        }

        assertThatThrownBy(() -> cart.addLine(LOCATION, plain(5000), List.of(), 1, LIMITS, NOW))
            .isInstanceOf(ConflictException.class);
        assertThat(cart.lines()).hasSize(30);
    }

    @Test
    void mergingIntoAnExistingLineIsAllowedAtTheLineLimit() {
        var cart = cart();
        var product = plain(1000);
        cart.addLine(LOCATION, product, List.of(), 1, LIMITS, NOW);
        for (int i = 0; i < 29; i++) {
            cart.addLine(LOCATION, plain(2000 + i), List.of(), 1, LIMITS, NOW);
        }

        cart.addLine(LOCATION, product, List.of(), 1, LIMITS, NOW);

        assertThat(cart.lines()).hasSize(30);
        assertThat(cart.lines().get(0).quantity()).isEqualTo(2);
    }

    @Test
    void addingFromAnotherLocationIsAConflict() {
        var cart = cart();
        cart.addLine(LOCATION, plain(1000), List.of(), 1, LIMITS, NOW);

        assertThatThrownBy(() -> cart.addLine(UUID.randomUUID(), plain(1000), List.of(), 1, LIMITS, NOW))
            .isInstanceOf(ConflictException.class);
        assertThat(cart.lines()).hasSize(1);
    }

    @Test
    void anInactiveCartRefusesNewLines() {
        var cart = cart();
        cart.abandon(NOW);

        assertThatThrownBy(() -> cart.addLine(LOCATION, plain(1000), List.of(), 1, LIMITS, NOW))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void optionRulesAreEnforcedWhenAdding() {
        var cart = cart();

        assertThatThrownBy(() -> cart.addLine(LOCATION, riz(), List.of(), 1, LIMITS, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> cart.addLine(LOCATION, riz(), List.of(REGULAR, LARGE), 1, LIMITS, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> cart.addLine(LOCATION, riz(), List.of(REGULAR, UUID.randomUUID()), 1, LIMITS, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> cart.addLine(LOCATION, riz(), List.of(REGULAR, REGULAR), 1, LIMITS, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThat(cart.lines()).isEmpty();
    }

    @Test
    void changeQuantitySetsTheQuantityAndRejectsInvalidValues() {
        var cart = cart();
        var line = cart.addLine(LOCATION, plain(1000), List.of(), 2, LIMITS, NOW);
        var later = NOW.plusSeconds(60);

        cart.changeQuantity(line.id(), 7, LIMITS, later);

        assertThat(line.quantity()).isEqualTo(7);
        assertThat(line.updatedAt()).isEqualTo(later);
        assertThatThrownBy(() -> cart.changeQuantity(line.id(), 0, LIMITS, later)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> cart.changeQuantity(line.id(), 21, LIMITS, later)).isInstanceOf(IllegalArgumentException.class);
        assertThat(line.quantity()).isEqualTo(7);
    }

    @Test
    void changeQuantityOnAnUnknownLineIsNotFound() {
        assertThatThrownBy(() -> cart().changeQuantity(UUID.randomUUID(), 2, LIMITS, NOW))
            .isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void removeLineRemovesOnlyThatLine() {
        var cart = cart();
        var keep = cart.addLine(LOCATION, plain(1000), List.of(), 1, LIMITS, NOW);
        var drop = cart.addLine(LOCATION, plain(2000), List.of(), 1, LIMITS, NOW);

        cart.removeLine(drop.id(), NOW);

        assertThat(cart.lines()).containsExactly(keep);
        assertThat(cart.status()).isEqualTo(CartStatus.ACTIVE);
    }

    @Test
    void removingTheLastLineAbandonsTheCart() {
        var cart = cart();
        var only = cart.addLine(LOCATION, plain(1000), List.of(), 1, LIMITS, NOW);

        cart.removeLine(only.id(), NOW);

        assertThat(cart.lines()).isEmpty();
        assertThat(cart.status()).isEqualTo(CartStatus.ABANDONED);
    }

    @Test
    void removeLineOnAnUnknownLineIsNotFound() {
        assertThatThrownBy(() -> cart().removeLine(UUID.randomUUID(), NOW)).isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void abandonMarksTheCartAbandoned() {
        var cart = cart();
        var later = NOW.plusSeconds(30);

        cart.abandon(later);

        assertThat(cart.status()).isEqualTo(CartStatus.ABANDONED);
        assertThat(cart.updatedAt()).isEqualTo(later);
    }

    @Test
    void theLinesViewCannotBeModifiedFromOutside() {
        var cart = cart();
        cart.addLine(LOCATION, plain(1000), List.of(), 1, LIMITS, NOW);

        assertThatThrownBy(() -> cart.lines().clear()).isInstanceOf(UnsupportedOperationException.class);
    }

    @Test
    void reconstituteRestoresEveryField() {
        var lineId = UUID.randomUUID();
        var line = CartLine.reconstitute(lineId, RIZ, Set.of(LARGE), 3, xof(3000), NOW, NOW.plusSeconds(10));
        var id = UUID.randomUUID();

        var restored = Cart.reconstitute(id, CUSTOMER, BUSINESS, LOCATION, CartStatus.ACTIVE, new ArrayList<>(List.of(line)), NOW, NOW.plusSeconds(20));

        assertThat(restored.id()).isEqualTo(id);
        assertThat(restored.lines()).containsExactly(line);
        assertThat(restored.updatedAt()).isEqualTo(NOW.plusSeconds(20));
    }
}
