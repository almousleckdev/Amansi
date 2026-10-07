package com.amansi.platformadmin.application;

import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.DomainException;
import com.amansi.platformadmin.domain.Category;
import com.amansi.platformadmin.domain.CategorySuggestionKind;
import com.amansi.platformadmin.domain.CategoryTreeNode;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.testsupport.InMemoryDocumentStorageConfiguration;
import com.amansi.testsupport.LogoFixture;
import com.amansi.testsupport.PostgresIntegrationTest;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;

import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
@Import(InMemoryDocumentStorageConfiguration.class)
class CategoryTaxonomyIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    CategoryService categoryService;

    @Autowired
    CategoryQueryService queryService;

    @Autowired
    CategorySuggestionService suggestionService;

    @Autowired
    ProductCategoryService productCategoryService;

    @Autowired
    @Qualifier("adminJdbcTemplate")
    JdbcTemplate adminJdbcTemplate;

    @AfterEach
    void cleanUp() {
        AdminActorContext.clear();
    }

    private void actAsAdmin() {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(
            Permission.CATEGORY_READ, Permission.CATEGORY_CREATE, Permission.CATEGORY_UPDATE,
            Permission.CATEGORY_DEPRECATE, Permission.CATEGORY_SUGGESTION_REVIEW)));
    }

    private Category topLevel(String name) {
        return categoryService.create(null, name + "-" + UUID.randomUUID(), null, null, null);
    }

    private Category child(Category parent, String name) {
        return categoryService.create(parent.id(), name + "-" + UUID.randomUUID(), null, null, null);
    }

    private Category seeded(String name) {
        return queryService.listManaged().stream()
            .map(ManagedCategoryView::category)
            .filter(category -> category.name().equals(name))
            .findFirst().orElseThrow();
    }

    private void linkBusiness(UUID businessId, Category category) {
        adminJdbcTemplate.update(
            "insert into vendormanagement.business_category (business_id, category_id, is_primary) values (?, ?, false)",
            businessId, category.id());
    }

    @Test
    void thePlatformStartsWithTheSeededVerticalsAndTheirSubcategories() {
        actAsAdmin();

        var tree = queryService.activeTree();

        assertThat(tree).extracting(node -> node.category().name()).contains(
            "Food & Dining", "Coffee & Tea", "Groceries", "Fresh Food", "Bakery & Pastries", "Flowers & Gifts");
        assertThat(tree).extracting(node -> node.category().name()).doesNotContain("Convenience", "Pharmacy & Health");
        var food = tree.stream().filter(node -> node.category().name().equals("Food & Dining")).findFirst().orElseThrow();
        assertThat(food.children()).extracting(node -> node.category().name())
            .contains("Restaurant", "Fast Food", "African Food", "Pizza", "Local Cuisine", "Burgers", "Seafood");
    }

    @Test
    void theExistingCuisineCategoriesWereKeptAndRegroupedUnderTheirVertical() {
        actAsAdmin();

        assertThat(seeded("Fast Food").parentId()).isEqualTo(seeded("Food & Dining").id());
        assertThat(seeded("Drinks").parentId()).isEqualTo(seeded("Coffee & Tea").id());
        assertThat(seeded("Breakfast & Bakery").parentId()).isEqualTo(seeded("Bakery & Pastries").id());
        assertThat(seeded("Coffee & Tea").parentId()).isNull();
    }

    @Test
    void customersSeeOnlyTheTopLevelCategoriesAndChildrenOnDemand() {
        var topLevel = queryService.activeTopLevel();

        assertThat(topLevel).allMatch(Category::isTopLevel);
        var food = topLevel.stream().filter(category -> category.name().equals("Food & Dining")).findFirst().orElseThrow();
        assertThat(queryService.activeChildrenOf(food.id())).extracting(Category::name).contains("Pizza");
    }

    @Test
    void theProductMenuCategoriesSurvivedAsASeparateList() {
        assertThat(productCategoryService.listActive()).extracting(category -> category.name())
            .contains("Starters", "Main Dishes", "Beverages");
    }

    @Test
    void aSubcategoryGetsASlugAndAnAppendedPosition() {
        actAsAdmin();
        var parent = topLevel("Parent");

        var first = categoryService.create(parent.id(), "Café Racine", "Bean based", null, null);
        var second = categoryService.create(parent.id(), "Café Racine", null, null, null);

        assertThat(first.slug().value()).isEqualTo("cafe-racine");
        assertThat(second.slug().value()).isEqualTo("cafe-racine-2");
        assertThat(first.displayOrder()).isEqualTo(1);
        assertThat(second.displayOrder()).isEqualTo(2);
        assertThat(first.description()).isEqualTo("Bean based");
    }

    @Test
    void aSubcategoryCannotBeCreatedUnderADeprecatedOrMissingParent() {
        actAsAdmin();
        var parent = topLevel("Retired");
        categoryService.deprecate(parent.id());

        assertThatThrownBy(() -> categoryService.create(parent.id(), "Under Retired", null, null, null))
            .isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> categoryService.create(UUID.randomUUID(), "Orphan", null, null, null))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void aCategoryCanBeMovedButNeverUnderItsOwnSubcategory() {
        actAsAdmin();
        var food = topLevel("Food");
        var pizza = child(food, "Pizza");
        var thin = child(pizza, "Thin");
        var coffee = topLevel("Coffee");

        var moved = categoryService.update(pizza.id(), pizza.name(), null, coffee.id());
        assertThat(moved.parentId()).isEqualTo(coffee.id());

        assertThatThrownBy(() -> categoryService.update(coffee.id(), coffee.name(), null, thin.id()))
            .isInstanceOf(DomainException.class);

        var promoted = categoryService.update(pizza.id(), pizza.name(), null, null);
        assertThat(promoted.isTopLevel()).isTrue();
    }

    @Test
    void deprecatingACategoryHidesItsWholeSubtreeFromThePublicTree() {
        actAsAdmin();
        var food = topLevel("Food");
        var pizza = child(food, "Pizza");

        categoryService.deprecate(food.id());

        assertThat(queryService.activeTree()).extracting(node -> node.category().id()).doesNotContain(food.id());
        assertThat(queryService.findActive(pizza.id())).isEmpty();
        assertThat(queryService.activeTopLevel()).extracting(Category::id).doesNotContain(food.id());
    }

    @Test
    void aSubcategoryStaysHiddenUntilItsParentIsReactivated() {
        actAsAdmin();
        var food = topLevel("Food");
        var pizza = child(food, "Pizza");
        categoryService.deprecate(food.id());

        assertThatThrownBy(() -> categoryService.reactivate(pizza.id())).isInstanceOf(DomainException.class);

        categoryService.reactivate(food.id());
        categoryService.reactivate(pizza.id());
        assertThat(queryService.findActive(pizza.id())).isPresent();
    }

    @Test
    void reorderingSiblingsPersistsThePositions() {
        actAsAdmin();
        var parent = topLevel("Parent");
        var a = child(parent, "A");
        var b = child(parent, "B");
        var c = child(parent, "C");

        categoryService.reorder(parent.id(), List.of(c.id(), a.id(), b.id()));

        assertThat(queryService.activeChildrenOf(parent.id())).extracting(Category::id)
            .containsExactly(c.id(), a.id(), b.id());
    }

    @Test
    void reorderingMustListEverySibling() {
        actAsAdmin();
        var parent = topLevel("Parent");
        var a = child(parent, "A");
        child(parent, "B");

        assertThatThrownBy(() -> categoryService.reorder(parent.id(), List.of(a.id()))).isInstanceOf(DomainException.class);
    }

    @Test
    void anUnusedLeafCategoryCanBeDeletedAndAuditedButNotOneWithSubcategories() {
        actAsAdmin();
        var parent = topLevel("Parent");
        var leaf = child(parent, "Leaf");

        assertThatThrownBy(() -> categoryService.delete(parent.id())).isInstanceOf(DomainException.class);

        categoryService.delete(leaf.id());

        assertThat(queryService.listManaged()).extracting(view -> view.category().id()).doesNotContain(leaf.id());
        var actions = adminJdbcTemplate.queryForList(
            "select action from platformadmin.audit_log where resource_id = ?", String.class, leaf.id().toString());
        assertThat(actions).contains("CATEGORY_DELETED");
    }

    @Test
    void aCategoryUsedByABusinessCannotBeDeletedOnlyDeprecated() {
        actAsAdmin();
        var category = topLevel("In use");
        linkBusiness(UUID.randomUUID(), category);

        assertThatThrownBy(() -> categoryService.delete(category.id())).isInstanceOf(DomainException.class);

        categoryService.deprecate(category.id());
        assertThat(seeded(category.name()).isActive()).isFalse();
    }

    @Test
    void businessCountsAreReportedDirectlyAndRolledUpToAncestors() {
        actAsAdmin();
        var food = topLevel("Food");
        var pizza = child(food, "Pizza");
        var sharedBusiness = UUID.randomUUID();
        linkBusiness(sharedBusiness, pizza);
        linkBusiness(sharedBusiness, food);
        linkBusiness(UUID.randomUUID(), pizza);

        var views = queryService.listManaged();

        var foodView = views.stream().filter(view -> view.category().id().equals(food.id())).findFirst().orElseThrow();
        var pizzaView = views.stream().filter(view -> view.category().id().equals(pizza.id())).findFirst().orElseThrow();
        assertThat(foodView.directBusinessCount()).isEqualTo(1);
        assertThat(foodView.totalBusinessCount()).isEqualTo(2);
        assertThat(foodView.childCount()).isEqualTo(1);
        assertThat(pizzaView.directBusinessCount()).isEqualTo(2);
        assertThat(pizzaView.depth()).isEqualTo(1);
    }

    @Test
    void theManagedListPlacesEachChildDirectlyUnderItsParent() {
        actAsAdmin();
        var parent = topLevel("Parent");
        var childOne = child(parent, "One");

        var ids = queryService.listManaged().stream().map(view -> view.category().id()).toList();

        assertThat(ids.indexOf(childOne.id())).isEqualTo(ids.indexOf(parent.id()) + 1);
    }

    @Test
    void managingCategoriesRequiresThePermissions() {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.CATEGORY_READ)));

        assertThatThrownBy(() -> categoryService.create(null, "Nope", null, null, null))
            .isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> categoryService.delete(UUID.randomUUID())).isInstanceOf(AuthorizationDeniedException.class);

        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of()));
        assertThatThrownBy(() -> queryService.listManaged()).isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void approvingABusinessSuggestionCreatesACategoryUnderTheChosenParent() {
        suggestionService.submit(CategorySuggestionKind.BUSINESS, "Ethiopian", UUID.randomUUID());
        actAsAdmin();
        var food = seeded("Food & Dining");
        var suggestion = suggestionService.listPending().stream()
            .filter(candidate -> candidate.suggestedName().equals("Ethiopian")).findFirst().orElseThrow();

        var created = suggestionService.approve(suggestion.id(), food.id(), 0, LogoFixture.png());

        assertThat(seeded("Ethiopian").parentId()).isEqualTo(food.id());
        assertThat(created.name()).isEqualTo("Ethiopian");
        assertThat(suggestionService.listPending()).noneMatch(candidate -> candidate.id().equals(suggestion.id()));
    }

    @Test
    void approvingAProductSuggestionCreatesAProductCategoryThatNeedsALogo() {
        suggestionService.submit(CategorySuggestionKind.PRODUCT, "Wraps", UUID.randomUUID());
        actAsAdmin();
        var suggestion = suggestionService.listPending().stream()
            .filter(candidate -> candidate.suggestedName().equals("Wraps")).findFirst().orElseThrow();

        assertThatThrownBy(() -> suggestionService.approve(suggestion.id(), null, 12, null))
            .isInstanceOf(DomainException.class);

        suggestionService.approve(suggestion.id(), null, 12, LogoFixture.png());
        assertThat(productCategoryService.listActive()).extracting(category -> category.name()).contains("Wraps");
    }

    @Test
    void mergingASuggestionDoesNotCreateANewCategory() {
        suggestionService.submit(CategorySuggestionKind.BUSINESS, "Malian", UUID.randomUUID());
        actAsAdmin();
        var suggestion = suggestionService.listPending().stream()
            .filter(candidate -> candidate.suggestedName().equals("Malian")).findFirst().orElseThrow();
        var africanFood = seeded("African Food");
        var before = queryService.listManaged().size();

        suggestionService.mergeInto(suggestion.id(), africanFood.id());

        assertThat(queryService.listManaged()).hasSize(before);
        assertThat(suggestionService.listPending()).noneMatch(candidate -> candidate.id().equals(suggestion.id()));
    }

    @Test
    void rejectingASuggestionLeavesTheTaxonomyUntouched() {
        suggestionService.submit(CategorySuggestionKind.BUSINESS, "Tacos", UUID.randomUUID());
        actAsAdmin();
        var suggestion = suggestionService.listPending().stream()
            .filter(candidate -> candidate.suggestedName().equals("Tacos")).findFirst().orElseThrow();

        suggestionService.reject(suggestion.id(), "covered by Fast Food");

        assertThat(queryService.listManaged()).extracting(view -> view.category().name()).doesNotContain("Tacos");
    }

    @Test
    void aCategoryBornFromASuggestionCannotBeDeleted() {
        suggestionService.submit(CategorySuggestionKind.BUSINESS, "Somali", UUID.randomUUID());
        actAsAdmin();
        var suggestion = suggestionService.listPending().stream()
            .filter(candidate -> candidate.suggestedName().equals("Somali")).findFirst().orElseThrow();
        var created = suggestionService.approve(suggestion.id(), null, 0, null);

        assertThatThrownBy(() -> categoryService.delete(created.id())).isInstanceOf(DomainException.class);
    }

    @Test
    void reviewingSuggestionsRequiresThePermission() {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.CATEGORY_READ)));

        assertThatThrownBy(() -> suggestionService.listPending()).isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void aVendorRequestIsListedForThatBusinessWithItsReviewOutcome() {
        var businessId = UUID.randomUUID();
        var otherBusinessId = UUID.randomUUID();

        var request = suggestionService.requestCategory(CategorySuggestionKind.PRODUCT, "  Wraps  ", businessId);
        suggestionService.requestCategory(CategorySuggestionKind.PRODUCT, "Tacos", otherBusinessId);

        assertThat(request.name()).isEqualTo("Wraps");
        assertThat(suggestionService.listRequestsOf(businessId)).extracting(view -> view.name()).containsExactly("Wraps");

        actAsAdmin();
        suggestionService.reject(request.id(), "Too similar to Sandwiches & Burgers.");

        var reviewed = suggestionService.listRequestsOf(businessId).get(0);
        assertThat(reviewed.status()).isEqualTo("REJECTED");
        assertThat(reviewed.reviewNote()).isEqualTo("Too similar to Sandwiches & Burgers.");
    }

    @Test
    void aVendorCannotRequestAnExistingOrAlreadyRequestedCategory() {
        var businessId = UUID.randomUUID();

        assertThatThrownBy(() -> suggestionService.requestCategory(CategorySuggestionKind.PRODUCT, "starters", businessId))
            .isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> suggestionService.requestCategory(CategorySuggestionKind.BUSINESS, "pizza", businessId))
            .isInstanceOf(DomainException.class);

        suggestionService.requestCategory(CategorySuggestionKind.BUSINESS, "Kebabs", businessId);
        assertThatThrownBy(() -> suggestionService.requestCategory(CategorySuggestionKind.BUSINESS, "KEBABS", businessId))
            .isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> suggestionService.requestCategory(CategorySuggestionKind.BUSINESS, "   ", businessId))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void theSeededVerticalsAreRecommendedForTheirBusinessTypes() {
        var coffee = queryService.activeTree().stream()
            .filter(node -> node.category().name().equals("Coffee & Tea")).findFirst().orElseThrow().category();
        var food = queryService.activeTree().stream()
            .filter(node -> node.category().name().equals("Food & Dining")).findFirst().orElseThrow().category();

        assertThat(coffee.businessTypes()).contains(BusinessType.COFFEE_SHOP);
        assertThat(food.businessTypes()).contains(BusinessType.RESTAURANT, BusinessType.FAST_FOOD);
        assertThat(food.businessTypes()).doesNotContain(BusinessType.COFFEE_SHOP);
    }

    @Test
    void anAdminCanChangeWhichBusinessTypesACategoryIsRecommendedFor() {
        actAsAdmin();
        var category = topLevel("Custom");

        categoryService.replaceBusinessTypes(category.id(), Set.of(BusinessType.FOOD_TRUCK));

        assertThat(seeded(category.name()).businessTypes()).containsExactly(BusinessType.FOOD_TRUCK);
        categoryService.replaceBusinessTypes(category.id(), Set.of());
        assertThat(seeded(category.name()).businessTypes()).isEmpty();
    }

    @Test
    void groceriesFreshFoodAndGiftsHaveTheirOwnBusinessTypes() {
        var recommended = new java.util.HashMap<String, Set<BusinessType>>();
        queryService.activeTree().forEach(node -> recommended.put(node.category().name(), node.category().businessTypes()));

        assertThat(recommended.get("Groceries")).contains(BusinessType.GROCERY_STORE);
        assertThat(recommended.get("Fresh Food")).contains(BusinessType.FRESH_MARKET);
        assertThat(recommended.get("Flowers & Gifts")).contains(BusinessType.FLORIST_GIFT_SHOP);
    }
}
