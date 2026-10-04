package com.amansi.catalog.application;

import com.amansi.catalog.application.StorefrontMenuQueryService.PublicMenu;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicMenuGroup;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicProduct;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class PublicMenuTests {

    private static PublicProduct product(String name) {
        return new PublicProduct(
            UUID.randomUUID(), name, null, Money.of(1000, CurrencyCode.XOF), UUID.randomUUID(), "Mains", List.of(),
            List.of());
    }

    @Test
    void findsProductsInGroupsAndOutsideThem() {
        var grouped = product("Riz gras");
        var loose = product("Eau");
        var menu = new PublicMenu(List.of(new PublicMenuGroup(UUID.randomUUID(), "Mains", List.of(grouped))), List.of(loose));

        var products = menu.productsById();

        assertThat(products).containsOnlyKeys(grouped.id(), loose.id());
        assertThat(products.get(grouped.id()).name()).isEqualTo("Riz gras");
        assertThat(products.get(loose.id()).name()).isEqualTo("Eau");
    }

    @Test
    void anEmptyMenuHasNoProducts() {
        assertThat(new PublicMenu(List.of(), List.of()).productsById()).isEmpty();
    }
}
