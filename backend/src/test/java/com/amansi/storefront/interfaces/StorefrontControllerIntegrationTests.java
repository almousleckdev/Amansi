package com.amansi.storefront.interfaces;

import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.reviews.domain.Rating;
import com.amansi.reviews.domain.Review;
import com.amansi.reviews.domain.ReviewRepository;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.Map;
import java.util.TreeMap;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class StorefrontControllerIntegrationTests extends PostgresRedisIntegrationTest {

    @TestConfiguration
    static class FixedNoon {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(Instant.parse("2026-09-25T12:00:00Z"), ZoneOffset.UTC);
        }
    }

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    @Autowired
    ReviewRepository reviewRepository;

    StorefrontSeed seed;
    String customerToken;
    UUID business;
    UUID location;

    @BeforeEach
    void seedData() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        customerToken = "Bearer " + tokenService.issueAccessToken(
            UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        var category = seed.category("Mains", "ACTIVE");
        var group = seed.menuGroup(business, "Mains", 1);
        var product = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        seed.menuGroupProduct(business, group, product);
        seed.optionGroup(business, product, "Size", true, 1, 1, 1);
    }

    @Test
    void listCanBeReadWithoutLoggingIn() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations"))
            .andExpect(status().isOk());
    }

    @Test
    void listTreatsANonCustomerTokenAsAnAnonymousVisitor() throws Exception {
        var vendorToken = tokenService.issueAccessToken(
            UUID.randomUUID(), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(get("/api/v1/customer/storefront/locations").header("Authorization", "Bearer " + vendorToken))
            .andExpect(status().isOk());
    }

    @Test
    void listReturnsLocationsWithAvailabilityAndOrderingFlags() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations")
                .param("lat", "12.6392").param("lng", "-8.0029")
                .header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items[0].name").value("Awa Hamdallaye"))
            .andExpect(jsonPath("$.items[0].business.displayName").value("Chez Awa"))
            .andExpect(jsonPath("$.items[0].availability").value("OPEN"))
            .andExpect(jsonPath("$.items[0].deliverable").value(true))
            .andExpect(jsonPath("$.items[0].canOrder").value(true));
    }

    @Test
    void listShowsUpToThreeActiveDishesWithAPhotoInMenuOrder() throws Exception {
        var category = seed.category("Starters", "ACTIVE");
        var desserts = seed.menuGroup(business, "Desserts", 3);
        var starters = seed.menuGroup(business, "Starters", 0);
        dishWithPhoto(category, desserts, "Banane", "ACTIVE");
        dishWithPhoto(category, desserts, "Creme", "ACTIVE");
        dishWithPhoto(category, desserts, "Dattes", "ACTIVE");
        dishWithPhoto(category, starters, "Salade", "ACTIVE");
        dishWithPhoto(category, starters, "Ancien plat", "INACTIVE");

        mockMvc.perform(get("/api/v1/customer/storefront/locations"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.items[0].previewProducts.length()").value(3))
            .andExpect(jsonPath("$.items[0].previewProducts[0].name").value("Salade"))
            .andExpect(jsonPath("$.items[0].previewProducts[0].price.amountMinorUnits").value(1500))
            .andExpect(jsonPath("$.items[0].previewProducts[0].imageUrl").value("https://files/Salade.jpg"))
            .andExpect(jsonPath("$.items[0].previewProducts[1].name").value("Banane"))
            .andExpect(jsonPath("$.items[0].previewProducts[2].name").value("Creme"));
    }

    @Test
    void theDishesOfOneRestaurantNeverAppearUnderAnother() throws Exception {
        var other = seed.business("Chez Bintou", "ACTIVE");
        seed.location(other, "Bintou ACI", 12.6400, -8.0100, "OPEN", 5000);
        var category = seed.category("Starters", "ACTIVE");
        dishWithPhoto(category, seed.menuGroup(business, "Starters", 0), "Salade", "ACTIVE");

        mockMvc.perform(get("/api/v1/customer/storefront/locations"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.items[?(@.name=='Awa Hamdallaye')].previewProducts[*].name").value("Salade"))
            .andExpect(jsonPath("$.items[?(@.name=='Bintou ACI')].previewProducts[*]").isEmpty());
    }

    private void dishWithPhoto(UUID category, UUID group, String name, String productStatus) {
        var product = seed.product(business, category, name, 1500, productStatus);
        seed.image(business, product, "https://files/" + name + ".jpg", 0);
        seed.menuGroupProduct(business, group, product);
    }

    @Test
    void listWithoutAPinStillWorks() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.items[0].distanceMeters").doesNotExist())
            .andExpect(jsonPath("$.items[0].canOrder").value(true));
    }

    @Test
    void listClampsAnOversizedPageSize() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("size", "1000")
                .header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.size").value(50));
    }

    @Test
    void listRejectsBadPagingValues() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("page", "-1")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("size", "0")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
    }

    @Test
    void listRejectsAPinWithOnlyOneCoordinate() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("lat", "12.6")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("lng", "-8.0")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
    }

    @Test
    void listRejectsOutOfRangeAndNonFiniteCoordinates() throws Exception {
        for (var bad : new String[][] {{"91", "0"}, {"0", "181"}, {"NaN", "0"}, {"0", "Infinity"}}) {
            mockMvc.perform(get("/api/v1/customer/storefront/locations")
                    .param("lat", bad[0]).param("lng", bad[1])
                    .header("Authorization", customerToken))
                .andExpect(status().isBadRequest());
        }
    }

    @Test
    void menuReturnsTheLocationAndItsGroupedProducts() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", location)
                .header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.location.canOrder").value(true))
            .andExpect(jsonPath("$.menuGroups[0].name").value("Mains"))
            .andExpect(jsonPath("$.menuGroups[0].products[0].name").value("Riz gras"))
            .andExpect(jsonPath("$.menuGroups[0].products[0].price.amountMinorUnits").value(2500))
            .andExpect(jsonPath("$.menuGroups[0].products[0].price.currency").value("XOF"))
            .andExpect(jsonPath("$.menuGroups[0].products[0].optionGroups[0].name").value("Size"));
    }

    @Test
    void menuOfAnUnknownLocationIsNotFound() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", UUID.randomUUID())
                .header("Authorization", customerToken))
            .andExpect(status().isNotFound());
    }

    @Test
    void menuOfASuspendedBusinessLooksIdenticalToAnUnknownLocation() throws Exception {
        var suspended = seed.business("Chez Bakary", "SUSPENDED");
        var hidden = seed.location(suspended, "Hidden", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(hidden, suspended, "08:00", "22:00");

        var unknown = UUID.randomUUID();
        var suspendedResponse = mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", hidden)
                .header("Authorization", customerToken))
            .andExpect(status().isNotFound())
            .andReturn().getResponse().getContentAsString();
        var unknownResponse = mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", unknown)
                .header("Authorization", customerToken))
            .andExpect(status().isNotFound())
            .andReturn().getResponse().getContentAsString();

        assertThat(withoutVolatileFields(suspendedResponse, hidden))
            .isEqualTo(withoutVolatileFields(unknownResponse, unknown));
    }

    private static Map<String, Object> withoutVolatileFields(String body, UUID locationId) throws Exception {
        var fields = new TreeMap<>(new ObjectMapper().readValue(body, new TypeReference<Map<String, Object>>() { }));
        fields.remove("traceId");
        fields.remove("timestamp");
        fields.replaceAll((key, value) -> value.toString().replace(locationId.toString(), "ID"));
        return fields;
    }

    @Test
    void menuRejectsAPinWithOnlyOneCoordinate() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", location).param("lat", "12.6")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
    }

    @Test
    void menuRejectsAnOutOfRangePin() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", location)
                .param("lat", "91").param("lng", "0")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
    }

    @Test
    void menuRejectsANonNumericLatitude() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", location)
                .param("lat", "abc").param("lng", "0")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
    }

    @Test
    void theMenuCanBeReadWithoutLoggingIn() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", location))
            .andExpect(status().isOk());
    }

    private void review(int rating, String comment, Duration age) {
        reviewRepository.save(Review.write(
            UUID.randomUUID(), UUID.randomUUID(), business, location, "Awa T.", new Rating(rating), comment, null, java.util.List.of(),
            Instant.parse("2026-09-25T12:00:00Z").minus(age)));
    }

    @Test
    void aLocationWithoutReviewsHasNoRating() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.items[0].rating").doesNotExist());
    }

    @Test
    void theListAndTheMenuCarryTheAverageRatingAndTheReviewCount() throws Exception {
        review(5, "Top", Duration.ofDays(1));
        review(4, "Bien", Duration.ofDays(2));
        review(4, "Bon", Duration.ofDays(3));

        mockMvc.perform(get("/api/v1/customer/storefront/locations").header("Authorization", customerToken))
            .andExpect(jsonPath("$.items[0].rating.average").value(4.3))
            .andExpect(jsonPath("$.items[0].rating.count").value(3));
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/menu")
                .header("Authorization", customerToken))
            .andExpect(jsonPath("$.location.rating.average").value(4.3))
            .andExpect(jsonPath("$.location.rating.count").value(3));
    }

    @Test
    void theBusinessCoverImageIsOnTheListAndTheMenu() throws Exception {
        seed.coverImage(business, "https://cdn/cover.jpg");

        mockMvc.perform(get("/api/v1/customer/storefront/locations").header("Authorization", customerToken))
            .andExpect(jsonPath("$.items[0].business.coverImageUrl").value("https://cdn/cover.jpg"));
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/menu")
                .header("Authorization", customerToken))
            .andExpect(jsonPath("$.location.business.coverImageUrl").value("https://cdn/cover.jpg"));
    }

    @Test
    void reviewsReturnTheSummaryWithTheDistributionAndTheNewestReviewsFirst() throws Exception {
        review(5, "older", Duration.ofDays(5));
        review(2, "newer", Duration.ofDays(1));

        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/reviews")
                .header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.summary.count").value(2))
            .andExpect(jsonPath("$.summary.average").value(3.5))
            .andExpect(jsonPath("$.summary.distribution.5").value(1))
            .andExpect(jsonPath("$.summary.distribution.2").value(1))
            .andExpect(jsonPath("$.summary.distribution.3").value(0))
            .andExpect(jsonPath("$.reviews.total").value(2))
            .andExpect(jsonPath("$.reviews.items[0].comment").value("newer"))
            .andExpect(jsonPath("$.reviews.items[0].reviewerName").value("Awa T."))
            .andExpect(jsonPath("$.reviews.items[0].rating").value(2))
            .andExpect(jsonPath("$.reviews.items[1].comment").value("older"));
    }

    @Test
    void reviewsCanBeFilteredByTone() throws Exception {
        review(5, "loved it", Duration.ofDays(1));
        review(1, "awful", Duration.ofDays(1));

        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/reviews")
                .param("filter", "negative").header("Authorization", customerToken))
            .andExpect(jsonPath("$.reviews.total").value(1))
            .andExpect(jsonPath("$.reviews.items[0].comment").value("awful"))
            .andExpect(jsonPath("$.summary.count").value(2));
    }

    @Test
    void reviewsCanBeReadWithoutLoggingIn() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/reviews"))
            .andExpect(status().isOk());
    }

    @Test
    void reviewsOfAnUnknownOrSuspendedLocationLookTheSame() throws Exception {
        var suspended = seed.business("Chez Bakary", "SUSPENDED");
        var hiddenLocation = seed.location(suspended, "Bakary ACI", 12.64, -8.0, "OPEN", 5000);

        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + UUID.randomUUID() + "/reviews")
                .header("Authorization", customerToken))
            .andExpect(status().isNotFound());
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + hiddenLocation + "/reviews")
                .header("Authorization", customerToken))
            .andExpect(status().isNotFound());
    }

    @Test
    void anUnknownReviewFilterIsABadRequest() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/reviews")
                .param("filter", "bogus").header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
    }

    @Test
    void theListAndTheMenuSayWhetherTheRestaurantTakesTableBookings() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").header("Authorization", customerToken))
            .andExpect(jsonPath("$.items[0].acceptsBookings").value(false));

        seed.bookingCapacity(location, 30);

        mockMvc.perform(get("/api/v1/customer/storefront/locations").header("Authorization", customerToken))
            .andExpect(jsonPath("$.items[0].acceptsBookings").value(true));
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/menu")
                .header("Authorization", customerToken))
            .andExpect(jsonPath("$.location.acceptsBookings").value(true));
    }

    private void expectBookings(boolean open) throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").header("Authorization", customerToken))
            .andExpect(jsonPath("$.items[0].acceptsBookings").value(open));
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/menu")
                .header("Authorization", customerToken))
            .andExpect(jsonPath("$.location.acceptsBookings").value(open));
    }

    @Test
    void aRestaurantThatEnteredItsTablesTakesBookingsWithoutANumberOfGuests() throws Exception {
        seed.diningTable(business, location, 1, true);

        expectBookings(true);
    }

    @Test
    void aRestaurantWhoseTablesAreAllSwitchedOffTakesNoBookings() throws Exception {
        seed.bookingCapacity(location, 30);
        seed.diningTable(business, location, 1, false);

        expectBookings(false);
    }

    @Test
    void aRestaurantThatSwitchedBookingsOffIsNotShownAsTakingThem() throws Exception {
        seed.diningTable(business, location, 1, true);
        seed.bookingsSwitchedOff(business, location);

        expectBookings(false);
    }

    @Test
    void aLocationCarriesItsCoordinatesPhoneAndWeeklyOpeningHours() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/menu")
                .header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.location.latitude").value(12.6392))
            .andExpect(jsonPath("$.location.longitude").value(-8.0029))
            .andExpect(jsonPath("$.location.phoneNumber").value("+22370000000"))
            .andExpect(jsonPath("$.location.openingHours.length()").value(7))
            .andExpect(jsonPath("$.location.openingHours[?(@.day == 'MONDAY')].opensAt").value("08:00:00"))
            .andExpect(jsonPath("$.location.openingHours[?(@.day == 'MONDAY')].closesAt").value("22:00:00"));
        mockMvc.perform(get("/api/v1/customer/storefront/locations").header("Authorization", customerToken))
            .andExpect(jsonPath("$.items[0].latitude").value(12.6392))
            .andExpect(jsonPath("$.items[0].phoneNumber").value("+22370000000"));
    }

    @Test
    void aLocationWithoutOpeningHoursListsNone() throws Exception {
        var noHours = seed.location(business, "Awa ACI", 12.64, -8.0, "OPEN", 5000);

        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + noHours + "/menu")
                .header("Authorization", customerToken))
            .andExpect(jsonPath("$.location.openingHours.length()").value(0));
    }
}
