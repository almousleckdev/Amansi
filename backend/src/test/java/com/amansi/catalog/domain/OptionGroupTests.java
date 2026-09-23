package com.amansi.catalog.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class OptionGroupTests {

    @Test
    void creatingAnOptionGroupWithABlankNameThrows() {
        assertThatThrownBy(() -> OptionGroup.create(" ", false, 0, 1, 0))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void maxSelectionsBelowMinSelectionsThrows() {
        assertThatThrownBy(() -> OptionGroup.create("Toppings", false, 2, 1, 0))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void negativeMinSelectionsThrows() {
        assertThatThrownBy(() -> OptionGroup.create("Toppings", false, -1, 1, 0))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aRequiredGroupWithZeroMaxSelectionsThrows() {
        assertThatThrownBy(() -> OptionGroup.create("Toppings", true, 0, 0, 0))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void addingAnOptionMakesItVisible() {
        var group = OptionGroup.create("Toppings", false, 0, 3, 0);
        var option = Option.create("Extra Cheese", Money.of(500, CurrencyCode.XOF), 0);

        group.addOption(option);

        assertThat(group.options()).containsExactly(option);
    }

    @Test
    void removingAnUnknownOptionThrows() {
        var group = OptionGroup.create("Toppings", false, 0, 3, 0);

        assertThatThrownBy(() -> group.removeOption(UUID.randomUUID()))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void reorderingUpdatesTheDisplayOrder() {
        var group = OptionGroup.create("Toppings", false, 0, 3, 0);

        group.reorder(5);

        assertThat(group.displayOrder()).isEqualTo(5);
    }
}
