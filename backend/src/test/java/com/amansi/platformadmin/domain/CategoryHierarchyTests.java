package com.amansi.platformadmin.domain;

import com.amansi.platform.api.DomainException;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class CategoryHierarchyTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");

    private final Category food = category(null, "Food", 1);
    private final Category pizza = category(food.id(), "Pizza", 2);
    private final Category fastFood = category(food.id(), "Fast Food", 1);
    private final Category thinCrust = category(pizza.id(), "Thin Crust", 1);
    private final Category coffee = category(null, "Coffee", 2);

    private final CategoryHierarchy hierarchy = new CategoryHierarchy(List.of(coffee, thinCrust, pizza, fastFood, food));

    private static Category category(UUID parentId, String name, int order) {
        return Category.create(parentId, name, CategorySlug.fromName(name), null, order, null, null, NOW);
    }

    @Test
    void rootsAreTheTopLevelCategoriesInDisplayOrder() {
        assertThat(hierarchy.roots()).containsExactly(food, coffee);
    }

    @Test
    void childrenAreOrderedByDisplayOrderThenName() {
        assertThat(hierarchy.childrenOf(food.id())).containsExactly(fastFood, pizza);
    }

    @Test
    void descendantsIncludeEveryLevelBelow() {
        assertThat(hierarchy.descendantIdsOf(food.id()))
            .containsExactlyInAnyOrder(pizza.id(), fastFood.id(), thinCrust.id());
    }

    @Test
    void theSubtreeIncludesTheCategoryItself() {
        assertThat(hierarchy.subtreeIdsOf(pizza.id())).containsExactlyInAnyOrder(pizza.id(), thinCrust.id());
    }

    @Test
    void depthCountsLevelsFromTheTop() {
        assertThat(hierarchy.depthOf(food.id())).isZero();
        assertThat(hierarchy.depthOf(thinCrust.id())).isEqualTo(2);
    }

    @Test
    void aCategoryCanMoveUnderAnUnrelatedActiveParent() {
        hierarchy.requireCanMove(thinCrust.id(), coffee.id());
    }

    @Test
    void aCategoryCannotMoveUnderItself() {
        assertThatThrownBy(() -> hierarchy.requireCanMove(pizza.id(), pizza.id())).isInstanceOf(DomainException.class);
    }

    @Test
    void aCategoryCannotMoveUnderItsOwnDescendant() {
        assertThatThrownBy(() -> hierarchy.requireCanMove(food.id(), thinCrust.id())).isInstanceOf(DomainException.class);
    }

    @Test
    void aCategoryCannotMoveUnderADeprecatedParent() {
        coffee.deprecate(NOW);

        assertThatThrownBy(() -> hierarchy.requireCanMove(pizza.id(), coffee.id())).isInstanceOf(DomainException.class);
    }

    @Test
    void aNewChildNeedsAnActiveParent() {
        coffee.deprecate(NOW);

        assertThatThrownBy(() -> hierarchy.requireCanHaveChild(coffee.id())).isInstanceOf(DomainException.class);
        hierarchy.requireCanHaveChild(food.id());
    }

    @Test
    void anUnknownParentIsRejected() {
        assertThatThrownBy(() -> hierarchy.requireCanHaveChild(UUID.randomUUID())).isInstanceOf(DomainException.class);
    }

    @Test
    void deprecatingACategoryDeprecatesItsWholeSubtree() {
        var changed = hierarchy.deprecateSubtree(food.id(), NOW);

        assertThat(changed).containsExactlyInAnyOrder(food, pizza, fastFood, thinCrust);
        assertThat(coffee.status()).isEqualTo(CategoryStatus.ACTIVE);
        assertThat(thinCrust.status()).isEqualTo(CategoryStatus.DEPRECATED);
    }

    @Test
    void deprecatingASubtreeSkipsAlreadyDeprecatedMembers() {
        fastFood.deprecate(NOW);

        var changed = hierarchy.deprecateSubtree(food.id(), NOW);

        assertThat(changed).doesNotContain(fastFood);
    }

    @Test
    void aChildCannotBeReactivatedWhileItsParentIsDeprecated() {
        hierarchy.deprecateSubtree(food.id(), NOW);

        assertThatThrownBy(() -> hierarchy.requireCanReactivate(pizza.id())).isInstanceOf(DomainException.class);
        hierarchy.requireCanReactivate(food.id());
    }

    @Test
    void theActiveTreeHidesDeprecatedCategoriesAndEverythingUnderThem() {
        pizza.deprecate(NOW);

        var tree = hierarchy.activeTree();

        assertThat(tree).extracting(node -> node.category().name()).containsExactly("Food", "Coffee");
        var foodNode = tree.get(0);
        assertThat(foodNode.children()).extracting(node -> node.category().name()).containsExactly("Fast Food");
    }

    @Test
    void aCategoryIsPubliclyVisibleOnlyWhenItAndAllAncestorsAreActive() {
        pizza.deprecate(NOW);

        assertThat(hierarchy.isPubliclyVisible(food.id())).isTrue();
        assertThat(hierarchy.isPubliclyVisible(pizza.id())).isFalse();
        assertThat(hierarchy.isPubliclyVisible(thinCrust.id())).isFalse();
    }

    @Test
    void reorderingSiblingsAssignsConsecutivePositions() {
        var changed = hierarchy.reorderChildren(food.id(), List.of(pizza.id(), fastFood.id()), NOW);

        assertThat(pizza.displayOrder()).isEqualTo(1);
        assertThat(fastFood.displayOrder()).isEqualTo(2);
        assertThat(changed).containsExactlyInAnyOrder(pizza, fastFood);
    }

    @Test
    void reorderingMustListEverySiblingExactlyOnce() {
        assertThatThrownBy(() -> hierarchy.reorderChildren(food.id(), List.of(pizza.id()), NOW))
            .isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> hierarchy.reorderChildren(food.id(), List.of(pizza.id(), pizza.id()), NOW))
            .isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> hierarchy.reorderChildren(food.id(), List.of(pizza.id(), coffee.id()), NOW))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void topLevelCategoriesCanBeReordered() {
        hierarchy.reorderChildren(null, List.of(coffee.id(), food.id()), NOW);

        assertThat(coffee.displayOrder()).isEqualTo(1);
        assertThat(food.displayOrder()).isEqualTo(2);
    }
}
