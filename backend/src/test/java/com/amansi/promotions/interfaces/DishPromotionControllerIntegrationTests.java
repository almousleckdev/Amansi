package com.amansi.promotions.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import tools.jackson.databind.ObjectMapper;

import java.time.Duration;
import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class DishPromotionControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String PROMOTIONS = "/api/v1/vendor/promotions";

    @Autowired
    MockMvc mockMvc;

    @Autowired
    ObjectMapper json;

    @Autowired
    TokenService tokenService;

    @Autowired
    @Qualifier("adminJdbcTemplate")
    JdbcTemplate jdbc;

    UUID location;
    UUID fish;
    UUID rice;
    UUID grills;
    UUID otherDish;
    UUID otherGroup;
    String owner;
    String staff;
    String customer;

    @BeforeEach
    void seed() {
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        var business = seed.business("Chez Awa", "ACTIVE");
        var other = seed.business("Chez Bakary", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        var category = seed.category("Mains", "ACTIVE");
        fish = seed.product(business, category, "Capitaine braisé", 6500, "ACTIVE");
        rice = seed.product(business, category, "Riz gras", 1000, "ACTIVE");
        grills = seed.menuGroup(business, "Grillades", 1);
        seed.menuGroupProduct(business, grills, fish);
        otherDish = seed.product(other, category, "Tô", 1500, "ACTIVE");
        otherGroup = seed.menuGroup(other, "Plats", 1);
        owner = token(seed.staffAccount(business, "OWNER"), ActorType.VENDOR_STAFF);
        staff = token(seed.staffAccount(business, "STAFF"), ActorType.VENDOR_STAFF);
        customer = token(UUID.randomUUID(), ActorType.CUSTOMER);
    }

    private String token(UUID account, ActorType actor) {
        return "Bearer " + tokenService.issueAccessToken(account, actor, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private Map<String, Object> promotion(String kind, long value, String selection, UUID... items) {
        var body = new LinkedHashMap<String, Object>();
        body.put("name", "Nouvel An");
        body.put("target", "FOOD");
        body.put("kind", kind);
        body.put("value", value);
        body.put("occasion", "FEAST");
        body.put("selection", selection);
        body.put("itemIds", List.of(items));
        body.put("validFrom", Instant.now().minus(Duration.ofDays(1)).toString());
        body.put("validUntil", Instant.now().plus(Duration.ofDays(30)).toString());
        return body;
    }

    private ResultActions send(MockHttpServletRequestBuilder request, String token, Object body) throws Exception {
        return mockMvc.perform(request.header("Authorization", token)
            .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body)));
    }

    private String created(Object body) throws Exception {
        var response = send(post(PROMOTIONS), owner, body).andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
        return PROMOTIONS + "/" + json.readTree(response).get("id").asText();
    }

    private String published(Object body) throws Exception {
        var path = created(body);
        mockMvc.perform(post(path + "/submit").header("Authorization", owner)).andExpect(status().isOk());
        return path;
    }

    private ResultActions changePrice(UUID dish, long price) throws Exception {
        return send(put("/api/v1/vendor/catalog/products/" + dish + "/price"), owner, Map.of("price", Map.of("amountMinorUnits", price, "currency", "XOF")));
    }

    @Test
    void aPromotionKeepsItsOccasionDishesAndHours() throws Exception {
        var body = promotion("PERCENTAGE", 1_500, "DISHES", fish, rice);
        body.put("activeDays", List.of("MONDAY", "THURSDAY"));
        body.put("activeFrom", "15:00");
        body.put("activeUntil", "17:00");
        published(body);

        mockMvc.perform(get(PROMOTIONS).header("Authorization", owner))
            .andExpect(jsonPath("$.items[0].status").value("ACTIVE"))
            .andExpect(jsonPath("$.items[0].occasion").value("FEAST"))
            .andExpect(jsonPath("$.items[0].selection").value("DISHES"))
            .andExpect(jsonPath("$.items[0].itemIds", hasSize(2)))
            .andExpect(jsonPath("$.items[0].activeDays[1]").value("THURSDAY"))
            .andExpect(jsonPath("$.items[0].activeFrom").value("15:00:00"))
            .andExpect(jsonPath("$.items[0].sales").value(0))
            .andExpect(jsonPath("$.items[0].newCustomers").value(0));
        assertThat(jdbc.queryForObject(
            "select count(distinct business_id) from promotions.promotion_item where business_id is not null", Long.class)).isEqualTo(1);
    }

    @Test
    void theResultsCountOrdersSalesAndNewCustomers() throws Exception {
        var id = UUID.fromString(published(promotion("PERCENTAGE", 1_500, "DISHES", fish)).substring(PROMOTIONS.length() + 1));
        for (var first : List.of(true, false)) {
            jdbc.update("""
                insert into promotions.promotion_application
                    (id, promotion_id, customer_id, order_id, status, amount_minor_units, reserved_at, food_subtotal_minor_units, first_at_restaurant)
                values (?, ?, ?, ?, 'CONSUMED', 500, now(), 4000, ?)
                """, UUID.randomUUID(), id, UUID.randomUUID(), UUID.randomUUID(), first);
        }

        mockMvc.perform(get(PROMOTIONS).header("Authorization", owner))
            .andExpect(jsonPath("$.items[0].uses").value(2)).andExpect(jsonPath("$.items[0].amountGiven").value(1000))
            .andExpect(jsonPath("$.items[0].sales").value(8000)).andExpect(jsonPath("$.items[0].newCustomers").value(1));

        jdbc.update("update promotions.promotion_application set food_subtotal_minor_units = null, first_at_restaurant = null where first_at_restaurant");
        mockMvc.perform(get(PROMOTIONS).header("Authorization", owner))
            .andExpect(jsonPath("$.items[0].uses").value(2)).andExpect(jsonPath("$.items[0].sales").isEmpty())
            .andExpect(jsonPath("$.items[0].newCustomers").isEmpty());
    }

    @Test
    void aRestaurantCannotPromoteTheDishesOrGroupsOfAnother() throws Exception {
        for (var body : List.of(
                promotion("PERCENTAGE", 1_000, "DISHES", fish, otherDish), promotion("PERCENTAGE", 1_000, "GROUPS", otherGroup),
                promotion("PERCENTAGE", 1_000, "GROUPS", fish))) {
            send(post(PROMOTIONS), owner, body).andExpect(status().isNotFound());
            send(post(PROMOTIONS + "/preview"), owner, body).andExpect(status().isNotFound());
        }
    }

    @Test
    void choosingNoDishIsRefused() throws Exception {
        send(post(PROMOTIONS), owner, promotion("PERCENTAGE", 1_000, "DISHES")).andExpect(status().isBadRequest());
    }

    @Test
    void thePreviewShowsWhatARealDishCostsAndBrings() throws Exception {
        send(post(PROMOTIONS + "/preview"), owner, promotion("PERCENTAGE", 2_000, "DISHES", rice, fish))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.example.dishName").value("Capitaine braisé")).andExpect(jsonPath("$.example.price").value(6500))
            .andExpect(jsonPath("$.example.discount").value(1300)).andExpect(jsonPath("$.example.customerPays").value(5200))
            .andExpect(jsonPath("$.example.restaurantReceives").value(5200)).andExpect(jsonPath("$.recentlyRaisedDishes", hasSize(0)));
        send(post(PROMOTIONS + "/preview"), staff, promotion("PERCENTAGE", 2_000, "MENU")).andExpect(status().isForbidden());
        assertThat(jdbc.queryForObject("select count(*) from promotions.promotion", Long.class)).isZero();
    }

    @Test
    void aFreeDishAndASetMenuShowTheirPriceArePublishedAndReachTheCustomerApp() throws Exception {
        send(post(PROMOTIONS + "/preview"), owner, promotion("ONE_FREE", 1, "DISHES", rice, fish))
            .andExpect(status().isOk()).andExpect(jsonPath("$.example.price").value(13000))
            .andExpect(jsonPath("$.example.discount").value(6500)).andExpect(jsonPath("$.example.customerPays").value(6500));
        send(post(PROMOTIONS + "/preview"), owner, promotion("SET_PRICE", 6_000, "DISHES", rice, fish))
            .andExpect(status().isOk()).andExpect(jsonPath("$.example.price").value(7500))
            .andExpect(jsonPath("$.example.customerPays").value(6000));

        published(promotion("ONE_FREE", 1, "GROUPS", grills));
        published(promotion("SET_PRICE", 6_000, "DISHES", rice, fish));

        mockMvc.perform(get("/api/v1/customer/offers").param("locationIds", location.toString()).header("Authorization", customer))
            .andExpect(jsonPath("$[0].dishPromotions", hasSize(2)))
            .andExpect(jsonPath("$[0].dishPromotions[?(@.kind == 'SET_PRICE')].value").value(6000))
            .andExpect(jsonPath("$[0].dishPromotions[?(@.kind == 'SET_PRICE')].itemIds.length()").value(2));
        mockMvc.perform(get("/api/v1/customer/storefront/locations/" + location + "/menu").header("Authorization", customer))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$..[?(@.name == 'Capitaine braisé')].promotion.kind").value("ONE_FREE"))
            .andExpect(jsonPath("$..[?(@.name == 'Capitaine braisé')].promotion.price.amountMinorUnits").value(6500));
    }

    @Test
    void anUnfairSetMenuIsRefused() throws Exception {
        send(post(PROMOTIONS + "/preview"), owner, promotion("SET_PRICE", 7_500, "DISHES", rice, fish))
            .andExpect(status().isUnprocessableEntity()).andExpect(jsonPath("$.code").value("SET_MENU_NOT_CHEAPER"));
        send(post(PROMOTIONS + "/preview"), owner, promotion("SET_PRICE", 2_000, "DISHES", rice, fish))
            .andExpect(status().isUnprocessableEntity()).andExpect(jsonPath("$.code").value("DISCOUNT_TOO_HIGH"));
        send(post(PROMOTIONS), owner, promotion("SET_PRICE", 6_000, "DISHES", fish)).andExpect(status().isBadRequest());
        send(post(PROMOTIONS), owner, promotion("ONE_FREE", 1, "MENU")).andExpect(status().isBadRequest());
        send(post(PROMOTIONS), owner, promotion("SET_PRICE", 6_000, "DISHES", fish, otherDish)).andExpect(status().isNotFound());
    }

    @Test
    void aFixedAmountAboveSeventyPercentOfADishIsRefused() throws Exception {
        send(post(PROMOTIONS + "/preview"), owner, promotion("FIXED", 701, "DISHES", fish, rice))
            .andExpect(status().isUnprocessableEntity()).andExpect(jsonPath("$.code").value("DISCOUNT_TOO_HIGH"));
        var path = created(promotion("FIXED", 701, "DISHES", fish, rice));
        mockMvc.perform(post(path + "/submit").header("Authorization", owner))
            .andExpect(status().isUnprocessableEntity()).andExpect(jsonPath("$.code").value("DISCOUNT_TOO_HIGH"));

        published(promotion("FIXED", 700, "DISHES", fish, rice));
    }

    @Test
    void aDishWhosePriceWasJustRaisedCannotEnterAPromotion() throws Exception {
        changePrice(fish, 7_000).andExpect(status().is2xxSuccessful());
        send(post(PROMOTIONS + "/preview"), owner, promotion("PERCENTAGE", 1_000, "GROUPS", grills))
            .andExpect(status().isOk()).andExpect(jsonPath("$.recentlyRaisedDishes[0]").value("Capitaine braisé"));
        for (var body : List.of(promotion("PERCENTAGE", 1_000, "GROUPS", grills), promotion("PERCENTAGE", 1_000, "MENU"))) {
            var path = created(body);
            mockMvc.perform(post(path + "/submit").header("Authorization", owner))
                .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("DISH_PRICE_RAISED_RECENTLY"))
                .andExpect(jsonPath("$.dishes[0]").value("Capitaine braisé"));
        }
        published(promotion("PERCENTAGE", 1_000, "DISHES", rice));

        jdbc.update("update catalog.product set price_raised_at = now() - interval '7 days'");
        published(promotion("PERCENTAGE", 1_000, "GROUPS", grills));
    }

    @Test
    void thePriceOfADishInPromotionIsNotRaisedButCanBeLowered() throws Exception {
        var path = published(promotion("PERCENTAGE", 1_000, "GROUPS", grills));

        changePrice(fish, 6_600).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("DISH_IN_PROMOTION"));
        changePrice(fish, 6_000).andExpect(status().is2xxSuccessful());
        changePrice(rice, 1_100).andExpect(status().is2xxSuccessful());

        mockMvc.perform(post(path + "/end").header("Authorization", owner)).andExpect(status().isOk());
        changePrice(fish, 6_600).andExpect(status().is2xxSuccessful());
    }

    @Test
    void anOlderClientNeverTurnsADishPromotionIntoOneForTheWholeMenu() throws Exception {
        var path = created(promotion("PERCENTAGE", 1_000, "DISHES", fish));
        var older = promotion("PERCENTAGE", 1_000, "MENU");
        older.remove("selection");
        older.remove("itemIds");

        send(put(path), owner, older).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("PROMOTION_NEEDS_APP"));
        send(put(path), owner, promotion("PERCENTAGE", 1_000, "GROUPS", grills))
            .andExpect(status().isOk()).andExpect(jsonPath("$.itemIds[0]").value(grills.toString()));
        send(put(created(promotion("PERCENTAGE", 1_000, "MENU"))), owner, older).andExpect(status().isOk());
    }

    @Test
    void installedCustomerAppsAreNotToldAboutDishPromotionsAsIfTheyWereForEverything() throws Exception {
        published(promotion("PERCENTAGE", 1_000, "DISHES", fish));
        var quiet = promotion("PERCENTAGE", 1_000, "MENU");
        quiet.put("activeFrom", "15:00");
        quiet.put("activeUntil", "17:00");
        published(quiet);

        mockMvc.perform(get("/api/v1/customer/promotions/active").param("locationId", location.toString()).header("Authorization", customer))
            .andExpect(jsonPath("$", hasSize(0)));
        mockMvc.perform(get("/api/v1/customer/offers").param("locationIds", location.toString()).header("Authorization", customer))
            .andExpect(jsonPath("$[0].promotions", hasSize(0)));
    }
}
