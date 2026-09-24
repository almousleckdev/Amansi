package com.amansi.platformadmin.application;

import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.DomainException;
import com.amansi.platformadmin.domain.CategoryKind;
import com.amansi.platformadmin.domain.CategorySuggestionStatus;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.platformadmin.domain.Permission;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class CategoryTaxonomyIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
    }

    @Autowired
    CategoryService categoryService;

    @Autowired
    CategorySuggestionService suggestionService;

    @AfterEach
    void cleanUp() {
        AdminActorContext.clear();
    }

    private void actAsReviewer() {
        AdminActorContext.set(new ResolvedAdminActor(
            UUID.randomUUID(), Set.of(Permission.CATEGORY_SUGGESTION_REVIEW, Permission.CATEGORY_READ)));
    }

    private Set<String> names(BusinessType type) {
        return categoryService.listActiveByKindRecommendedFor(CategoryKind.CUISINE, type).stream()
            .map(category -> category.name()).collect(Collectors.toSet());
    }

    @Test
    void theInitialGlobalCategoriesAreSeeded() {
        assertThat(names(BusinessType.OTHER)).contains(
            "Fast Food", "African Food", "Asian Food", "Middle Eastern Food", "European Food",
            "Breakfast & Bakery", "Desserts", "Drinks", "Coffee & Tea", "Healthy Food");
    }

    @Test
    void categoriesAreRecommendedPerBusinessType() {
        assertThat(names(BusinessType.COFFEE_SHOP))
            .containsExactlyInAnyOrder("Coffee & Tea", "Breakfast & Bakery", "Desserts", "Drinks");
        assertThat(names(BusinessType.FAST_FOOD)).containsExactlyInAnyOrder("Fast Food", "Drinks", "Desserts");
        assertThat(names(BusinessType.RESTAURANT)).contains(
            "African Food", "Asian Food", "Middle Eastern Food", "European Food", "Healthy Food", "Drinks", "Desserts",
            "Fast Food", "Breakfast & Bakery", "Coffee & Tea");
    }

    @Test
    void approvingASuggestionCreatesAGlobalCategory() {
        suggestionService.submit(CategoryKind.CUISINE, "Ethiopian", UUID.randomUUID());
        actAsReviewer();
        var suggestion = suggestionService.listPending().stream()
            .filter(candidate -> candidate.suggestedName().equals("Ethiopian")).findFirst().orElseThrow();

        var category = suggestionService.approve(suggestion.id(), 11);

        assertThat(category.name()).isEqualTo("Ethiopian");
        assertThat(suggestionService.listPending()).noneMatch(candidate -> candidate.id().equals(suggestion.id()));
    }

    @Test
    void mergingASuggestionDoesNotCreateANewCategory() {
        suggestionService.submit(CategoryKind.CUISINE, "Malian", UUID.randomUUID());
        actAsReviewer();
        var suggestion = suggestionService.listPending().stream()
            .filter(candidate -> candidate.suggestedName().equals("Malian")).findFirst().orElseThrow();
        var africanFood = categoryService.listByKind(CategoryKind.CUISINE).stream()
            .filter(category -> category.name().equals("African Food")).findFirst().orElseThrow();
        var before = categoryService.listByKind(CategoryKind.CUISINE).size();

        suggestionService.mergeInto(suggestion.id(), africanFood.id());

        assertThat(categoryService.listByKind(CategoryKind.CUISINE)).hasSize(before);
        assertThat(suggestionService.listPending()).noneMatch(candidate -> candidate.id().equals(suggestion.id()));
    }

    @Test
    void rejectingASuggestionLeavesTheTaxonomyUntouched() {
        suggestionService.submit(CategoryKind.CUISINE, "Pizza", UUID.randomUUID());
        actAsReviewer();
        var suggestion = suggestionService.listPending().stream()
            .filter(candidate -> candidate.suggestedName().equals("Pizza")).findFirst().orElseThrow();

        suggestionService.reject(suggestion.id(), "covered by Fast Food");

        assertThat(names(BusinessType.OTHER)).doesNotContain("Pizza");
        assertThat(suggestionService.listPending()).noneMatch(candidate -> candidate.id().equals(suggestion.id()));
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

        var request = suggestionService.requestCategory(CategoryKind.MENU, "  Wraps  ", businessId);
        suggestionService.requestCategory(CategoryKind.MENU, "Tacos", otherBusinessId);

        assertThat(request.name()).isEqualTo("Wraps");
        assertThat(suggestionService.listRequestsOf(businessId)).extracting(view -> view.name()).containsExactly("Wraps");

        actAsReviewer();
        suggestionService.reject(request.id(), "Too similar to Sandwiches & Burgers.");

        var reviewed = suggestionService.listRequestsOf(businessId).get(0);
        assertThat(reviewed.status()).isEqualTo("REJECTED");
        assertThat(reviewed.reviewNote()).isEqualTo("Too similar to Sandwiches & Burgers.");
    }

    @Test
    void aVendorCannotRequestAnExistingOrAlreadyRequestedCategory() {
        var businessId = UUID.randomUUID();

        assertThatThrownBy(() -> suggestionService.requestCategory(CategoryKind.MENU, "starters", businessId))
            .isInstanceOf(DomainException.class);

        suggestionService.requestCategory(CategoryKind.MENU, "Kebabs", businessId);
        assertThatThrownBy(() -> suggestionService.requestCategory(CategoryKind.MENU, "KEBABS", businessId))
            .isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> suggestionService.requestCategory(CategoryKind.MENU, "   ", businessId))
            .isInstanceOf(DomainException.class);
    }
}
