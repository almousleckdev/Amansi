package com.amansi.catalog.application;

import com.amansi.catalog.application.PublicProduct;
import com.amansi.platformadmin.application.CategoryRef;
import com.amansi.platformadmin.application.ProductCategoryService;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class StorefrontMenuQueryIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    StorefrontMenuQueryService service;

    @Autowired
    ProductCategoryService productCategoryService;

    StorefrontSeed seed;

    @BeforeEach
    void reset() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
    }

    private static List<String> names(List<PublicProduct> products) {
        return products.stream().map(PublicProduct::name).toList();
    }

    @Test
    void groupsProductsByTheVendorsMenuGroupsInTheirDisplayOrder() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var category = seed.category("Mains", "ACTIVE");
        var drinks = seed.menuGroup(business, "Drinks", 2);
        var mains = seed.menuGroup(business, "Mains", 1);
        var riz = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        var jus = seed.product(business, category, "Jus de bissap", 500, "ACTIVE");
        var attieke = seed.product(business, category, "Attieke", 1500, "ACTIVE");
        seed.menuGroupProduct(business, mains, riz);
        seed.menuGroupProduct(business, mains, attieke);
        seed.menuGroupProduct(business, drinks, jus);

        var menu = service.menuOf(business);

        assertThat(menu.menuGroups()).extracting(PublicMenuGroup::name)
            .containsExactly("Mains", "Drinks");
        assertThat(names(menu.menuGroups().get(0).products())).containsExactly("Attieke", "Riz gras");
        assertThat(names(menu.menuGroups().get(1).products())).containsExactly("Jus de bissap");
        assertThat(menu.uncategorized()).isEmpty();
    }

    @Test
    void uncategorizedAndGroupedProductsFollowTheSameDatabaseOrder() {
        var category = seed.category("Mains", "ACTIVE");
        var grouped = seed.business("Grouped", "ACTIVE");
        var group = seed.menuGroup(grouped, "Mains", 1);
        var loose = seed.business("Loose", "ACTIVE");
        for (var name : List.of("riz", "Attieke", "Yassa")) {
            seed.menuGroupProduct(grouped, group, seed.product(grouped, category, name, 1000, "ACTIVE"));
            seed.product(loose, category, name, 1000, "ACTIVE");
        }

        var groupedOrder = names(service.menuOf(grouped).menuGroups().get(0).products());
        var looseOrder = names(service.menuOf(loose).uncategorized());

        assertThat(groupedOrder).containsExactlyInAnyOrder("riz", "Attieke", "Yassa");
        assertThat(groupedOrder).isEqualTo(looseOrder);
    }

    @Test
    void productsInNoMenuGroupAreReportedSeparately() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var category = seed.category("Mains", "ACTIVE");
        seed.product(business, category, "Loose product", 1000, "ACTIVE");

        var menu = service.menuOf(business);

        assertThat(menu.menuGroups()).isEmpty();
        assertThat(names(menu.uncategorized())).containsExactly("Loose product");
    }

    @Test
    void productsInNoMenuGroupFollowThePlatformOrderOfTheirCategories() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var drinks = seed.category("Drinks", "ACTIVE", 2);
        var meals = seed.category("Meals", "ACTIVE", 1);
        seed.product(business, drinks, "Bissap", 500, "ACTIVE");
        seed.product(business, meals, "Tiep", 2500, "ACTIVE");
        seed.product(business, drinks, "Eau", 300, "ACTIVE");
        seed.product(business, meals, "Yassa", 2500, "ACTIVE");

        var menu = service.menuOf(business);

        assertThat(names(menu.uncategorized())).containsExactly("Tiep", "Yassa", "Bissap", "Eau");
    }

    @Test
    void inactiveProductsAreHiddenAndAnEmptiedGroupIsOmitted() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var category = seed.category("Mains", "ACTIVE");
        var group = seed.menuGroup(business, "Specials", 1);
        var inactive = seed.product(business, category, "Sold out", 1000, "INACTIVE");
        seed.menuGroupProduct(business, group, inactive);
        seed.product(business, category, "Hidden loose", 1000, "INACTIVE");

        var menu = service.menuOf(business);

        assertThat(menu.menuGroups()).isEmpty();
        assertThat(menu.uncategorized()).isEmpty();
    }

    @Test
    void productCarriesPriceCategoryImagesAndOptionsInOrder() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var category = seed.category("Mains", "ACTIVE");
        var product = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        seed.image(business, product, "https://img.test/second.png", 1);
        seed.image(business, product, "https://img.test/first.png", 0);
        var size = seed.optionGroup(business, product, "Size", true, 1, 1, 2);
        var spice = seed.optionGroup(business, product, "Spice", false, 0, 2, 1);
        seed.option(business, size, "Large", 500, 2);
        seed.option(business, size, "Regular", 0, 1);
        seed.option(business, spice, "Extra hot", 0, 1);

        var loaded = service.menuOf(business).uncategorized().get(0);

        assertThat(loaded.price()).isEqualTo(Money.of(2500, CurrencyCode.XOF));
        assertThat(loaded.categoryId()).isEqualTo(category);
        assertThat(loaded.categoryName()).startsWith("Mains");
        assertThat(loaded.imageUrls()).containsExactly("https://img.test/first.png", "https://img.test/second.png");
        assertThat(loaded.optionGroups()).extracting(PublicOptionGroup::name)
            .containsExactly("Spice", "Size");
        var sizeGroup = loaded.optionGroups().get(1);
        assertThat(sizeGroup.required()).isTrue();
        assertThat(sizeGroup.minSelections()).isEqualTo(1);
        assertThat(sizeGroup.maxSelections()).isEqualTo(1);
        assertThat(sizeGroup.options()).extracting(PublicOption::name)
            .containsExactly("Regular", "Large");
        assertThat(sizeGroup.options().get(1).priceDelta()).isEqualTo(Money.of(500, CurrencyCode.XOF));
    }

    @Test
    void aDeprecatedCategoryStillNamesItsProducts() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var deprecated = seed.category("Old", "DEPRECATED");
        seed.product(business, deprecated, "Legacy dish", 1000, "ACTIVE");

        var product = service.menuOf(business).uncategorized().get(0);

        assertThat(product.categoryName()).startsWith("Old");
    }

    @Test
    void aSuspendedBusinessHasNoMenu() {
        var business = seed.business("Chez Awa", "SUSPENDED");
        var category = seed.category("Mains", "ACTIVE");
        var group = seed.menuGroup(business, "Mains", 1);
        seed.menuGroupProduct(business, group, seed.product(business, category, "Hidden", 1000, "ACTIVE"));

        var menu = service.menuOf(business);

        assertThat(menu.menuGroups()).isEmpty();
        assertThat(menu.uncategorized()).isEmpty();
    }

    @Test
    void oneBusinessNeverSeesAnotherBusinessesProducts() {
        var awa = seed.business("Chez Awa", "ACTIVE");
        var bakary = seed.business("Chez Bakary", "ACTIVE");
        var category = seed.category("Mains", "ACTIVE");
        seed.product(awa, category, "Awa dish", 1000, "ACTIVE");
        seed.product(bakary, category, "Bakary dish", 1000, "ACTIVE");

        assertThat(names(service.menuOf(awa).uncategorized())).containsExactly("Awa dish");
        assertThat(names(service.menuOf(bakary).uncategorized())).containsExactly("Bakary dish");
    }

    @Test
    void refsOfReturnsKnownCategoriesOfAnyStatusAndSkipsUnknownIds() {
        var active = seed.category("Active", "ACTIVE");
        var deprecated = seed.category("Deprecated", "DEPRECATED");

        var refs = productCategoryService.refsOf(List.of(active, deprecated, UUID.randomUUID()));

        assertThat(refs).extracting(CategoryRef::id).containsExactlyInAnyOrder(active, deprecated);
    }
}
