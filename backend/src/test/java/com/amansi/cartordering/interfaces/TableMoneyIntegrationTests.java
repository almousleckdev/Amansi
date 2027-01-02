package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.TableOrderTestBase;
import com.amansi.cartordering.application.OrderExpiryService;
import com.amansi.cartordering.application.TableTimeoutService;
import com.amansi.cartordering.domain.PlatformOrderReports;
import com.amansi.paymentscommission.domain.PaymentEventType;
import com.amansi.testsupport.FakePaymentProvider;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class TableMoneyIntegrationTests extends TableOrderTestBase {

    private static final String DAY = "?from=2026-09-26&to=2026-09-26";

    @Autowired
    OrderExpiryService expiry;

    @Autowired
    TableTimeoutService timeout;

    @Autowired
    PlatformOrderReports reports;

    private String statusOf(String visit) throws Exception {
        List<String> statuses = value(read("/api/v1/customer/table-visits/" + visit, client), "$.orders[*].status");
        return statuses.getLast();
    }

    private void refundsRun() {
        reconciler.runOnce();
        reconciler.runOnce();
    }

    @Test
    void anAppOrderReachesTheRestaurantOnlyOncePaid() throws Exception {
        var visit = visitWith("APP", 2);
        var order = lastOrderOf(visit);
        read("/api/v1/vendor/table-orders", owner).andExpect(jsonPath("$", hasSize(0)));
        answer(order, "accept").andExpect(status().isNotFound());

        payInTheApp(order, 5000);

        read("/api/v1/vendor/table-orders", owner).andExpect(jsonPath("$", hasSize(1)))
            .andExpect(jsonPath("$[0].order.payment").value("APP"));
        read("/api/v1/customer/table-visits/" + visit, client)
            .andExpect(jsonPath("$.paid.amountMinorUnits").value(5000))
            .andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(0));
    }

    @Test
    void aRefusedOrderPaidInTheAppIsRefundedInFullExactlyOnce() throws Exception {
        var visit = visitWith("APP", 2);
        var order = lastOrderOf(visit);
        payInTheApp(order, 5000);

        answer(order, "reject").andExpect(status().isOk()).andExpect(jsonPath("$.orders[0].refundable").value(true));
        refundsRun();

        assertThat(provider.refundKeys()).hasSize(1);
    }

    @Test
    void anOrderPaidInTheAppAndLeftWithoutAnswerIsClosedAndRefundedOnce() throws Exception {
        var visit = visitWith("APP", 1);
        var order = lastOrderOf(visit);
        payInTheApp(order, RICE);
        seed.setOrderPaidAt(UUID.fromString(order), NOON.minusSeconds(3600));

        assertThat(timeout.cancelUnanswered()).isEqualTo(1);
        refundsRun();

        assertThat(provider.refundKeys()).hasSize(1);
        assertThat(statusOf(visit)).isEqualTo("CANCELLED");
    }

    @Test
    void aCashOrderLeftWithoutAnswerIsClosedWithoutARefund() throws Exception {
        var visit = visitWith("CASH", 1);
        seed.setOrderPlacedAt(UUID.fromString(lastOrderOf(visit)), NOON.minusSeconds(3600));

        assertThat(timeout.cancelUnanswered()).isEqualTo(1);
        refundsRun();

        assertThat(provider.refundKeys()).isEmpty();
        assertThat(statusOf(visit)).isEqualTo("CANCELLED");
    }

    @Test
    void aPaymentArrivingAfterTheOrderExpiredIsRefundedOnce() throws Exception {
        var visit = visitWith("APP", 1);
        var order = lastOrderOf(visit);
        var reference = startPayment(order);
        seed.setOrderPlacedAt(UUID.fromString(order), NOON.minusSeconds(3600));
        assertThat(expiry.expireUnpaid()).isEqualTo(1);

        paymentArrives(reference, RICE);
        refundsRun();

        assertThat(provider.refundKeys()).hasSize(1);
        read("/api/v1/vendor/table-orders", owner).andExpect(jsonPath("$", hasSize(0)));
    }

    @Test
    void aWebhookRepeatedAfterTheOrderWasServedChangesNothing() throws Exception {
        var visit = visitWith("APP", 1);
        var order = lastOrderOf(visit);
        var reference = startPayment(order);
        paymentArrives(reference, RICE);
        serve(order);

        webhooks.handle(
            FakePaymentProvider.webhook("evt_again", PaymentEventType.PAYMENT_SUCCEEDED, reference, RICE, "XOF"),
            FakePaymentProvider.VALID_SIGNATURE);
        refundsRun();

        assertThat(provider.refundKeys()).isEmpty();
        assertThat(statusOf(visit)).isEqualTo("SERVED");
    }

    @Test
    void cashIsNeverPaidInTheAppOrHandedToStripe() throws Exception {
        var order = lastOrderOf(visitWith("CASH", 1));
        post("/api/v1/customer/orders/" + order + "/payment", client).andExpect(status().is4xxClientError());
        assertThat(provider.createCalls()).isZero();
    }

    @Test
    void cashStaysOutOfEveryBalanceWhileAnAppOrderIsOwedInFull() throws Exception {
        var visit = visitWith("CASH", 4);
        serve(lastOrderOf(visit));
        collect(visit, owner, 10000, UUID.randomUUID()).andExpect(status().isOk());

        assertThat(reports.payoutDetail(business)).isEmpty();
        read("/api/v1/vendor/finance/earnings" + DAY, owner).andExpect(status().isOk())
            .andExpect(content().string(not(containsString("10000"))));
        read("/api/v1/vendor/analytics/sales" + DAY, owner).andExpect(status().isOk())
            .andExpect(jsonPath("$.current.foodSales").value(10000)).andExpect(jsonPath("$.current.orders").value(1));
        read("/api/v1/vendor/finance/transactions" + DAY, owner).andExpect(jsonPath("$.items", hasSize(0)));
        read("/api/v1/vendor/finance/cash" + DAY, owner).andExpect(jsonPath("$.kept").value(10000));

        add(visit, client, riceOrder("APP", 1)).andExpect(status().isCreated());
        var paid = lastOrderOf(visit);
        payInTheApp(paid, RICE);
        serve(paid);

        assertThat(reports.payoutDetail(business).orElseThrow().balance().awaitingPayout()).isEqualTo(RICE);
    }

    @Test
    void cashCountsAsASaleOnceReceivedAndNoLongerOnceCorrected() throws Exception {
        var visit = visitWith("CASH", 4);
        serve(lastOrderOf(visit));
        salesOfTheDayAre(0);

        String collection = value(collect(visit, owner, 10000, UUID.randomUUID()).andExpect(status().isOk()), "$.id");
        salesOfTheDayAre(10000);

        send(MockMvcRequestBuilders.post("/api/v1/vendor/table-visits/" + visit + "/cash/" + collection + "/reverse"),
            owner, "{\"reason\":\"Mauvaise table\"}").andExpect(status().isOk());
        salesOfTheDayAre(0);
    }

    private void salesOfTheDayAre(int amount) throws Exception {
        read("/api/v1/vendor/analytics/sales" + DAY, owner).andExpect(status().isOk())
            .andExpect(jsonPath("$.current.foodSales").value(amount));
    }
}
