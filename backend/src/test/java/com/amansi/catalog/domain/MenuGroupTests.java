package com.amansi.catalog.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.TenantId;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class MenuGroupTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");

    @Test
    void creatingAMenuGroupWithABlankNameThrows() {
        assertThatThrownBy(() -> MenuGroup.create(TenantId.generate(), " ", 0, NOW))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void renamingUpdatesTheName() {
        var menuGroup = MenuGroup.create(TenantId.generate(), "Starters", 0, NOW);

        menuGroup.rename("Appetizers");

        assertThat(menuGroup.name()).isEqualTo("Appetizers");
    }

    @Test
    void reorderingUpdatesTheDisplayOrder() {
        var menuGroup = MenuGroup.create(TenantId.generate(), "Starters", 0, NOW);

        menuGroup.reorder(3);

        assertThat(menuGroup.displayOrder()).isEqualTo(3);
    }

    @Test
    void addingAProductMakesItVisible() {
        var menuGroup = MenuGroup.create(TenantId.generate(), "Starters", 0, NOW);
        var productId = UUID.randomUUID();

        menuGroup.addProduct(productId);

        assertThat(menuGroup.productIds()).containsExactly(productId);
    }

    @Test
    void removingAnUnknownProductThrows() {
        var menuGroup = MenuGroup.create(TenantId.generate(), "Starters", 0, NOW);

        assertThatThrownBy(() -> menuGroup.removeProduct(UUID.randomUUID()))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void removingAKnownProductRemovesIt() {
        var menuGroup = MenuGroup.create(TenantId.generate(), "Starters", 0, NOW);
        var productId = UUID.randomUUID();
        menuGroup.addProduct(productId);

        menuGroup.removeProduct(productId);

        assertThat(menuGroup.productIds()).isEmpty();
    }
}
