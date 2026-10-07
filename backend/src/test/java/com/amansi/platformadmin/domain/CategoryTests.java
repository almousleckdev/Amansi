package com.amansi.platformadmin.domain;

import com.amansi.platform.api.DomainException;
import org.junit.jupiter.api.Test;

import com.amansi.sharedkernel.BusinessType;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class CategoryTests {

    private static final Instant CREATED = Instant.parse("2024-01-01T00:00:00Z");
    private static final Instant LATER = Instant.parse("2024-02-01T00:00:00Z");

    private static Category topLevel(String name) {
        return Category.create(null, name, CategorySlug.fromName(name), null, 1, null, null, CREATED);
    }

    @Test
    void aNewCategoryIsActiveAndTopLevelWithoutAParent() {
        var category = topLevel("Groceries");

        assertThat(category.status()).isEqualTo(CategoryStatus.ACTIVE);
        assertThat(category.parentId()).isNull();
        assertThat(category.isTopLevel()).isTrue();
        assertThat(category.slug().value()).isEqualTo("groceries");
        assertThat(category.updatedAt()).isEqualTo(CREATED);
    }

    @Test
    void aNewCategoryKeepsItsParent() {
        var parentId = UUID.randomUUID();

        var category = Category.create(
            parentId, "Meat", CategorySlug.fromName("Meat"), "Fresh cuts", 2, "icon.png", "image.png", CREATED);

        assertThat(category.parentId()).isEqualTo(parentId);
        assertThat(category.isTopLevel()).isFalse();
        assertThat(category.description()).isEqualTo("Fresh cuts");
        assertThat(category.iconUrl()).isEqualTo("icon.png");
        assertThat(category.imageUrl()).isEqualTo("image.png");
    }

    @Test
    void aBlankNameIsRejected() {
        assertThatThrownBy(() -> Category.create(null, " ", CategorySlug.fromName("x"), null, 1, null, null, CREATED))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void aNameLongerThanTheLimitIsRejected() {
        var tooLong = "a".repeat(Category.MAX_NAME_LENGTH + 1);

        assertThatThrownBy(() -> Category.create(null, tooLong, CategorySlug.fromName("x"), null, 1, null, null, CREATED))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void aDescriptionLongerThanTheLimitIsRejected() {
        var category = topLevel("Groceries");

        assertThatThrownBy(() -> category.describe("a".repeat(Category.MAX_DESCRIPTION_LENGTH + 1), LATER))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void aBlankDescriptionClearsIt() {
        var category = Category.create(null, "Groceries", CategorySlug.fromName("Groceries"), "text", 1, null, null, CREATED);

        category.describe("  ", LATER);

        assertThat(category.description()).isNull();
    }

    @Test
    void renamingKeepsTheSlugStable() {
        var category = topLevel("Groceries");

        category.rename("Grocery Stores", LATER);

        assertThat(category.name()).isEqualTo("Grocery Stores");
        assertThat(category.slug().value()).isEqualTo("groceries");
        assertThat(category.updatedAt()).isEqualTo(LATER);
    }

    @Test
    void movingUnderAParentChangesTheParent() {
        var category = topLevel("Pizza");
        var parentId = UUID.randomUUID();

        category.moveUnder(parentId, LATER);

        assertThat(category.parentId()).isEqualTo(parentId);
    }

    @Test
    void aCategoryCannotBeItsOwnParent() {
        var category = topLevel("Pizza");

        assertThatThrownBy(() -> category.moveUnder(category.id(), LATER)).isInstanceOf(DomainException.class);
    }

    @Test
    void movingToTheTopLevelClearsTheParent() {
        var category = Category.create(UUID.randomUUID(), "Pizza", CategorySlug.fromName("Pizza"), null, 1, null, null, CREATED);

        category.moveToTopLevel(LATER);

        assertThat(category.isTopLevel()).isTrue();
    }

    @Test
    void deprecatingThenReactivatingTogglesTheStatus() {
        var category = topLevel("Groceries");

        category.deprecate(LATER);
        assertThat(category.status()).isEqualTo(CategoryStatus.DEPRECATED);

        category.reactivate(LATER);
        assertThat(category.status()).isEqualTo(CategoryStatus.ACTIVE);
    }

    @Test
    void deprecatingADeprecatedCategoryIsAConflict() {
        var category = topLevel("Groceries");
        category.deprecate(LATER);

        assertThatThrownBy(() -> category.deprecate(LATER)).isInstanceOf(com.amansi.platform.api.ConflictException.class);
    }

    @Test
    void reactivatingAnActiveCategoryIsAConflict() {
        var category = topLevel("Groceries");

        assertThatThrownBy(() -> category.reactivate(LATER)).isInstanceOf(com.amansi.platform.api.ConflictException.class);
    }

    @Test
    void theIconAndImageCanBeReplacedAndRemoved() {
        var category = topLevel("Groceries");

        category.replaceIcon("icon.png", LATER);
        category.replaceImage("image.png", LATER);
        assertThat(category.iconUrl()).isEqualTo("icon.png");
        assertThat(category.imageUrl()).isEqualTo("image.png");

        category.removeImage(LATER);
        assertThat(category.imageUrl()).isNull();
    }

    @Test
    void aCategoryCanBeRecommendedForBusinessTypesAndReplacedWholesale() {
        var category = topLevel("Coffee & Tea");
        assertThat(category.businessTypes()).isEmpty();

        category.replaceBusinessTypes(Set.of(BusinessType.COFFEE_SHOP, BusinessType.DESSERT_SHOP), LATER);
        assertThat(category.businessTypes()).containsExactlyInAnyOrder(BusinessType.COFFEE_SHOP, BusinessType.DESSERT_SHOP);

        category.replaceBusinessTypes(Set.of(BusinessType.COFFEE_SHOP), LATER);
        assertThat(category.businessTypes()).containsExactly(BusinessType.COFFEE_SHOP);
        assertThat(category.updatedAt()).isEqualTo(LATER);
    }
}
