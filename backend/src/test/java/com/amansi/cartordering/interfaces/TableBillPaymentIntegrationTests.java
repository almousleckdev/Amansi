package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.TableOrderTestBase;
import com.amansi.cartordering.application.TableTimeoutService;
import com.amansi.cartordering.domain.PlatformOrderReports;
import com.amansi.paymentscommission.domain.CancelResult;
import com.amansi.paymentscommission.domain.PaymentEventType;
import com.amansi.paymentscommission.domain.ProviderPaymentState;
import com.amansi.paymentscommission.domain.ProviderPaymentStateStatus;
import com.amansi.testsupport.FakePaymentProvider;
import org.awaitility.Awaitility;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import java.time.Duration;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.everyItem;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.notNullValue;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class TableBillPaymentIntegrationTests extends TableOrderTestBase {

    private static final String DAY = "?from=2026-09-26&to=2026-09-26";
    private static final String CUSTOMER_VISITS = "/api/v1/customer/table-visits/";
    private static final String VENDOR_VISITS = "/api/v1/vendor/table-visits/";

    @Autowired
    TableTimeoutService timeout;

    @Autowired
    PlatformOrderReports reports;

    private String servedVisit() throws Exception {
        var visit = visitWith("CASH", 1);
        serve(lastOrderOf(visit));
        add(visit, client, riceOrder("CASH", 2)).andExpect(status().isCreated());
        serve(lastOrderOf(visit));
        return visit;
    }

    private ResultActions payBill(String visit, String token, long expected) throws Exception {
        return send(MockMvcRequestBuilders.post(CUSTOMER_VISITS + visit + "/payment"), token,
            "{\"expectedTotal\":{\"amountMinorUnits\":%d,\"currency\":\"XOF\"}}".formatted(expected));
    }

    private ResultActions stopPaying(String visit) throws Exception {
        return post(CUSTOMER_VISITS + visit + "/payment/cancel", client);
    }

    private ResultActions askToPayInCash(String visit) throws Exception {
        return post(CUSTOMER_VISITS + visit + "/cash-request", client);
    }

    private String openBill(String visit, long expected) throws Exception {
        return value(payBill(visit, client, expected).andExpect(status().isOk()), "$.openPayment.id");
    }

    private ResultActions seenByTheCustomer(String visit) throws Exception {
        return read(CUSTOMER_VISITS + visit, client);
    }

    private void refundsRun() {
        reconciler.runOnce();
        reconciler.runOnce();
    }

    @Test
    void everythingDueIsPaidOnceInTheAppThenTheTableIsFreed() throws Exception {
        var visit = servedVisit();
        seenByTheCustomer(visit).andExpect(jsonPath("$.canPay").value(true));
        var bill = openBill(visit, 7500);
        seenByTheCustomer(visit)
            .andExpect(jsonPath("$.openPayment.amount.amountMinorUnits").value(7500))
            .andExpect(jsonPath("$.openPayment.deadline").value("2026-09-26T12:15:02Z"))
            .andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(7500));

        payInTheApp(bill, 7500);

        seenByTheCustomer(visit)
            .andExpect(jsonPath("$.paid.amountMinorUnits").value(7500))
            .andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(0))
            .andExpect(jsonPath("$.orders[*].payment", everyItem(is("APP"))))
            .andExpect(jsonPath("$.openPayment").value(nullValue()))
            .andExpect(jsonPath("$.canPay").value(false));
        assertThat(provider.createCalls()).isEqualTo(1);
        post(VENDOR_VISITS + visit + "/free", owner).andExpect(status().isOk())
            .andExpect(jsonPath("$.outcome").value("SETTLED"));
    }

    @Test
    void theRestaurantIsOwedThePaidBillOnceAndNoCashIsCounted() throws Exception {
        var visit = servedVisit();
        var bill = openBill(visit, 7500);
        var reference = startPayment(bill);
        paymentArrives(reference, 7500);
        webhooks.handle(
            FakePaymentProvider.webhook("evt_again", PaymentEventType.PAYMENT_SUCCEEDED, reference, 7500, "XOF"),
            FakePaymentProvider.VALID_SIGNATURE);
        refundsRun();

        assertThat(provider.refundKeys()).isEmpty();
        assertThat(reports.payoutDetail(business).orElseThrow().balance().awaitingPayout()).isEqualTo(7500);
        read("/api/v1/vendor/finance/cash" + DAY, owner).andExpect(jsonPath("$.kept").value(0));
        read("/api/v1/vendor/finance/transactions" + DAY, owner).andExpect(jsonPath("$.items", hasSize(1)))
            .andExpect(jsonPath("$.items[0].charged").value(7500))
            .andExpect(jsonPath("$.items[0].restaurantShare").value(7500))
            .andExpect(jsonPath("$.items[0].orderReference").value(notNullValue()));
    }

    @Test
    void startingTwiceIsTheSamePaymentEvenAtTheSameTime() throws Exception {
        var visit = servedVisit();
        var answers = atTheSameTime(2, index -> {
            try {
                return payBill(visit, client, 7500);
            } catch (Exception failure) {
                throw new IllegalStateException(failure);
            }
        });
        assertThat(answers).containsExactly(200, 200);

        var bill = openBill(visit, 7500);
        assertThat(openBill(visit, 7500)).isEqualTo(bill);
    }

    @Test
    void aBillIsPaidOnlyWhenEverythingAcceptedIsServedAndTheTotalIsTheOneShown() throws Exception {
        var visit = servedVisit();
        add(visit, client, riceOrder("CASH", 1)).andExpect(status().isCreated());
        payBill(visit, client, 1).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("TOTAL_CHANGED"))
            .andExpect(jsonPath("$.total").value(7500));
        answer(lastOrderOf(visit), "accept").andExpect(status().isOk());

        seenByTheCustomer(visit).andExpect(jsonPath("$.canPay").value(false));
        payBill(visit, client, 10000).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TABLE_ORDER_IN_PROGRESS"));
        askToPayInCash(visit).andExpect(jsonPath("$.code").value("TABLE_ORDER_IN_PROGRESS"));
    }

    @Test
    void nothingDueCannotBePaid() throws Exception {
        var visit = servedVisit();
        collect(visit, owner, 7500, UUID.randomUUID()).andExpect(status().isOk());
        payBill(visit, client, 7500).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TABLE_NOTHING_DUE"));
        askToPayInCash(visit).andExpect(jsonPath("$.code").value("TABLE_NOTHING_DUE"));
    }

    @Test
    void cashStopsAnAppPaymentAndALatePaymentIsRefundedInFull() throws Exception {
        var visit = servedVisit();
        var reference = startPayment(openBill(visit, 7500));

        collect(visit, owner, 7500, UUID.randomUUID()).andExpect(status().isOk());
        assertThat(provider.cancelledReferences()).contains(reference);
        seenByTheCustomer(visit).andExpect(jsonPath("$.openPayment").value(nullValue()))
            .andExpect(jsonPath("$.orders[*].payment", everyItem(is("CASH"))));

        paymentArrives(reference, 7500);
        refundsRun();
        assertThat(provider.refundKeys()).hasSize(1);
        assertThat(reports.payoutDetail(business)).isEmpty();
        read("/api/v1/vendor/finance/cash" + DAY, owner).andExpect(jsonPath("$.kept").value(7500));
    }

    @Test
    void cashIsRefusedWhenTheAppPaymentHasAlreadySucceeded() throws Exception {
        var visit = servedVisit();
        var reference = startPayment(openBill(visit, 7500));
        provider.cancelResult(CancelResult.ALREADY_SUCCEEDED);
        provider.providerSays(reference, new ProviderPaymentState(ProviderPaymentStateStatus.SUCCEEDED, 7500, "XOF"));

        collect(visit, owner, 7500, UUID.randomUUID()).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("CASH_DUE_CHANGED")).andExpect(jsonPath("$.due").value(0));
        read(VENDOR_VISITS + visit, owner).andExpect(jsonPath("$.cash", hasSize(0)))
            .andExpect(jsonPath("$.paid.amountMinorUnits").value(7500));
    }

    @Test
    void cashIsStillRecordedWhenTheProviderCannotBeReached() throws Exception {
        var visit = servedVisit();
        var reference = startPayment(openBill(visit, 7500));
        provider.failCancels(true);

        collect(visit, owner, 7500, UUID.randomUUID()).andExpect(status().isOk());
        paymentArrives(reference, 7500);
        refundsRun();
        assertThat(provider.refundKeys()).hasSize(1);
    }

    @Test
    void cashAndTheAppPaymentArrivingTogetherHaveOneWinner() throws Exception {
        var visit = servedVisit();
        var reference = startPayment(openBill(visit, 7500));

        atTheSameTime(2, index -> {
            try {
                if (index == 0) {
                    return collect(visit, owner, 7500, UUID.randomUUID());
                }
                paymentArrives(reference, 7500);
                return seenByTheCustomer(visit);
            } catch (Exception failure) {
                throw new IllegalStateException(failure);
            }
        });
        refundsRun();

        int cash = ((List<?>) value(read(VENDOR_VISITS + visit, owner), "$.cash")).size();
        assertThat(provider.refundKeys()).hasSize(cash);
        seenByTheCustomer(visit).andExpect(jsonPath("$.paid.amountMinorUnits").value(7500))
            .andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(0));
    }

    @Test
    void theCustomerStopsPayingAndTheAmountIsDueAgain() throws Exception {
        var visit = servedVisit();
        var first = openBill(visit, 7500);
        var reference = startPayment(first);

        stopPaying(visit).andExpect(status().isOk()).andExpect(jsonPath("$.openPayment").value(nullValue()))
            .andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(7500));
        stopPaying(visit).andExpect(status().isOk());
        assertThat(provider.cancelledReferences()).contains(reference);

        var second = openBill(visit, 7500);
        assertThat(second).isNotEqualTo(first);
        payInTheApp(second, 7500);
        seenByTheCustomer(visit).andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(0));
    }

    @Test
    void anAbandonedPaymentClosesAfterFifteenMinutesAndALatePaymentIsRefunded() throws Exception {
        var visit = servedVisit();
        var reference = startPayment(openBill(visit, 7500));
        assertThat(timeout.closeAbandonedPayments()).isZero();
        clock.advance(Duration.ofMinutes(16));

        assertThat(timeout.closeAbandonedPayments()).isEqualTo(1);
        seenByTheCustomer(visit).andExpect(jsonPath("$.openPayment").value(nullValue()))
            .andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(7500));
        paymentArrives(reference, 7500);
        refundsRun();
        assertThat(provider.refundKeys()).hasSize(1);
    }

    @Test
    void dishesAddedDuringThePaymentStayDueAndANewBillReplacesTheOldOne() throws Exception {
        var visit = servedVisit();
        var first = openBill(visit, 7500);
        var reference = startPayment(first);
        add(visit, client, riceOrder("CASH", 1)).andExpect(status().isCreated());
        serve(lastOrderOf(visit));

        var second = openBill(visit, 10000);
        assertThat(second).isNotEqualTo(first);
        assertThat(provider.cancelledReferences()).contains(reference);
        payInTheApp(second, 10000);
        seenByTheCustomer(visit).andExpect(jsonPath("$.paid.amountMinorUnits").value(10000));
    }

    @Test
    void onlyTheOrdersOfTheBillAreMarkedPaid() throws Exception {
        var visit = servedVisit();
        var reference = startPayment(openBill(visit, 7500));
        add(visit, client, riceOrder("CASH", 1)).andExpect(status().isCreated());
        serve(lastOrderOf(visit));

        paymentArrives(reference, 7500);

        seenByTheCustomer(visit).andExpect(jsonPath("$.paid.amountMinorUnits").value(7500))
            .andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(2500));
    }

    @Test
    void theTableIsNeitherFreedNorClosedAsUnpaidDuringAPayment() throws Exception {
        var visit = servedVisit();
        openBill(visit, 7500);
        post(VENDOR_VISITS + visit + "/free", owner).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TABLE_PAYMENT_IN_PROGRESS"));
        send(MockMvcRequestBuilders.post(VENDOR_VISITS + visit + "/left-unpaid"), owner, "{\"reason\":\"Parti\"}")
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("TABLE_PAYMENT_IN_PROGRESS"));
        read(VENDOR_VISITS + visit, owner).andExpect(jsonPath("$.payingInApp").value(true));
    }

    @Test
    void aBillCanBePaidAfterTheRestaurantHasClosed() throws Exception {
        var visit = servedVisit();
        clock.advance(Duration.ofHours(11));
        client = clientToken(customer);
        payInTheApp(openBill(visit, 7500), 7500);
        seenByTheCustomer(visit).andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(0));
    }

    @Test
    void someoneElseCanNeitherSeeNorPayNorStopABill() throws Exception {
        var visit = servedVisit();
        var bill = openBill(visit, 7500);
        var stranger = clientToken(seed.customer("Moussa Keita"));
        payBill(visit, stranger, 7500).andExpect(status().isNotFound());
        post(CUSTOMER_VISITS + visit + "/payment/cancel", stranger).andExpect(status().isNotFound());
        post(CUSTOMER_VISITS + visit + "/cash-request", stranger).andExpect(status().isNotFound());
        post("/api/v1/customer/orders/" + bill + "/payment", stranger).andExpect(status().isNotFound());
        payBill(visit, owner, 7500).andExpect(status().isUnauthorized());
    }

    @Test
    void askingToPayInCashTellsTheRestaurantOnceAndNeverMarksAnythingPaid() throws Exception {
        var visit = servedVisit();
        askToPayInCash(visit).andExpect(status().isOk()).andExpect(jsonPath("$.cashAskedAt").value(notNullValue()))
            .andExpect(jsonPath("$.dueInCash.amountMinorUnits").value(7500))
            .andExpect(jsonPath("$.paid.amountMinorUnits").value(0));
        askToPayInCash(visit).andExpect(status().isOk());

        read(VENDOR_VISITS + visit, owner).andExpect(jsonPath("$.cashAskedAt").value(notNullValue()));
        restaurantIsTold("TABLE_CASH_ASKED", 1);
        add(visit, client, riceOrder("CASH", 1)).andExpect(jsonPath("$.cashAskedAt").value(nullValue()));
    }

    @Test
    void askingForCashStopsTheAppPaymentAndPayingInTheAppIsStillPossibleAfterwards() throws Exception {
        var visit = servedVisit();
        var reference = startPayment(openBill(visit, 7500));
        askToPayInCash(visit).andExpect(status().isOk()).andExpect(jsonPath("$.openPayment").value(nullValue()));
        assertThat(provider.cancelledReferences()).contains(reference);

        payInTheApp(openBill(visit, 7500), 7500);
        restaurantIsTold("TABLE_BILL_PAID", 1);
        read("/api/v1/vendor/notifications", owner).andExpect(content().string(containsString(visit)));
    }

    @Test
    void theRefundOfALatePaymentNamesTheVisit() throws Exception {
        var visit = servedVisit();
        var reference = startPayment(openBill(visit, 7500));
        stopPaying(visit);
        paymentArrives(reference, 7500);
        refundsRun();
        Awaitility.await().atMost(Duration.ofSeconds(10)).untilAsserted(() ->
            read("/api/v1/customer/notifications", client)
                .andExpect(jsonPath("$.items[*].type", hasItem("ORDER_REFUNDED")))
                .andExpect(content().string(containsString(visit))));
    }

    private void restaurantIsTold(String type, int times) {
        Awaitility.await().atMost(Duration.ofSeconds(10)).untilAsserted(() ->
            read("/api/v1/vendor/notifications", owner)
                .andExpect(jsonPath("$.items[?(@.type == '" + type + "')]", hasSize(times))));
    }
}
