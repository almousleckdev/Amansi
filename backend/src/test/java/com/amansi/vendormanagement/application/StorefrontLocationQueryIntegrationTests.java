package com.amansi.vendormanagement.application;

import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.testsupport.StorefrontSeed;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService.PublicLocation;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.HashSet;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.within;

@Testcontainers
@SpringBootTest
class StorefrontLocationQueryIntegrationTests {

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

    @TestConfiguration
    static class FixedNoon {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(Instant.parse("2026-09-25T12:00:00Z"), ZoneOffset.UTC);
        }
    }

    private static final GeoPoint PIN = GeoPoint.of(12.6392, -8.0029);
    private static final PageRequest FIRST_PAGE = PageRequest.of(0, 50, 50);

    @Autowired
    StorefrontLocationQueryService service;

    StorefrontSeed seed;

    @BeforeEach
    void reset() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
    }

    private UUID openLocation(UUID business, String name, double latitude, double longitude, int radius) {
        var location = seed.location(business, name, latitude, longitude, "OPEN", radius);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        return location;
    }

    private PublicLocation byName(List<PublicLocation> locations, String name) {
        return locations.stream().filter(location -> location.name().equals(name)).findFirst().orElseThrow();
    }

    @Test
    void listsEveryLocationOfActiveBusinessesAndNoOthers() {
        var active = seed.business("Chez Awa", "ACTIVE");
        var suspended = seed.business("Chez Bakary", "SUSPENDED");
        var pending = seed.business("Chez Coumba", "PENDING_REVIEW");
        openLocation(active, "Awa Hamdallaye", 12.64, -8.0, 5000);
        openLocation(suspended, "Bakary ACI", 12.64, -8.0, 5000);
        openLocation(pending, "Coumba Badalabougou", 12.64, -8.0, 5000);

        var page = service.list(null, FIRST_PAGE);

        assertThat(page.items()).extracting(PublicLocation::name).containsExactly("Awa Hamdallaye");
        assertThat(page.totalItems()).isEqualTo(1);
        assertThat(page.items().get(0).businessDisplayName()).isEqualTo("Chez Awa");
    }

    @Test
    void withoutAPinTheListIsAlphabeticalWithNoDistanceOrDeliverability() {
        var business = seed.business("Chez Awa", "ACTIVE");
        openLocation(business, "Zebra", 12.64, -8.0, 5000);
        openLocation(business, "Alpha", 12.64, -8.0, 5000);

        var items = service.list(null, FIRST_PAGE).items();

        assertThat(items).extracting(PublicLocation::name).containsExactly("Alpha", "Zebra");
        assertThat(items).allSatisfy(location -> {
            assertThat(location.distanceMeters()).isNull();
            assertThat(location.deliverable()).isNull();
        });
    }

    @Test
    void withAPinTheListIsNearestFirstWithDistances() {
        var business = seed.business("Chez Awa", "ACTIVE");
        openLocation(business, "Far", PIN.latitude() + 0.09, PIN.longitude(), 20000);
        openLocation(business, "Here", PIN.latitude(), PIN.longitude(), 5000);
        openLocation(business, "Near", PIN.latitude() + 0.009, PIN.longitude(), 5000);

        var items = service.list(PIN, FIRST_PAGE).items();

        assertThat(items).extracting(PublicLocation::name).containsExactly("Here", "Near", "Far");
        assertThat(items.get(0).distanceMeters()).isCloseTo(0.0, within(1.0));
        assertThat(items.get(1).distanceMeters()).isCloseTo(1000.0, within(15.0));
        assertThat(items.get(2).distanceMeters()).isCloseTo(10000.0, within(150.0));
    }

    @Test
    void locationsBeyondTheirDeliveryRadiusAreNotDeliverableAndCannotOrder() {
        var business = seed.business("Chez Awa", "ACTIVE");
        openLocation(business, "Reaches", PIN.latitude() + 0.009, PIN.longitude(), 5000);
        openLocation(business, "Too short", PIN.latitude() + 0.009, PIN.longitude(), 500);

        var items = service.list(PIN, FIRST_PAGE).items();

        var reaches = byName(items, "Reaches");
        assertThat(reaches.deliverable()).isTrue();
        assertThat(reaches.canOrder()).isTrue();
        assertThat(reaches.cannotOrderReason()).isNull();
        var tooShort = byName(items, "Too short");
        assertThat(tooShort.deliverable()).isFalse();
        assertThat(tooShort.canOrder()).isFalse();
        assertThat(tooShort.cannotOrderReason()).isEqualTo("OUTSIDE_DELIVERY_AREA");
    }

    @Test
    void reportsOutsideOpeningHoursWithTheNextOpening() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = seed.location(business, "Late shift", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "13:00", "22:00");

        var view = service.list(null, FIRST_PAGE).items().get(0);

        assertThat(view.availability()).isEqualTo("OUTSIDE_OPENING_HOURS");
        assertThat(view.nextOpensAt()).isEqualTo(Instant.parse("2026-09-25T13:00:00Z"));
        assertThat(view.canOrder()).isFalse();
        assertThat(view.cannotOrderReason()).isEqualTo("OUTSIDE_OPENING_HOURS");
    }

    @Test
    void manuallyClosedLocationCannotOrderEvenInsideItsHours() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = seed.location(business, "Closed", 12.64, -8.0, "CLOSED", 5000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");

        var view = service.list(null, FIRST_PAGE).items().get(0);

        assertThat(view.availability()).isEqualTo("CLOSED");
        assertThat(view.canOrder()).isFalse();
        assertThat(view.cannotOrderReason()).isEqualTo("LOCATION_CLOSED");
        assertThat(view.nextOpensAt()).isEqualTo(Instant.parse("2026-09-26T08:00:00Z"));
    }

    @Test
    void openLocationInsideItsHoursCanOrder() {
        var business = seed.business("Chez Awa", "ACTIVE");
        openLocation(business, "Open", 12.64, -8.0, 5000);

        var view = service.list(null, FIRST_PAGE).items().get(0);

        assertThat(view.availability()).isEqualTo("OPEN");
        assertThat(view.nextOpensAt()).isNull();
        assertThat(view.canOrder()).isTrue();
    }

    @Test
    void locationWithNoOpeningHoursOnRecordIsListedAsOutsideOpeningHours() {
        var business = seed.business("Chez Awa", "ACTIVE");
        seed.location(business, "No hours", 12.64, -8.0, "OPEN", 5000);

        var view = service.list(null, FIRST_PAGE).items().get(0);

        assertThat(view.availability()).isEqualTo("OUTSIDE_OPENING_HOURS");
        assertThat(view.nextOpensAt()).isNull();
        assertThat(view.canOrder()).isFalse();
    }

    @Test
    void pagingIsStableAcrossLocationsAtTheSameDistanceAndReportsTotals() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var expected = new HashSet<UUID>();
        for (int i = 0; i < 5; i++) {
            expected.add(openLocation(business, "Twin " + i, 12.64, -8.0, 5000));
        }

        var seen = new HashSet<UUID>();
        for (int page = 0; page < 3; page++) {
            var result = service.list(PIN, PageRequest.of(page, 2, 50));
            assertThat(result.totalItems()).isEqualTo(5);
            result.items().forEach(location -> assertThat(seen.add(location.id())).isTrue());
        }

        assertThat(seen).isEqualTo(expected);
    }

    @Test
    void aPagePastTheEndIsEmptyWithTheCorrectTotal() {
        var business = seed.business("Chez Awa", "ACTIVE");
        openLocation(business, "Only", 12.64, -8.0, 5000);

        var result = service.list(null, PageRequest.of(4, 20, 50));

        assertThat(result.items()).isEmpty();
        assertThat(result.totalItems()).isEqualTo(1);
    }

    @Test
    void findReturnsAPublicLocationAndNothingForAHiddenOne() {
        var active = seed.business("Chez Awa", "ACTIVE");
        var suspended = seed.business("Chez Bakary", "SUSPENDED");
        var visible = openLocation(active, "Visible", 12.64, -8.0, 5000);
        var hidden = openLocation(suspended, "Hidden", 12.64, -8.0, 5000);

        assertThat(service.find(visible, null)).isPresent();
        assertThat(service.find(hidden, null)).isEmpty();
        assertThat(service.find(UUID.randomUUID(), null)).isEmpty();
    }

    @Test
    void findAppliesThePinToDistanceAndDeliverability() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = openLocation(business, "Near", PIN.latitude() + 0.009, PIN.longitude(), 5000);

        var view = service.find(location, PIN).orElseThrow();

        assertThat(view.distanceMeters()).isCloseTo(1000.0, within(15.0));
        assertThat(view.deliverable()).isTrue();
    }
}
