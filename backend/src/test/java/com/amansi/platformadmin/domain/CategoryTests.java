package com.amansi.platformadmin.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class CategoryTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");

    @Test
    void creatingACategoryStartsActive() {
        var category = Category.create(CategoryKind.CUISINE, "Malian", 1, NOW);

        assertThat(category.status()).isEqualTo(CategoryStatus.ACTIVE);
        assertThat(category.kind()).isEqualTo(CategoryKind.CUISINE);
    }

    @Test
    void creatingAMenuCategorySucceeds() {
        var category = Category.create(CategoryKind.MENU, "Starters", 1, NOW);

        assertThat(category.status()).isEqualTo(CategoryStatus.ACTIVE);
        assertThat(category.kind()).isEqualTo(CategoryKind.MENU);
    }

    @Test
    void creatingACategoryWithABlankNameThrows() {
        assertThatThrownBy(() -> Category.create(CategoryKind.CUISINE, " ", 1, NOW))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void renamingUpdatesTheName() {
        var category = Category.create(CategoryKind.CUISINE, "Malian", 1, NOW);

        category.rename("Malian Cuisine");

        assertThat(category.name()).isEqualTo("Malian Cuisine");
    }

    @Test
    void deprecatingAnActiveCategorySucceeds() {
        var category = Category.create(CategoryKind.CUISINE, "Malian", 1, NOW);

        category.deprecate();

        assertThat(category.status()).isEqualTo(CategoryStatus.DEPRECATED);
    }

    @Test
    void deprecatingAnAlreadyDeprecatedCategoryThrows() {
        var category = Category.create(CategoryKind.CUISINE, "Malian", 1, NOW);
        category.deprecate();

        assertThatThrownBy(category::deprecate).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void reactivatingADeprecatedCategorySucceeds() {
        var category = Category.create(CategoryKind.CUISINE, "Malian", 1, NOW);
        category.deprecate();

        category.reactivate();

        assertThat(category.status()).isEqualTo(CategoryStatus.ACTIVE);
    }

    @Test
    void reactivatingAnActiveCategoryThrows() {
        var category = Category.create(CategoryKind.CUISINE, "Malian", 1, NOW);

        assertThatThrownBy(category::reactivate).isInstanceOf(IllegalStateException.class);
    }
}
