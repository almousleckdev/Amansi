package com.amansi.cartordering.domain;

import com.amansi.cartordering.domain.ProductSpec.OptionGroupSpec;
import com.amansi.cartordering.domain.ProductSpec.OptionSpec;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class ProductSpecTests {

    private static final UUID REGULAR = UUID.randomUUID();
    private static final UUID LARGE = UUID.randomUUID();
    private static final UUID EGG = UUID.randomUUID();
    private static final UUID CHEESE = UUID.randomUUID();
    private static final UUID FOREIGN = UUID.randomUUID();

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    private static ProductSpec rizGras() {
        return new ProductSpec(UUID.randomUUID(), xof(2500), List.of(
            new OptionGroupSpec(UUID.randomUUID(), true, 1, 1,
                List.of(new OptionSpec(REGULAR, xof(0)), new OptionSpec(LARGE, xof(500)))),
            new OptionGroupSpec(UUID.randomUUID(), false, 0, 2,
                List.of(new OptionSpec(EGG, xof(200)), new OptionSpec(CHEESE, xof(300))))));
    }

    @Test
    void unitPriceIsTheBasePriceWhenTheDefaultsAreChosen() {
        assertThat(rizGras().unitPriceFor(Set.of(REGULAR))).isEqualTo(xof(2500));
    }

    @Test
    void unitPriceAddsEveryChosenOptionsDelta() {
        assertThat(rizGras().unitPriceFor(Set.of(LARGE, EGG, CHEESE))).isEqualTo(xof(3500));
    }

    @Test
    void aProductWithoutOptionGroupsNeedsNoOptions() {
        var plain = new ProductSpec(UUID.randomUUID(), xof(1000), List.of());

        assertThat(plain.unitPriceFor(Set.of())).isEqualTo(xof(1000));
    }

    @Test
    void aRequiredGroupNeedsItsMinimum() {
        assertThatThrownBy(() -> rizGras().unitPriceFor(Set.of())).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> rizGras().unitPriceFor(Set.of(EGG))).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aGroupCannotExceedItsMaximum() {
        assertThatThrownBy(() -> rizGras().unitPriceFor(Set.of(REGULAR, LARGE))).isInstanceOf(IllegalArgumentException.class);

        var threeExtras = new ProductSpec(UUID.randomUUID(), xof(1000), List.of(
            new OptionGroupSpec(UUID.randomUUID(), false, 0, 2,
                List.of(new OptionSpec(EGG, xof(200)), new OptionSpec(CHEESE, xof(300)), new OptionSpec(FOREIGN, xof(100))))));
        assertThatThrownBy(() -> threeExtras.unitPriceFor(Set.of(EGG, CHEESE, FOREIGN))).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void anOptionThatDoesNotBelongToTheProductIsRejected() {
        assertThatThrownBy(() -> rizGras().unitPriceFor(Set.of(REGULAR, FOREIGN))).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void anOptionalGroupMayBeSkipped() {
        assertThat(rizGras().unitPriceFor(Set.of(LARGE))).isEqualTo(xof(3000));
    }
}
