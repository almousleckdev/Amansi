package com.amansi.catalog.application;

import com.amansi.catalog.application.StorefrontMenuQueryService.PublicOption;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicOptionGroup;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicProduct;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PublicProductSpecTests {

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    private static final UUID REGULAR = UUID.randomUUID();
    private static final UUID LARGE = UUID.randomUUID();

    private static PublicProduct burger() {
        var size = new PublicOptionGroup(
            UUID.randomUUID(), "Size", true, 1, 1,
            List.of(new PublicOption(REGULAR, "Regular", xof(0)), new PublicOption(LARGE, "Large", xof(500))));
        return new PublicProduct(
            UUID.randomUUID(), "Burger", null, xof(2000), UUID.randomUUID(), "Fast food", List.of(), List.of(size));
    }

    @Test
    void theSpecCarriesTheBasePriceAndTheOptionGroups() {
        var product = burger();

        var spec = product.spec();

        assertThat(spec.productId()).isEqualTo(product.id());
        assertThat(spec.basePrice()).isEqualTo(xof(2000));
        assertThat(spec.optionGroups()).singleElement().satisfies(group -> {
            assertThat(group.required()).isTrue();
            assertThat(group.minSelections()).isEqualTo(1);
            assertThat(group.maxSelections()).isEqualTo(1);
            assertThat(group.options()).hasSize(2);
        });
    }

    @Test
    void theSpecPricesAChosenOptionOnTopOfTheBasePrice() {
        assertThat(burger().spec().unitPriceFor(Set.of(LARGE))).isEqualTo(xof(2500));
    }

    @Test
    void theSpecRefusesAMissingRequiredOption() {
        assertThatThrownBy(() -> burger().spec().unitPriceFor(Set.of())).isInstanceOf(IllegalArgumentException.class);
    }
}
