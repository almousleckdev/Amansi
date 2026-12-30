package com.amansi.catalog.application;

import com.amansi.catalog.domain.Option;
import com.amansi.catalog.domain.OptionGroup;
import com.amansi.catalog.domain.Product;
import com.amansi.catalog.domain.ProductStatus;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.CategoryService;
import com.amansi.platformadmin.application.ProductCategoryService;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.LogoFixture;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.vendormanagement.application.ResolvedVendorStaffActor;
import com.amansi.vendormanagement.application.VendorStaffActorContext;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.time.Duration;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class CatalogIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    ProductService productService;

    @Autowired
    MenuGroupService menuGroupService;

    @Autowired
    CategoryService categoryService;

    @Autowired
    ProductCategoryService productCategoryService;

    @Autowired
    AdminUserRepository adminUserRepository;

    @Autowired
    PasswordEncoder passwordEncoder;

    @Autowired
    Clock clock;

    @Autowired
    PlatformTransactionManager transactionManager;

    private static final Money BASE_PRICE = Money.of(2500, CurrencyCode.XOF);

    @BeforeEach
    void actAsOwner() {
        VendorStaffActorContext.set(new ResolvedVendorStaffActor(UUID.randomUUID(), VendorStaffRole.OWNER));
    }

    @AfterEach
    void cleanUp() {
        TenantContext.clear();
        AdminActorContext.clear();
        VendorStaffActorContext.clear();
    }

    private UUID createMenuCategory(String name) {
        var admin = AdminUser.create("catalog-test-admin-" + UUID.randomUUID(), passwordEncoder.encode("password"), clock.instant());
        adminUserRepository.save(admin);
        AdminActorContext.set(new ResolvedAdminActor(admin.id(), Set.of(Permission.CATEGORY_CREATE)));
        var category = productCategoryService.create(name + "-" + UUID.randomUUID(), 1, LogoFixture.png());
        AdminActorContext.clear();
        return category.id();
    }

    private UUID createCuisineCategory(String name) {
        var admin = AdminUser.create("catalog-test-admin-" + UUID.randomUUID(), passwordEncoder.encode("password"), clock.instant());
        adminUserRepository.save(admin);
        AdminActorContext.set(new ResolvedAdminActor(admin.id(), Set.of(Permission.CATEGORY_CREATE)));
        var category = categoryService.create(null, name + "-" + UUID.randomUUID(), null, null, null);
        AdminActorContext.clear();
        return category.id();
    }

    @Test
    void creatingAProductWithAnUnknownCategoryIdIsRejected() {
        var businessId = TenantId.generate();

        TenantContext.set(businessId);
        assertThatThrownBy(() -> productService.create(businessId, UUID.randomUUID(), "Jollof Rice", null, BASE_PRICE))
            .isInstanceOf(ResourceNotFoundException.class);
        TenantContext.clear();
    }

    @Test
    void creatingAProductWithABusinessCategoryIsRejected() {
        var businessId = TenantId.generate();
        var cuisineCategoryId = createCuisineCategory("Malian");

        TenantContext.set(businessId);
        assertThatThrownBy(() -> productService.create(businessId, cuisineCategoryId, "Jollof Rice", null, BASE_PRICE))
            .isInstanceOf(ResourceNotFoundException.class);
        TenantContext.clear();
    }

    @Test
    void aProductCreatedUnderOneBusinessIsInvisibleToAnotherBusinessesContext() {
        var businessId = TenantId.generate();
        var otherBusinessId = TenantId.generate();
        var categoryId = createMenuCategory("Starters");

        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Jollof Rice", null, BASE_PRICE);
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
        var product = productService.create(businessId, categoryId, "Jollof Rice", "Spicy rice dish", BASE_PRICE);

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
        var foreignProduct = productService.create(otherBusinessId, categoryId, "Bissap", null, Money.of(500, CurrencyCode.XOF));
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
        var product = productService.create(businessId, categoryId, "Bissap", null, Money.of(500, CurrencyCode.XOF));
        var menuGroup = menuGroupService.create(businessId, "Drinks", 0);

        menuGroupService.addProduct(menuGroup.id(), product.id());
        var reloaded = menuGroupService.findById(menuGroup.id());
        TenantContext.clear();

        assertThat(reloaded.productIds()).containsExactly(product.id());
    }

    @Test
    void addingASecondProductToAMenuGroupThatAlreadyHasOneDoesNotConflict() {
        var businessId = TenantId.generate();
        var categoryId = createMenuCategory("Beverages");

        TenantContext.set(businessId);
        var first = productService.create(businessId, categoryId, "Bissap", null, Money.of(500, CurrencyCode.XOF));
        var second = productService.create(businessId, categoryId, "Ginger Juice", null, Money.of(600, CurrencyCode.XOF));
        var menuGroup = menuGroupService.create(businessId, "Drinks", 0);

        menuGroupService.addProduct(menuGroup.id(), first.id());
        menuGroupService.addProduct(menuGroup.id(), second.id());
        var reloaded = menuGroupService.findById(menuGroup.id());
        TenantContext.clear();

        assertThat(reloaded.productIds()).containsExactlyInAnyOrder(first.id(), second.id());
    }

    @Test
    void uploadedImagesAreStoredInOrderAndCanBeRemoved() {
        var businessId = TenantId.generate();
        var categoryId = createMenuCategory("Starters");
        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Jollof Rice", null, BASE_PRICE);

        var first = productService.addImage(product.id(), pngImage());
        var second = productService.addImage(product.id(), pngImage());

        assertThat(productService.findById(product.id()).images()).containsExactly(first, second);

        productService.removeImage(product.id(), first.id());

        assertThat(productService.findById(product.id()).images()).containsExactly(second);
    }

    @Test
    void aProductCannotHoldMoreThanSixImages() {
        var businessId = TenantId.generate();
        var categoryId = createMenuCategory("Starters");
        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Jollof Rice", null, BASE_PRICE);
        for (int count = 0; count < Product.MAX_IMAGES; count++) {
            productService.addImage(product.id(), pngImage());
        }

        assertThatThrownBy(() -> productService.addImage(product.id(), pngImage())).isInstanceOf(DomainException.class);
        assertThat(productService.findById(product.id()).images()).hasSize(Product.MAX_IMAGES);
    }

    @Test
    void uploadingANonImageIsRefused() {
        var businessId = TenantId.generate();
        var categoryId = createMenuCategory("Starters");
        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Jollof Rice", null, BASE_PRICE);

        assertThatThrownBy(() -> productService.addImage(
                product.id(), new MockMultipartFile("image", "menu.pdf", "application/pdf", new byte[] {1})))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void replacingAnOptionGroupKeepsItsPositionAndSwapsItsContent() {
        var businessId = TenantId.generate();
        var categoryId = createMenuCategory("Starters");
        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Jollof Rice", null, BASE_PRICE);
        var size = OptionGroup.create("Size", true, 1, 1, 0);
        size.addOption(Option.create("Small", Money.of(0, CurrencyCode.XOF), 0));
        var extras = OptionGroup.create("Extras", false, 0, 2, 1);
        extras.addOption(Option.create("Egg", Money.of(300, CurrencyCode.XOF), 0));
        productService.addOptionGroup(product.id(), size);
        productService.addOptionGroup(product.id(), extras);

        var replacement = OptionGroup.create("Portion", true, 1, 1, 0);
        replacement.addOption(Option.create("Large", Money.of(500, CurrencyCode.XOF), 0));
        productService.replaceOptionGroup(product.id(), size.id(), replacement);

        var groups = productService.findById(product.id()).optionGroups();
        assertThat(groups).extracting(OptionGroup::name).containsExactly("Portion", "Extras");
        assertThat(groups.get(0).options()).extracting(Option::name).containsExactly("Large");
    }

    private static MockMultipartFile pngImage() {
        return new MockMultipartFile("image", "photo.png", "image/png", new byte[] {1, 2, 3});
    }

    @TestConfiguration
    static class FakeDocumentStorageConfig {
        @Bean
        @Primary
        DocumentStorageService documentStorageService() {
            return new DocumentStorageService() {
                @Override
                public String upload(UUID ownerId, String docType, MultipartFile file) {
                    return "in-memory://%s/%s".formatted(docType, ownerId);
                }

                @Override
                public String uploadSensitive(UUID ownerId, String docType, MultipartFile file) {
                    return "in-memory://%s/%s".formatted(docType, ownerId);
                }

                @Override
                public String signedUrlFor(String storedReference, Duration ttl) {
                    return storedReference;
                }
            };
        }
    }

    @Test
    void aStaffMemberCanReadTheMenuButNotChangeIt() {
        var businessId = TenantId.generate();
        var categoryId = createMenuCategory("Starters");
        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Jollof Rice", null, BASE_PRICE);

        VendorStaffActorContext.set(new ResolvedVendorStaffActor(UUID.randomUUID(), VendorStaffRole.STAFF));

        assertThat(productService.findById(product.id()).name()).isEqualTo("Jollof Rice");
        assertThatThrownBy(() -> productService.rename(product.id(), "Renamed"))
            .isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> menuGroupService.create(businessId, "Lunch", 0))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void aStaffMemberCanMarkADishSoldOutAndAvailableAgain() {
        var businessId = TenantId.generate();
        var categoryId = createMenuCategory("Starters");
        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Jollof Rice", null, BASE_PRICE);

        VendorStaffActorContext.set(new ResolvedVendorStaffActor(UUID.randomUUID(), VendorStaffRole.STAFF));

        productService.deactivate(product.id());
        assertThat(productService.findById(product.id()).status()).isEqualTo(ProductStatus.INACTIVE);
        productService.activate(product.id());
        assertThat(productService.findById(product.id()).status()).isEqualTo(ProductStatus.ACTIVE);
    }

    @Test
    void aStaffMemberCannotChangeThePriceOrTheOptions() {
        var businessId = TenantId.generate();
        var categoryId = createMenuCategory("Starters");
        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Jollof Rice", null, BASE_PRICE);

        VendorStaffActorContext.set(new ResolvedVendorStaffActor(UUID.randomUUID(), VendorStaffRole.STAFF));

        assertThatThrownBy(() -> productService.updatePrice(product.id(), Money.of(1, CurrencyCode.XOF)))
            .isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> productService.addOptionGroup(product.id(), OptionGroup.create("Size", true, 1, 1, 0)))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void markingADishSoldOutInAnotherBusinessIsRefused() {
        var businessId = TenantId.generate();
        var categoryId = createMenuCategory("Starters");
        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Jollof Rice", null, BASE_PRICE);

        TenantContext.set(TenantId.generate());
        assertThatThrownBy(() -> productService.deactivate(product.id())).isInstanceOf(ResourceNotFoundException.class);

        TenantContext.set(businessId);
        assertThat(productService.findById(product.id()).status()).isEqualTo(ProductStatus.ACTIVE);
    }

    @Test
    void markingADishSoldOutWaitsForAPriceChangeInProgressAndKeepsTheNewPrice() throws Exception {
        var businessId = TenantId.generate();
        var categoryId = createMenuCategory("Starters");
        TenantContext.set(businessId);
        var product = productService.create(businessId, categoryId, "Jollof Rice", null, BASE_PRICE);
        var newPrice = Money.of(3000, CurrencyCode.XOF);
        var actor = new ResolvedVendorStaffActor(UUID.randomUUID(), VendorStaffRole.OWNER);
        var priceWritten = new CountDownLatch(1);
        var priceMayCommit = new CountDownLatch(1);

        try (var executor = Executors.newFixedThreadPool(2)) {
            var price = executor.submit(() -> asVendor(businessId, actor, () ->
                new TransactionTemplate(transactionManager).executeWithoutResult(status -> {
                    productService.updatePrice(product.id(), newPrice);
                    priceWritten.countDown();
                    awaitLatch(priceMayCommit);
                })));
            assertThat(priceWritten.await(10, TimeUnit.SECONDS)).isTrue();
            var soldOut = executor.submit(() -> asVendor(businessId, actor, () -> productService.deactivate(product.id())));
            assertThatThrownBy(() -> soldOut.get(500, TimeUnit.MILLISECONDS)).isInstanceOf(TimeoutException.class);
            priceMayCommit.countDown();
            price.get(10, TimeUnit.SECONDS);
            soldOut.get(10, TimeUnit.SECONDS);
        }

        var saved = productService.findById(product.id());
        assertThat(saved.status()).isEqualTo(ProductStatus.INACTIVE);
        assertThat(saved.basePrice()).isEqualTo(newPrice);
    }

    private static void asVendor(TenantId businessId, ResolvedVendorStaffActor actor, Runnable action) {
        TenantContext.set(businessId);
        VendorStaffActorContext.set(actor);
        try {
            action.run();
        } finally {
            TenantContext.clear();
            VendorStaffActorContext.clear();
        }
    }

    private static void awaitLatch(CountDownLatch latch) {
        try {
            assertThat(latch.await(10, TimeUnit.SECONDS)).isTrue();
        } catch (InterruptedException exception) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException(exception);
        }
    }
}
