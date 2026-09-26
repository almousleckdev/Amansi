package com.amansi.platform.tenancy;

import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.util.List;
import java.util.UUID;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
@Import(StorefrontVisibilityIntegrationTests.ProbeConfig.class)
class StorefrontVisibilityIntegrationTests {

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
        registry.add("spring.datasource.hikari.maximum-pool-size", () -> "1");
    }

    @TestConfiguration
    static class ProbeConfig {

        @Bean
        StorefrontProbe storefrontProbe() {
            return new StorefrontProbe();
        }
    }

    static class StorefrontProbe {

        @Transactional(readOnly = true)
        @StorefrontRead
        public <T> T read(Supplier<T> query) {
            return query.get();
        }

        @Transactional(readOnly = true, noRollbackFor = IllegalArgumentException.class)
        @StorefrontRead
        public void fail() {
            throw new IllegalArgumentException("boom");
        }
    }

    @Autowired
    JdbcTemplate jdbcTemplate;

    @Autowired
    PlatformTransactionManager transactionManager;

    @Autowired
    StorefrontProbe storefrontProbe;

    @Autowired
    TenantScopedTransactionAspect tenantAspect;

    StorefrontSeed seed;
    TransactionTemplate transaction;

    UUID active;
    UUID suspended;
    UUID pending;
    UUID rejected;
    UUID deactivated;
    UUID deleted;
    UUID activeLocation;
    UUID suspendedLocation;
    UUID activeProduct;
    UUID inactiveProduct;
    UUID suspendedProduct;
    UUID activeOptionGroup;
    UUID suspendedOptionGroup;
    UUID activeMenuGroup;
    UUID suspendedMenuGroup;

    @BeforeEach
    void seedData() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        transaction = new TransactionTemplate(transactionManager);

        active = seed.business("Active", "ACTIVE");
        suspended = seed.business("Suspended", "SUSPENDED");
        pending = seed.business("Pending", "PENDING_REVIEW");
        rejected = seed.business("Rejected", "REJECTED");
        deactivated = seed.business("Deactivated", "DEACTIVATED");
        deleted = seed.business("Deleted", "DELETED");

        activeLocation = seed.location(active, "Active loc", 12.64, -8.0, "OPEN", 5000);
        suspendedLocation = seed.location(suspended, "Suspended loc", 12.64, -8.0, "OPEN", 5000);
        seed.location(pending, "Pending loc", 12.64, -8.0, "OPEN", 5000);
        seed.location(rejected, "Rejected loc", 12.64, -8.0, "OPEN", 5000);
        seed.location(deactivated, "Deactivated loc", 12.64, -8.0, "OPEN", 5000);
        seed.location(deleted, "Deleted loc", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(activeLocation, active, "08:00", "22:00");
        seed.hoursEveryDay(suspendedLocation, suspended, "08:00", "22:00");

        var category = seed.category("Mains", "ACTIVE");
        activeProduct = seed.product(active, category, "Active product", 2500, "ACTIVE");
        inactiveProduct = seed.product(active, category, "Inactive product", 2500, "INACTIVE");
        suspendedProduct = seed.product(suspended, category, "Suspended product", 2500, "ACTIVE");
        activeOptionGroup = seed.optionGroup(active, activeProduct, "Size", true, 1, 1, 1);
        suspendedOptionGroup = seed.optionGroup(suspended, suspendedProduct, "Size", true, 1, 1, 1);
        seed.option(active, activeOptionGroup, "Large", 500, 1);
        seed.option(suspended, suspendedOptionGroup, "Large", 500, 1);
        seed.image(active, activeProduct, "https://img.test/a.png", 0);
        seed.image(suspended, suspendedProduct, "https://img.test/s.png", 0);
        activeMenuGroup = seed.menuGroup(active, "Mains", 1);
        suspendedMenuGroup = seed.menuGroup(suspended, "Mains", 1);
        seed.menuGroupProduct(active, activeMenuGroup, activeProduct);
        seed.menuGroupProduct(suspended, suspendedMenuGroup, suspendedProduct);
        var inactiveOptionGroup = seed.optionGroup(active, inactiveProduct, "Size", true, 1, 1, 1);
        seed.option(active, inactiveOptionGroup, "Large", 500, 1);
        seed.image(active, inactiveProduct, "https://img.test/i.png", 0);
        seed.staffAccount(active);
        seed.staffAccount(suspended);
    }

    @AfterEach
    void clearTenant() {
        TenantContext.clear();
    }

    private <T> T inTransaction(boolean storefront, Supplier<T> query) {
        if (storefront) {
            return inStorefrontRead(query);
        }
        return transaction.execute(status -> {
            return query.get();
        });
    }

    private <T> T inStorefrontRead(Supplier<T> query) {
        return storefrontProbe.read(query);
    }

    private <T> T inWritableTransactionWithStorefrontSetting(Supplier<T> statement) {
        return transaction.execute(status -> {
            jdbcTemplate.queryForObject("select set_config('app.storefront', 'on', true)", String.class);
            return statement.get();
        });
    }

    private List<UUID> ids(String table) {
        return jdbcTemplate.queryForList("select id from " + table, UUID.class);
    }

    private long count(String table) {
        return jdbcTemplate.queryForObject("select count(*) from " + table, Long.class);
    }

    @Test
    void nothingIsVisibleWithoutAnyContext() {
        assertThat(inTransaction(false, () -> count("vendormanagement.business"))).isZero();
        assertThat(inTransaction(false, () -> count("vendormanagement.location"))).isZero();
        assertThat(inTransaction(false, () -> count("catalog.product"))).isZero();
        assertThat(inTransaction(false, () -> count("catalog.menu_group"))).isZero();
    }

    @Test
    void storefrontSeesOnlyActiveBusinesses() {
        var visible = inTransaction(true, () -> ids("vendormanagement.business"));

        assertThat(visible).containsExactly(active);
    }

    @Test
    void storefrontSeesLocationsAndHoursOfActiveBusinessesOnly() {
        var locations = inTransaction(true, () -> ids("vendormanagement.location"));
        var hoursRows = inTransaction(true, () -> count("vendormanagement.location_opening_hours"));

        assertThat(locations).containsExactly(activeLocation);
        assertThat(hoursRows).isEqualTo(7);
    }

    @Test
    void storefrontSeesOnlyActiveProductsOfActiveBusinesses() {
        var products = inTransaction(true, () -> ids("catalog.product"));

        assertThat(products).containsExactly(activeProduct);
        assertThat(products).doesNotContain(inactiveProduct, suspendedProduct);
    }

    @Test
    void optionGroupsOptionsAndImagesFollowProductVisibility() {
        assertThat(inTransaction(true, () -> ids("catalog.option_group"))).containsExactly(activeOptionGroup);
        assertThat(inTransaction(true, () -> count("catalog.option"))).isEqualTo(1);
        assertThat(inTransaction(true, () -> count("catalog.product_image"))).isEqualTo(1);
    }

    @Test
    void childrenOfAnInactiveProductAreNotVisible() {
        assertThat(inTransaction(true, () -> ids("catalog.option_group"))).containsExactly(activeOptionGroup);
        assertThat(inTransaction(true, () -> count("catalog.option"))).isEqualTo(1);
        assertThat(inTransaction(true, () -> count("catalog.product_image"))).isEqualTo(1);
    }

    @Test
    void childRowsWhoseBusinessDiffersFromTheirParentsAreNotVisible() {
        var other = seed.business("Other", "ACTIVE");
        var otherCategory = seed.category("Other mains", "ACTIVE");
        var otherProduct = seed.product(other, otherCategory, "Other product", 1000, "ACTIVE");
        var mismatchedHoursLocation = seed.location(active, "Mismatched hours", 12.64, -8.0, "OPEN", 5000);
        seed.hours(mismatchedHoursLocation, other, java.time.DayOfWeek.MONDAY, "01:00", "02:00");
        var crossGroup = seed.optionGroup(other, activeProduct, "Cross group", true, 1, 1, 2);
        seed.option(other, activeOptionGroup, "Cross option", 100, 2);
        seed.image(other, activeProduct, "https://img.test/cross.png", 1);
        seed.menuGroupProduct(other, activeMenuGroup, otherProduct);

        assertThat(inTransaction(true, () -> ids("catalog.option_group"))).containsExactly(activeOptionGroup)
            .doesNotContain(crossGroup);
        assertThat(inTransaction(true, () -> count("catalog.option"))).isEqualTo(1);
        assertThat(inTransaction(true, () -> count("catalog.product_image"))).isEqualTo(1);
        assertThat(inTransaction(true, () -> count("catalog.menu_group_product"))).isEqualTo(1);
        assertThat(inTransaction(true, () -> jdbcTemplate.queryForObject(
            "select count(*) from vendormanagement.location_opening_hours where location_id = ?", Long.class,
            mismatchedHoursLocation))).isZero();
    }

    @Test
    void menuGroupsAndTheirProductLinksFollowBusinessVisibility() {
        assertThat(inTransaction(true, () -> ids("catalog.menu_group"))).containsExactly(activeMenuGroup);
        assertThat(inTransaction(true, () -> count("catalog.menu_group_product"))).isEqualTo(1);
    }

    @Test
    void storefrontNeverExposesStaffAccounts() {
        assertThat(inTransaction(true, () -> count("vendormanagement.vendor_staff_account"))).isZero();
    }

    @Test
    void storefrontSettingDoesNotLeakIntoTheNextTransaction() {
        assertThat(inTransaction(true, () -> count("vendormanagement.location"))).isEqualTo(1);

        assertThat(inTransaction(false, () -> count("vendormanagement.location"))).isZero();
    }

    @Test
    void storefrontReadInsideAReadWriteTransactionIsRefused() {
        assertThatThrownBy(() -> transaction.execute(status -> storefrontProbe.read(() -> count("vendormanagement.location"))))
            .isInstanceOf(IllegalStateException.class)
            .hasMessageContaining("read-only transaction");
    }

    @Test
    void storefrontReadInsideATenantContextIsRefused() {
        TenantContext.set(TenantId.of(active));

        assertThatThrownBy(() -> storefrontProbe.read(() -> count("vendormanagement.location")))
            .isInstanceOf(IllegalStateException.class)
            .hasMessageContaining("tenant context");
    }

    @Test
    void storefrontSettingIsRestoredAfterASuccessfulRead() {
        var readOnly = new TransactionTemplate(transactionManager);
        readOnly.setReadOnly(true);

        var counts = readOnly.execute(status -> {
            var inside = storefrontProbe.read(() -> count("vendormanagement.location"));
            var after = count("vendormanagement.location");
            return List.of(inside, after);
        });

        assertThat(counts).containsExactly(1L, 0L);
    }

    @Test
    void storefrontSettingIsRestoredWhenTheReadFails() {
        var readOnly = new TransactionTemplate(transactionManager);
        readOnly.setReadOnly(true);

        var after = readOnly.execute(status -> {
            assertThatThrownBy(storefrontProbe::fail).isInstanceOf(IllegalArgumentException.class);
            return count("vendormanagement.location");
        });

        assertThat(after).isZero();
    }

    @Test
    void storefrontAccessIsReadOnly() {
        var updated = inWritableTransactionWithStorefrontSetting(() -> jdbcTemplate.update(
            "update vendormanagement.location set name = 'hijacked' where id = ?", activeLocation));
        var deletedRows = inWritableTransactionWithStorefrontSetting(() -> jdbcTemplate.update(
            "delete from catalog.product where id = ?", activeProduct));

        assertThat(updated).isZero();
        assertThat(deletedRows).isZero();
    }

    @Test
    void vendorTenantScopeIsUnchangedAndSeesItsOwnNonPublicRows() {
        TenantContext.set(TenantId.of(suspended));

        var businesses = transaction.execute(status -> {
            tenantAspect.applyTenantContext();
            return ids("vendormanagement.business");
        });
        var products = transaction.execute(status -> {
            tenantAspect.applyTenantContext();
            return ids("catalog.product");
        });

        assertThat(businesses).containsExactly(suspended);
        assertThat(products).containsExactly(suspendedProduct);
    }

    @Test
    void locationsHaveAGeographyPointMatchingTheirCoordinates() {
        var distance = inTransaction(true, () -> jdbcTemplate.queryForObject(
            "select st_distance(geo_point, cast(st_setsrid(st_makepoint(-8.0, 12.64), 4326) as geography)) "
                + "from vendormanagement.location where id = ?", Double.class, activeLocation));

        assertThat(distance).isLessThan(1.0);
    }
}
