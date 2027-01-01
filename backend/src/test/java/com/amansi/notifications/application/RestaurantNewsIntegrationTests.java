package com.amansi.notifications.application;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.storefront.application.NewsService;
import com.amansi.testsupport.AccountInbox;
import com.amansi.testsupport.MutableClock;
import com.amansi.testsupport.MutableClockConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(MutableClockConfiguration.class)
class RestaurantNewsIntegrationTests extends PostgresRedisIntegrationTest {

    private static final Instant NOON = MutableClockConfiguration.START.truncatedTo(ChronoUnit.DAYS).plus(Duration.ofHours(36));
    private static final String SWITCH = "/api/v1/customer/restaurant-news";

    @Autowired MockMvc mockMvc;
    @Autowired NewsService news;
    @Autowired AccountNotificationService notifications;
    @Autowired TokenService tokenService;
    @Autowired MutableClock clock;
    @Autowired @Qualifier("adminJdbcTemplate") JdbcTemplate admin;
    @Autowired JdbcTemplate jdbc;

    private StorefrontSeed seed;
    private UUID awa;
    private UUID awaLocation;
    private UUID customer;
    private AccountInbox inbox;

    @BeforeEach
    void aCustomerNearARestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        jdbc.update("delete from addressesgeo.customer_address");
        goTo(Duration.ZERO);
        awa = seed.business("Chez Awa", "ACTIVE");
        awaLocation = open(awa, "Awa Hamdallaye", 12.6392);
        customer = seed.customerWithPhone();
        livesAt(customer, 12.6400);
        inbox = new AccountInbox(notifications, customer);
    }

    private UUID open(UUID business, String name, double latitude) {
        var location = seed.location(business, name, latitude, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "00:00", "23:59");
        return location;
    }

    private void livesAt(UUID customerId, double latitude) {
        jdbc.update("""
            insert into addressesgeo.customer_address
                (id, customer_id, label, latitude, longitude, landmark, is_default, created_at, updated_at)
            values (?, ?, 'Maison', ?, -8.0029, 'Porte bleue', true, now(), now())
            """, UUID.randomUUID(), customerId, latitude);
    }

    private UUID promotion(UUID business, String name) {
        var id = UUID.randomUUID();
        admin.update("""
            insert into promotions.promotion
                (id, owner, business_id, name, scope, audience, target, kind, value, funding, valid_from, valid_until, status, created_by,
                 created_at, updated_at)
            values (?, 'VENDOR', ?, ?, 'BUSINESS', 'EVERYONE', 'FOOD', 'PERCENTAGE', 2000, 'VENDOR', ?, ?, 'ACTIVE', ?, now(), now())
            """, id, business, name, Timestamp.from(NOON.minus(Duration.ofDays(2))), Timestamp.from(NOON.plus(Duration.ofDays(60))),
            UUID.randomUUID());
        return id;
    }

    private void goTo(Duration afterNoon) {
        clock.advance(Duration.between(clock.instant(), NOON.plus(afterNoon)));
    }

    private void tellAt(Duration afterNoon) {
        goTo(afterNoon);
        news.tellCustomers();
    }

    private String bearer() {
        return "Bearer " + tokenService.issueAccessToken(customer, ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofDays(30));
    }

    @Test
    void aPromotionNearbyIsToldOnce() {
        promotion(awa, "Ramadan");

        tellAt(Duration.ZERO);
        tellAt(Duration.ofDays(1));
        tellAt(Duration.ofDays(2));

        assertThat(inbox.whenAtLeast(1)).singleElement().satisfies(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.PROMOTION_NEARBY);
            assertThat(notification.params()).containsEntry("locationId", awaLocation.toString()).containsEntry("promotionName", "Ramadan");
        });
        assertThat(inbox.typesAfterAPause()).hasSize(1);
    }

    @Test
    void neverMoreThanTwoPromotionsInAWeekNorTwoMessagesInADay() {
        for (var number = 1; number <= 4; number++) {
            promotion(awa, "Offre " + number);
        }

        tellAt(Duration.ZERO);
        tellAt(Duration.ofHours(2));
        inbox.whenAtLeast(1);
        assertThat(inbox.typesAfterAPause()).hasSize(1);
        tellAt(Duration.ofDays(1));
        tellAt(Duration.ofDays(2));
        inbox.whenAtLeast(2);
        assertThat(inbox.typesAfterAPause()).hasSize(2);
        tellAt(Duration.ofDays(8));
        assertThat(inbox.whenAtLeast(3)).hasSize(3);
    }

    @Test
    void nothingIsSentAtNightFarAwayOrFromAClosedRestaurant() {
        promotion(awa, "Ramadan");
        tellAt(Duration.ofHours(8));
        tellAt(Duration.ofHours(20));
        jdbc.update("update addressesgeo.customer_address set latitude = 13.5");
        tellAt(Duration.ofDays(1));
        jdbc.update("update addressesgeo.customer_address set latitude = 12.64");
        seed.setLocationStatus(awaLocation, "CLOSED");
        tellAt(Duration.ofDays(2));

        assertThat(inbox.typesAfterAPause()).isEmpty();
    }

    @Test
    void aNewRestaurantIsAnnouncedBeforeAPromotion() {
        promotion(awa, "Ramadan");
        var bakary = seed.business("Chez Bakary", "ACTIVE");
        open(bakary, "Bakary ACI", 12.6450);
        seed.approvedAt(bakary, NOON.minus(Duration.ofDays(3)));

        tellAt(Duration.ZERO);
        inbox.whenAtLeast(1);
        assertThat(inbox.typesAfterAPause()).containsExactly(NotificationType.RESTAURANT_OPENED_NEARBY);
        tellAt(Duration.ofDays(1));

        assertThat(inbox.whenAtLeast(2)).extracting(notification -> notification.type())
            .containsExactlyInAnyOrder(NotificationType.RESTAURANT_OPENED_NEARBY, NotificationType.PROMOTION_NEARBY);
    }

    @Test
    void oneSwitchStopsThemAll() throws Exception {
        promotion(awa, "Ramadan");
        mockMvc.perform(get(SWITCH).header("Authorization", bearer())).andExpect(jsonPath("$.enabled").value(true));
        mockMvc.perform(put(SWITCH).header("Authorization", bearer()).contentType(MediaType.APPLICATION_JSON).content("{\"enabled\":false}"))
            .andExpect(status().isOk()).andExpect(jsonPath("$.enabled").value(false));

        tellAt(Duration.ZERO);
        assertThat(inbox.typesAfterAPause()).isEmpty();

        mockMvc.perform(put(SWITCH).header("Authorization", bearer()).contentType(MediaType.APPLICATION_JSON).content("{\"enabled\":true}"))
            .andExpect(jsonPath("$.enabled").value(true));
        tellAt(Duration.ofHours(2));
        assertThat(inbox.whenAtLeast(1)).hasSize(1);
        mockMvc.perform(get(SWITCH)).andExpect(status().isUnauthorized());
    }
}
