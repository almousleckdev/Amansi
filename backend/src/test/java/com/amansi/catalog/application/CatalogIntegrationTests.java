package com.amansi.catalog.application;

import com.amansi.catalog.domain.OptionGroup;
import com.amansi.catalog.domain.Option;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.CategoryService;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.CategoryKind;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.TenantId;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Clock;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class CatalogIntegrationTests {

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
    ProductService productService;

    @Autowired
    MenuGroupService menuGroupService;

    @Autowired
    CategoryService categoryService;

    @Autowired
    AdminUserRepository adminUserRepository;

    @Autowired
    PasswordEncoder passwordEncoder;

    @Autowired
    Clock clock;

    private static final Money BASE_PRICE = Money.of(2500, CurrencyCode.XOF);

    @AfterEach
    void cleanUp() {
        TenantContext.clear();
        AdminActorContext.clear();
    }

    private UUID createMenuCategory(String name) {
        var admin = AdminUser.create("catalog-test-admin-" + UUID.randomUUID(), passwordEncoder.encode("password"), clock.instant());
        adminUserRepository.save(admin);
        AdminActorContext.set(new ResolvedAdminActor(admin.id(), Set.of(Permission.CATEGORY_CREATE)));
        var category = categoryService.create(CategoryKind.MENU, name + "-" + UUID.randomUUID(), 1);
        AdminActorContext.clear();
        return category.id();
    }

    private UUID createCuisineCategory(String name) {
        var admin = AdminUser.create("catalog-test-admin-" + UUID.randomUUID(), passwordEncoder.encode("password"), clock.instant());
        adminUserRepository.save(admin);
        AdminActorContext.set(new ResolvedAdminActor(admin.id(), Set.of(Permission.CATEGORY_CREATE)));
        var category = categoryService.create(CategoryKind.CUISINE, name + "-" + UUID.randomUUID(), 1);
        AdminActorContext.clear();
        return category.id();
    }

    @Test
    void creatingAProductWithAnUnknownCategoryIdIsRejected() {
        var businessId = TenantId.generate();

        TenantContext.set(businessId);
        assertThatThrownBy(() -> productService.create(businessId, UUID.randomUUID(), "Jollof Rice", null, BASE_PRICE, null))
            .isInstanceOf(ResourceNotFoundException.class);
        TenantContext.clear();
    }

    @Test
    void creatingAProductWithANonMenuCategoryIsRejected() {
        var businessId = TenantId.generate();
        var cuisineCategoryId = createCuisineCategory("Malian");

        TenantContext.set(businessId);
        assertThatThrownBy(() -> productService.create(businessId, cuisineCategoryId, "Jollof Rice", null, BASE_PRICE, null))
            .isInstanceOf(ResourceNotFoundException.class);
        TenantContext.clear();
    }

    @Test
    void aProductCreatedUnderOneBusinessIsInvisibleToAnotherBusinessesContext() {
        var businessId = TenantId.generate();
        var otherBusinessId = TenantId.generate();
        var categoryId = createMenuCategory("Starters");

        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Jollof Rice", null, BASE_PRICE, null);
        TenantContext.clear();

        TenantContext.set(otherBusinessId);
        assertThatThrownBy(() -> productService.findById(product.id()))
            .isInstanceOf(ResourceNotFoundException.class);
        TenantContext.clear();
    }

    @Test
    void aProductWithOptionGroupsAndOptionsRoundTripsThroughThePersistenceLayer() {
        var businessId = TenantId.generate();
        var categoryId = createMenuCategory("Mains");

        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Jollof Rice", "Spicy rice dish", BASE_PRICE, null);

        var spiceLevel = OptionGroup.create("Spice Level", true, 1, 1, 0);
        spiceLevel.addOption(Option.create("Mild", Money.zero(CurrencyCode.XOF), 0));
        spiceLevel.addOption(Option.create("Hot", Money.of(0, CurrencyCode.XOF), 1));
        productService.addOptionGroup(product.id(), spiceLevel);

        var extras = OptionGroup.create("Extras", false, 0, 2, 1);
        extras.addOption(Option.create("Extra Cheese", Money.of(500, CurrencyCode.XOF), 0));
        productService.addOptionGroup(product.id(), extras);

        var reloaded = productService.findById(product.id());
        TenantContext.clear();

        assertThat(reloaded.optionGroups()).hasSize(2);
        var reloadedSpiceLevel = reloaded.optionGroups().stream()
            .filter(g -> g.name().equals("Spice Level")).findFirst().orElseThrow();
        assertThat(reloadedSpiceLevel.options()).extracting(Option::name).containsExactlyInAnyOrder("Mild", "Hot");
    }

    @Test
    void menuGroupAddProductRejectsAProductFromADifferentBusinessBecauseRowLevelSecurityHidesIt() {
        var businessId = TenantId.generate();
        var otherBusinessId = TenantId.generate();
        var categoryId = createMenuCategory("Beverages");

        TenantContext.set(otherBusinessId);
        var foreignProduct = productService.create(otherBusinessId, categoryId, "Bissap", null, Money.of(500, CurrencyCode.XOF), null);
        TenantContext.clear();

        TenantContext.set(businessId);
        var menuGroup = menuGroupService.create(businessId, "Drinks", 0);

        assertThatThrownBy(() -> menuGroupService.addProduct(menuGroup.id(), foreignProduct.id()))
            .isInstanceOf(ResourceNotFoundException.class);
        TenantContext.clear();
    }

    @Test
    void productsAddedToAMenuGroupAppearInItsProductIds() {
        var businessId = TenantId.generate();
        var categoryId = createMenuCategory("Beverages");

        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Bissap", null, Money.of(500, CurrencyCode.XOF), null);
        var menuGroup = menuGroupService.create(businessId, "Drinks", 0);

        menuGroupService.addProduct(menuGroup.id(), product.id());
        var reloaded = menuGroupService.findById(menuGroup.id());
        TenantContext.clear();

        assertThat(reloaded.productIds()).containsExactly(product.id());
    }

    @Test
    void uploadingAnImageStoresItsUrlOnTheProduct() {
        var businessId = TenantId.generate();
        var categoryId = createMenuCategory("Starters");
        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Jollof Rice", null, BASE_PRICE, null);

        var url = productService.uploadImage(product.id(), new MockMultipartFile("image", "rice.png", "image/png", new byte[] {1, 2, 3}));

        assertThat(url).isEqualTo("in-memory://PRODUCT_IMAGE/" + product.id());
        assertThat(productService.findById(product.id()).imageUrl()).isEqualTo(url);
    }

    @Test
    void uploadingANonImageIsRefused() {
        var businessId = TenantId.generate();
        var categoryId = createMenuCategory("Starters");
        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Jollof Rice", null, BASE_PRICE, null);

        assertThatThrownBy(() -> productService.uploadImage(
                product.id(), new MockMultipartFile("image", "menu.pdf", "application/pdf", new byte[] {1})))
            .isInstanceOf(DomainException.class);
    }

    @TestConfiguration
    static class FakeDocumentStorageConfig {
        @Bean
        @Primary
        DocumentStorageService documentStorageService() {
            return (ownerId, docType, file) -> "in-memory://%s/%s".formatted(docType, ownerId);
        }
    }
}
