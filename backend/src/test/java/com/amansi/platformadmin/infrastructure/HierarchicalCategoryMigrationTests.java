package com.amansi.platformadmin.infrastructure;

import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.utility.DockerImageName;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class HierarchicalCategoryMigrationTests {

    private static final UUID MENU_CATEGORY = UUID.randomUUID();
    private static final UUID APPROVED_PRODUCT_SUGGESTION = UUID.randomUUID();
    private static final UUID CUSTOM_CUISINE = UUID.randomUUID();
    private static final UUID DIETARY_CATEGORY = UUID.randomUUID();
    private static final UUID DIETARY_SUGGESTION = UUID.randomUUID();
    private static final UUID BUSINESS = UUID.randomUUID();

    private static PostgreSQLContainer<?> postgres;
    private static JdbcTemplate jdbc;

    @BeforeAll
    static void migrateAnExistingDatabaseHoldingLiveData() {
        postgres = new PostgreSQLContainer<>(
                DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
            .withUsername("postgres")
            .withPassword("postgres")
            .withDatabaseName("amansi")
            .withInitScript("db-init/roles.sql");
        postgres.start();
        var dataSource = new DriverManagerDataSource(postgres.getJdbcUrl(), "postgres", "postgres");
        jdbc = new JdbcTemplate(dataSource);
        flyway(dataSource, "69").migrate();

        jdbc.update("""
            insert into platformadmin.category (id, kind, name, display_order, status, created_at, logo_url)
            values (?, 'MENU', 'Wraps', 20, 'ACTIVE', now(), 'https://files.example/wraps.png')""", MENU_CATEGORY);
        jdbc.update("""
            insert into platformadmin.category (id, kind, name, display_order, status, created_at)
            values (?, 'CUISINE', 'Ethiopian', 30, 'ACTIVE', now())""", CUSTOM_CUISINE);
        jdbc.update("""
            insert into platformadmin.category (id, kind, name, display_order, status, created_at)
            values (?, 'DIETARY', 'Halal', 1, 'ACTIVE', now())""", DIETARY_CATEGORY);
        insertSuggestion(APPROVED_PRODUCT_SUGGESTION, "MENU", "Wraps", MENU_CATEGORY);
        insertSuggestion(DIETARY_SUGGESTION, "DIETARY", "Halal", DIETARY_CATEGORY);
        jdbc.update("insert into vendormanagement.business_category (business_id, category_id) values (?, ?)", BUSINESS, CUSTOM_CUISINE);
        jdbc.update("insert into vendormanagement.business_category (business_id, category_id) values (?, ?)", BUSINESS, DIETARY_CATEGORY);

        flyway(dataSource, null).migrate();
    }

    @AfterAll
    static void stop() {
        postgres.stop();
    }

    private static Flyway flyway(DriverManagerDataSource dataSource, String target) {
        var configuration = Flyway.configure().dataSource(dataSource).schemas("public");
        return (target == null ? configuration : configuration.target(target)).load();
    }

    private static void insertSuggestion(UUID id, String kind, String name, UUID resultingCategoryId) {
        jdbc.update("""
            insert into platformadmin.category_suggestion
                (id, kind, suggested_name, business_id, status, resulting_category_id, created_at)
            values (?, ?, ?, ?, 'APPROVED', ?, now())""", id, kind, name, BUSINESS, resultingCategoryId);
    }

    @Test
    void anApprovedProductSuggestionKeepsPointingAtItsCategoryWhichMovedToProductCategories() {
        assertThat(jdbc.queryForObject(
            "select count(*) from platformadmin.product_category where id = ? and name = 'Wraps'", Integer.class, MENU_CATEGORY))
            .isEqualTo(1);
        assertThat(jdbc.queryForObject(
            "select kind || ':' || resulting_category_id from platformadmin.category_suggestion where id = ?",
            String.class, APPROVED_PRODUCT_SUGGESTION)).isEqualTo("PRODUCT:" + MENU_CATEGORY);
        assertThat(jdbc.queryForObject("select count(*) from platformadmin.category where id = ?", Integer.class, MENU_CATEGORY))
            .isZero();
    }

    @Test
    void anAdminCreatedCuisineStaysLinkedToItsBusinessUnderTheFoodVertical() {
        assertThat(jdbc.queryForObject(
            "select p.slug from platformadmin.category c join platformadmin.category p on p.id = c.parent_id where c.id = ?",
            String.class, CUSTOM_CUISINE)).isEqualTo("food-and-dining");
        assertThat(jdbc.queryForObject(
            "select is_primary from vendormanagement.business_category where business_id = ? and category_id = ?",
            Boolean.class, BUSINESS, CUSTOM_CUISINE)).isFalse();
    }

    @Test
    void retiredDietaryCategoriesAreRemovedTogetherWithTheirLinksAndSuggestions() {
        assertThat(jdbc.queryForObject("select count(*) from platformadmin.category where id = ?", Integer.class, DIETARY_CATEGORY))
            .isZero();
        assertThat(jdbc.queryForObject(
            "select count(*) from vendormanagement.business_category where category_id = ?", Integer.class, DIETARY_CATEGORY))
            .isZero();
        assertThat(jdbc.queryForObject("select count(*) from platformadmin.category_suggestion where id = ?", Integer.class, DIETARY_SUGGESTION))
            .isZero();
    }

    @Test
    void everyCategoryEndsUpWithAUniqueSlugAndNoneIsOrphaned() {
        assertThat(jdbc.queryForObject("select count(*) - count(distinct slug) from platformadmin.category", Integer.class)).isZero();
        assertThat(jdbc.queryForObject(
            "select count(*) from platformadmin.category c where c.parent_id is not null "
                + "and not exists (select 1 from platformadmin.category p where p.id = c.parent_id)", Integer.class)).isZero();
    }
}
