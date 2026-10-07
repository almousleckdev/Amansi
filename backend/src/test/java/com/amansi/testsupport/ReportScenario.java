package com.amansi.testsupport;

import java.time.Instant;
import java.util.UUID;

public final class ReportScenario {

    public static final Instant NOON = Instant.parse("2026-09-26T12:00:00Z");

    public final UUID customerOne = UUID.randomUUID();
    public final UUID customerTwo = UUID.randomUUID();
    public final UUID customerThree = UUID.randomUUID();
    public final UUID businessA;
    public final UUID businessB;
    public final UUID locationA;
    public final UUID locationB;
    public final UUID orderOne;
    public final UUID orderTwo;
    public final UUID orderThree;

    public ReportScenario(StorefrontSeed seed) {
        businessA = seed.business("Chez Awa", "ACTIVE");
        businessB = seed.business("Chez Bakary", "ACTIVE");
        locationA = seed.location(businessA, "Awa Hamdallaye", 12.64, -8.0, "OPEN", 5000);
        locationB = seed.location(businessB, "Bakary ACI", 12.64, -8.0, "OPEN", 5000);
        var category = seed.category("Mains", "ACTIVE");
        var productA = seed.product(businessA, category, "Riz gras", 2500, "ACTIVE");
        var productB = seed.product(businessB, category, "Tô", 2500, "ACTIVE");

        orderOne = paid(seed, customerOne, businessA, locationA, productA, "AMS-ONE", "ACCEPTED", "2026-09-24T10:00:00Z", 5000, 2);
        orderTwo = paid(seed, customerOne, businessA, locationA, productA, "AMS-TWO", "PLACED", "2026-09-25T11:00:00Z", 3000, 1);
        orderThree = paid(seed, customerTwo, businessA, locationA, productA, "AMS-THREE", "CANCELLED", "2026-09-25T20:00:00Z", 4000, 1);
        paid(seed, customerThree, businessA, locationA, productA, "AMS-FOUR", "PLACED", "2026-09-26T09:00:00Z", 6000, 3);
        paid(seed, customerTwo, businessA, locationA, productA, "AMS-FIVE", "PLACED", "2026-09-22T10:00:00Z", 2000, 1);
        paid(seed, customerTwo, businessA, locationA, productA, "AMS-SIX", "PLACED", "2026-09-26T11:30:00Z", 1000, 1);
        paid(seed, UUID.randomUUID(), businessB, locationB, productB, "AMS-BAKARY", "PLACED", "2026-09-25T12:00:00Z", 9999, 1);

        var unpaid = seed.orderWithTotal(
            customerThree, businessA, locationA, "AMS-UNPAID", "PENDING_PAYMENT", 7777, NOON.minusSeconds(120));
        seed.orderLine(unpaid, businessA, productA, 1, 7777);

        seed.capturedPayment(orderOne, customerOne, businessA, "CAPTURED", "pi_one", 6550, Instant.parse("2026-09-24T10:00:00Z"), null);
        seed.capturedPayment(orderTwo, customerOne, businessA, "CAPTURED", "pi_two", 4550, Instant.parse("2026-09-25T11:00:00Z"), null);
        seed.capturedPayment(
            orderThree, customerTwo, businessA, "REFUNDED", "pi_three", 5550, Instant.parse("2026-09-25T20:00:00Z"),
            Instant.parse("2026-09-26T01:00:00Z"));
        seed.payment(unpaid, customerThree, businessA, "FAILED", "pi_failed");
    }

    private UUID paid(
            StorefrontSeed seed, UUID customer, UUID business, UUID location, UUID product, String reference,
            String status, String paidAt, long subtotal, int quantity) {
        var name = business.equals(businessA) ? "Chez Awa" : "Chez Bakary";
        var id = seed.paidOrder(customer, business, location, name, reference, status, Instant.parse(paidAt), subtotal, 800, 750);
        seed.orderLine(id, business, product, quantity, subtotal / quantity);
        return id;
    }
}
