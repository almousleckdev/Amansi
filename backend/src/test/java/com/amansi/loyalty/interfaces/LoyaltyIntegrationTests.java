package com.amansi.loyalty.interfaces;

import com.amansi.cartordering.TableOrderTestBase;
import com.amansi.cartordering.application.CartService;
import com.amansi.cartordering.application.CheckoutQuote;
import com.amansi.cartordering.application.DeliveryChoice;
import com.amansi.cartordering.application.OrderDeliveryService;
import com.amansi.cartordering.application.OrderPaymentService;
import com.amansi.cartordering.application.OrderService;
import com.amansi.cartordering.domain.Order;
import com.amansi.customeridentity.application.CustomerAccountDeleted;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.loyalty.application.LoyaltyFollowUpService;
import com.amansi.loyalty.application.LoyaltyVisitService;
import com.amansi.loyalty.domain.CountedVisit;
import com.amansi.loyalty.domain.VisitKind;
import com.amansi.platform.api.ConflictException;
import org.awaitility.Awaitility;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Duration;
import java.util.List;
import java.util.Objects;
import java.util.UUID;
import java.util.concurrent.Executors;
import java.util.stream.IntStream;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class LoyaltyIntegrationTests extends TableOrderTestBase {

    private static final String OWN = "/api/v1/customer/loyalty";
    private static final String PROGRAMME = "/api/v1/vendor/loyalty";

    @Autowired
    LoyaltyVisitService visits;

    @Autowired
    LoyaltyFollowUpService followUp;

    @Autowired
    OrderService orders;

    @Autowired
    CartService carts;

    @Autowired
    OrderPaymentService orderPayments;

    @Autowired
    OrderDeliveryService deliveries;

    @Autowired
    ApplicationEventPublisher events;

    @Autowired
    TransactionTemplate transaction;

    UUID chicken;

    @BeforeEach
    void startTheCard() throws Exception {
        chicken = seed.product(business, seed.category("Grillades", "ACTIVE"), "Poulet", 4_000, "ACTIVE");
        programme(true, 5, 2_500, rice).andExpect(status().isOk());
    }

    @AfterEach
    void clearActor() {
        AuthenticatedActorContext.clear();
    }

    private ResultActions programme(boolean active, int needed, long minimum, UUID dish) throws Exception {
        return programme(owner, active, needed, minimum, dish);
    }

    private ResultActions programme(String token, boolean active, int needed, long minimum, UUID dish) throws Exception {
        return send(MockMvcRequestBuilders.put(PROGRAMME), token,
            "{\"active\":%b,\"visitsNeeded\":%d,\"minimumMinorUnits\":%d,\"productId\":\"%s\"}"
                .formatted(active, needed, minimum, dish));
    }

    private CountedVisit delivery(UUID orderId, long paid, int day) {
        return new CountedVisit(
            VisitKind.DELIVERY, orderId, business, customer, location, "Chez Awa", paid, NOON.plus(Duration.ofDays(day)));
    }

    private void visitOn(int day) {
        visits.record(delivery(UUID.randomUUID(), 3_000, day));
    }

    private void visitsOn(int firstDay, int lastDay) {
        IntStream.rangeClosed(firstDay, lastDay).forEach(this::visitOn);
    }

    private void winAGift() {
        visitsOn(-5, -1);
    }

    private ResultActions own() throws Exception {
        return read(OWN, client);
    }

    private void hasVisits(int count) throws Exception {
        own().andExpect(jsonPath("$.cards[0].visits").value(count));
    }

    private <T> T asCustomer(Supplier<T> action) {
        AuthenticatedActorContext.set(new AuthenticatedToken(customer, ActorType.CUSTOMER, TokenPurpose.ACCESS));
        try {
            return action.get();
        } finally {
            AuthenticatedActorContext.clear();
        }
    }

    private static DeliveryChoice near() {
        return new DeliveryChoice(
            null, 12.6492, -8.0029, "portail bleu", "Maison", null, "Awa Traore", "+22370000000", null, null, null, null);
    }

    private CheckoutQuote quoteFor(UUID dish, int quantity) {
        asCustomer(() -> carts.addItem(customer, location, dish, List.of(), quantity));
        return quote();
    }

    private CheckoutQuote quote() {
        return asCustomer(() -> orders.quote(customer, near(), List.of()));
    }

    private Order place(CheckoutQuote quote) {
        return asCustomer(() -> orders.place(customer, near(), List.of(), quote.total(), null));
    }

    private String giftState() {
        return Objects.requireNonNull(quote().gift()).state();
    }

    @Test
    void theRestaurantChoosesItsCardAndOnlyManagersChangeIt() throws Exception {
        read(PROGRAMME, owner).andExpect(jsonPath("$.programme.dishName").value("Riz gras"))
            .andExpect(jsonPath("$.programme.visitsNeeded").value(5)).andExpect(jsonPath("$.openCards").value(0));
        programme(staffToken("STAFF"), false, 5, 2_500, rice).andExpect(status().isForbidden());
        programme(true, 4, 2_500, rice).andExpect(status().isBadRequest());
        seed.setProductStatus(chicken, "INACTIVE");
        programme(true, 5, 2_500, chicken).andExpect(jsonPath("$.code").value("GIFT_DISH_NOT_ON_SALE"));
        var rival = seed.business("Chez Bakary", "ACTIVE");
        var foreign = seed.product(rival, seed.category("Autres", "ACTIVE"), "Tiep", RICE, "ACTIVE");
        programme(true, 5, 2_500, foreign).andExpect(status().isNotFound());
        read(PROGRAMME, token(seed.staffAccount(rival, "OWNER"), ActorType.VENDOR_STAFF))
            .andExpect(jsonPath("$.programme").doesNotExist());
    }

    @Test
    void oneVisitADayFromTheMinimumAmountFillsTheCard() throws Exception {
        visits.record(delivery(UUID.randomUUID(), 2_499, 0));
        own().andExpect(jsonPath("$.cards", hasSize(0)));

        var order = UUID.randomUUID();
        visits.record(delivery(order, 2_500, 0));
        visits.record(delivery(order, 2_500, 0));
        visits.record(delivery(order, 2_500, 1));
        visits.record(delivery(UUID.randomUUID(), 9_000, 0));
        hasVisits(1);

        visitOn(1);
        own().andExpect(jsonPath("$.cards[0].visits").value(2)).andExpect(jsonPath("$.cards[0].visitsNeeded").value(5))
            .andExpect(jsonPath("$.cards[0].businessName").value("Chez Awa"))
            .andExpect(jsonPath("$.cards[0].dishName").value("Riz gras"))
            .andExpect(jsonPath("$.cards[0].minimumMinorUnits").value(2_500));
        read(OWN, clientToken(seed.customer("Moussa Keita"))).andExpect(jsonPath("$.cards", hasSize(0)));
    }

    @Test
    void twoEventsAtOnceGiveOneStamp() throws Exception {
        try (var threads = Executors.newFixedThreadPool(2)) {
            var order = UUID.randomUUID();
            threads.invokeAll(List.of(
                Executors.callable(() -> visits.record(delivery(order, 3_000, 0))),
                Executors.callable(() -> visits.record(delivery(UUID.randomUUID(), 3_000, 0)))));
        }
        hasVisits(1);
    }

    @Test
    void aFullCardGivesAGiftForSixtyDaysAndTheNextVisitStartsANewCard() throws Exception {
        winAGift();
        own().andExpect(jsonPath("$.cards", hasSize(0))).andExpect(jsonPath("$.gifts", hasSize(1)))
            .andExpect(jsonPath("$.gifts[0].expiresAt").value(NOON.plus(Duration.ofDays(59)).toString()));
        visitOn(0);
        hasVisits(1);
        read(PROGRAMME, owner).andExpect(jsonPath("$.openCards").value(1)).andExpect(jsonPath("$.giftsGiven").value(0));

        clock.advance(Duration.ofDays(51));
        followUp.followUp();
        customerIsTold(client, "LOYALTY_GIFT_ENDS_SOON", 0);
        clock.advance(Duration.ofDays(2));
        client = clientToken(customer);
        followUp.followUp();
        followUp.followUp();
        customerIsTold(client, "LOYALTY_GIFT_ENDS_SOON", 1);

        clock.advance(Duration.ofDays(7));
        client = clientToken(customer);
        own().andExpect(jsonPath("$.gifts", hasSize(0)));
    }

    @Test
    void theCustomerIsToldWhenTheCardIsFull() {
        transaction.executeWithoutResult(status -> winAGift());
        customerIsTold(client, "LOYALTY_GIFT_WON", 1);
    }

    @Test
    void aDeliveredOrderStampsTheFoodReallyPaid() throws Exception {
        var order = place(quoteFor(rice, 2));
        orderPayments.markPaid(order.id());
        seed.setOrderStatus(order.id(), "READY_FOR_PICKUP");
        deliveries.markDelivered(order.id());

        Awaitility.await().atMost(Duration.ofSeconds(10)).untilAsserted(() -> hasVisits(1));
        visits.takeBack(order.id());
        own().andExpect(jsonPath("$.cards", hasSize(0)));
    }

    @Test
    void eachPersonAtTheTableIsStampedForTheirOwnPaidDishes() throws Exception {
        var visit = visitWith("CASH", 1);
        serve(lastOrderOf(visit));
        own().andExpect(jsonPath("$.cards", hasSize(0)));
        collect(visit, owner, RICE, UUID.randomUUID()).andExpect(status().isOk());
        post("/api/v1/vendor/table-visits/" + visit + "/free", owner).andExpect(status().isOk());

        Awaitility.await().atMost(Duration.ofSeconds(10)).untilAsserted(() -> hasVisits(1));
    }

    @Test
    void theGiftDishIsFreeInOneOrderAndComesBackWhenItIsCancelled() throws Exception {
        winAGift();
        assertThat(quoteFor(chicken, 2).gift().state()).isEqualTo("DISH_NOT_ORDERED");
        var quote = quoteFor(rice, 1);
        assertThat(quote.discounts()).singleElement().satisfies(discount -> {
            assertThat(discount.source()).isEqualTo("LOYALTY");
            assertThat(discount.label()).isEqualTo("Riz gras");
            assertThat(discount.amount().amountMinorUnits()).isEqualTo(RICE);
        });
        var order = place(quote);
        own().andExpect(jsonPath("$.gifts", hasSize(0)));
        assertThat(order.discounts()).singleElement()
            .satisfies(discount -> assertThat(discount.vendorFunded().amountMinorUnits()).isEqualTo(RICE));
        assertThat(quoteFor(rice, 2).gift()).isNull();

        asCustomer(() -> orders.cancel(customer, order.id(), "trop long"));
        Awaitility.await().atMost(Duration.ofSeconds(10)).untilAsserted(() -> own().andExpect(jsonPath("$.gifts", hasSize(1))));
        assertThat(giftState()).isEqualTo("USED");
    }

    @Test
    void oneGiftIsNeverUsedInTwoPlaces() throws Exception {
        winAGift();
        quoteFor(chicken, 1);
        var quote = quoteFor(rice, 1);
        var visit = visitWith("CASH", 1);
        var gift = LoyaltyIntegrationTests.<String>value(
            read("/api/v1/vendor/table-visits/" + visit, owner)
                .andExpect(jsonPath("$.gifts", hasSize(1))).andExpect(jsonPath("$.gifts[0].dishName").value("Riz gras")),
            "$.gifts[0].id");
        var give = "/api/v1/vendor/table-visits/" + visit + "/gifts/" + gift + "/give";
        assertThat(atTheSameTime(2, index -> {
            try {
                return post(give, owner);
            } catch (Exception failure) {
                throw new IllegalStateException(failure);
            }
        })).contains(200).doesNotContainSequence(200, 200);
        read("/api/v1/vendor/table-visits/" + visit, owner).andExpect(jsonPath("$.gifts", hasSize(0)))
            .andExpect(jsonPath("$.orders[0].total.amountMinorUnits").value(RICE));
        read(PROGRAMME, owner).andExpect(jsonPath("$.giftsGiven").value(1));

        assertThatThrownBy(() -> place(quote)).isInstanceOf(ConflictException.class);
        assertThat(quote().gift()).isNull();
    }

    @Test
    void aRefundTakesTheStampBackAndTheGiftOnlyIfItIsUnused() throws Exception {
        var last = UUID.randomUUID();
        visitsOn(-5, -2);
        visits.record(delivery(last, 3_000, -1));
        visits.takeBack(last);
        own().andExpect(jsonPath("$.gifts", hasSize(0))).andExpect(jsonPath("$.cards[0].visits").value(4));

        var again = UUID.randomUUID();
        visits.record(delivery(again, 3_000, 0));
        visitOn(1);
        visitOn(2);
        visits.takeBack(again);
        own().andExpect(jsonPath("$.gifts", hasSize(1))).andExpect(jsonPath("$.cards[0].visits").value(1));
    }

    @Test
    void aRefundAfterTheGiftWasUsedAsksNothing() throws Exception {
        var last = UUID.randomUUID();
        visitsOn(-5, -2);
        visits.record(delivery(last, 3_000, -1));
        quoteFor(chicken, 1);
        place(quoteFor(rice, 1));
        visits.takeBack(last);
        own().andExpect(jsonPath("$.cards", hasSize(0))).andExpect(jsonPath("$.gifts", hasSize(0)));
        visitOn(1);
        hasVisits(1);
    }

    @Test
    void aStartedCardKeepsItsRulesWhenTheCardChangesOrStops() throws Exception {
        visitOn(-4);
        programme(true, 10, 2_500, chicken).andExpect(status().isOk());
        own().andExpect(jsonPath("$.cards[0].visitsNeeded").value(5)).andExpect(jsonPath("$.cards[0].dishName").value("Riz gras"));
        programme(false, 10, 2_500, chicken).andExpect(status().isOk()).andExpect(jsonPath("$.programme.stoppedAt").exists());
        visitsOn(-3, 0);
        own().andExpect(jsonPath("$.gifts", hasSize(1))).andExpect(jsonPath("$.cards", hasSize(0)));
        visitOn(1);
        own().andExpect(jsonPath("$.cards", hasSize(0)));
    }

    @Test
    void aCardLeftNinetyDaysAfterTheStopIsRemoved() throws Exception {
        visitOn(-1);
        programme(false, 5, 2_500, rice).andExpect(status().isOk());
        clock.advance(Duration.ofDays(91));
        client = clientToken(customer);
        own().andExpect(jsonPath("$.cards", hasSize(0)));
        followUp.followUp();
        read(PROGRAMME, staffToken("MANAGER")).andExpect(jsonPath("$.openCards").value(0));
    }

    @Test
    void thePromisedDishIsReplacedBeforeItLeavesTheMenu() throws Exception {
        winAGift();
        visitOn(0);
        var withdraw = "/api/v1/vendor/catalog/products/" + rice + "/deactivate";
        post(withdraw, owner).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("DISH_IS_A_GIFT"));
        var water = seed.product(business, seed.category("Boissons", "ACTIVE"), "Eau", 500, "ACTIVE");
        replace(rice, water).andExpect(jsonPath("$.code").value("GIFT_DISH_CHEAPER"));
        replace(rice, chicken).andExpect(status().isOk()).andExpect(jsonPath("$.programme.dishName").value("Poulet"));
        own().andExpect(jsonPath("$.gifts[0].dishName").value("Poulet")).andExpect(jsonPath("$.cards[0].dishName").value("Poulet"));
        post(withdraw, owner).andExpect(status().is2xxSuccessful());
    }

    private ResultActions replace(UUID dish, UUID replacement) throws Exception {
        return send(MockMvcRequestBuilders.post(PROGRAMME + "/dish-replacement"), owner,
            "{\"productId\":\"%s\",\"replacementId\":\"%s\"}".formatted(dish, replacement));
    }

    @Test
    void aDeletedAccountLeavesNoCard() throws Exception {
        winAGift();
        visitOn(0);
        transaction.executeWithoutResult(status -> events.publishEvent(new CustomerAccountDeleted(customer, null)));
        Awaitility.await().atMost(Duration.ofSeconds(10)).untilAsserted(() -> own()
            .andExpect(jsonPath("$.cards", hasSize(0))).andExpect(jsonPath("$.gifts", hasSize(0))));
        read(PROGRAMME, owner).andExpect(jsonPath("$.openCards").value(0));
    }
}
