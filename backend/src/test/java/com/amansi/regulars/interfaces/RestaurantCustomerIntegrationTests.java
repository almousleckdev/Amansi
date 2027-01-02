package com.amansi.regulars.interfaces;

import com.amansi.cartordering.TableOrderTestBase;
import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.loyalty.application.LoyaltyVisitService;
import com.amansi.loyalty.domain.CountedVisit;
import com.amansi.loyalty.domain.VisitKind;
import org.awaitility.Awaitility;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import java.time.Duration;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class RestaurantCustomerIntegrationTests extends TableOrderTestBase {

    private static final String CUSTOMERS = "/api/v1/vendor/customers";

    @Autowired
    CustomerProfileService profiles;

    @Autowired
    LoyaltyVisitService loyalty;

    private UUID deliveredTo(UUID customerId, UUID restaurant, UUID address, int daysAgo) {
        var order = seed.order(
            customerId, restaurant, address, "AMS-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase(Locale.ROOT),
            "READY_FOR_PICKUP");
        seed.delivered(order, NOON.minus(Duration.ofDays(daysAgo)));
        return order;
    }

    private UUID deliveredTo(UUID customerId, int daysAgo) {
        return deliveredTo(customerId, business, location, daysAgo);
    }

    private ResultActions list(boolean regularsOnly) throws Exception {
        return read(CUSTOMERS + "?regularsOnly=" + regularsOnly, owner);
    }

    @Test
    void aRegularCameThreeTimesInNinetyDaysAndOnlyTheFirstNameIsShown() throws Exception {
        List.of(1, 20, 89).forEach(days -> deliveredTo(customer, days));
        var rare = seed.customer("Moussa Keita");
        List.of(2, 91, 200).forEach(days -> deliveredTo(rare, days));
        deliveredTo(seed.customer("Fanta Coulibaly"), 366);

        list(true).andExpect(jsonPath("$.total").value(1)).andExpect(jsonPath("$.items[0].firstName").value("Awa"))
            .andExpect(jsonPath("$.items[0].visits").value(3))
            .andExpect(jsonPath("$.items[0].lastVisitAt").value(NOON.minus(Duration.ofDays(1)).toString()))
            .andExpect(content().string(not(containsString("Traore"))))
            .andExpect(content().string(not(containsString("phone"))));
        list(false).andExpect(jsonPath("$.total").value(2));
    }

    @Test
    void deliveriesAndPaidTablesCountWithTheFavouriteDishAndMissedBookings() throws Exception {
        var order = deliveredTo(customer, 3);
        seed.orderLine(order, business, rice, 2, RICE);
        seed.orderLine(order, business, seed.product(business, seed.category("Jus", "ACTIVE"), "Bissap", 500, "ACTIVE"), 1, 500);
        var visit = visitWith("CASH", 1);
        serve(lastOrderOf(visit));
        seed.pastVisit(customer, business, location, NOON.minus(Duration.ofDays(9)), "NO_SHOW");
        read(CUSTOMERS + "/" + customer, owner).andExpect(jsonPath("$.tableVisits").value(0));
        collect(visit, owner, RICE, UUID.randomUUID()).andExpect(status().isOk());

        read(CUSTOMERS + "/" + customer, owner).andExpect(jsonPath("$.deliveries").value(1))
            .andExpect(jsonPath("$.tableVisits").value(1)).andExpect(jsonPath("$.favouriteDish").value("Riz gras"))
            .andExpect(jsonPath("$.missedBookings").value(1)).andExpect(jsonPath("$.card").doesNotExist())
            .andExpect(content().string(not(containsString("Traore"))));
    }

    @Test
    void theCardAndTheReadyGiftAreShown() throws Exception {
        send(MockMvcRequestBuilders.put("/api/v1/vendor/loyalty"), owner,
            "{\"active\":true,\"visitsNeeded\":5,\"minimumMinorUnits\":0,\"productId\":\"%s\"}".formatted(rice))
            .andExpect(status().isOk());
        for (var day = 1; day <= 6; day++) {
            loyalty.record(new CountedVisit(
                VisitKind.DELIVERY, deliveredTo(customer, day), business, customer, location, "Chez Awa", 3_000,
                NOON.minus(Duration.ofDays(day))));
        }
        list(true).andExpect(jsonPath("$.items[0].giftReady").value(true));
        read(CUSTOMERS + "/" + customer, owner).andExpect(jsonPath("$.card.visits").value(1))
            .andExpect(jsonPath("$.card.visitsNeeded").value(5)).andExpect(jsonPath("$.giftReady").value(true));
    }

    @Test
    void employeesAndOtherRestaurantsDoNotReadTheList() throws Exception {
        deliveredTo(customer, 1);
        read(CUSTOMERS, staffToken("STAFF")).andExpect(status().isForbidden());
        read(CUSTOMERS + "/" + customer, staffToken("STAFF")).andExpect(status().isForbidden());
        read(CUSTOMERS, staffToken("MANAGER")).andExpect(status().isOk());

        var rival = seed.business("Chez Bakary", "ACTIVE");
        var theirs = token(seed.staffAccount(rival, "OWNER"), ActorType.VENDOR_STAFF);
        read(CUSTOMERS + "?regularsOnly=false", theirs).andExpect(jsonPath("$.items", hasSize(0)));
        read(CUSTOMERS + "/" + customer, theirs).andExpect(status().isNotFound());
        read(CUSTOMERS, client).andExpect(status().isUnauthorized());
    }

    @Test
    void aDeletedAccountLeavesTheList() throws Exception {
        List.of(1, 2, 3).forEach(days -> deliveredTo(customer, days));
        profiles.deleteAccount(customer, null);

        list(true).andExpect(jsonPath("$.items", hasSize(0)));
        read(CUSTOMERS + "/" + customer, owner).andExpect(status().isNotFound());
        Awaitility.await().atMost(Duration.ofSeconds(10)).untilAsserted(() -> list(true).andExpect(jsonPath("$.total").value(0)));
    }
}
