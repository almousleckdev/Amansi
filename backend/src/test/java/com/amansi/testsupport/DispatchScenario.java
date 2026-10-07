package com.amansi.testsupport;

import com.amansi.cartordering.application.OrderReadyForPickup;
import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.PhoneNumber;

import java.time.Instant;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;

public final class DispatchScenario {

    public static final GeoPoint RESTAURANT = GeoPoint.of(12.6392, -8.0029);
    public static final GeoPoint ONE_KM_AWAY = GeoPoint.of(12.6482, -8.0029);
    public static final GeoPoint TWO_KM_AWAY = GeoPoint.of(12.6572, -8.0029);
    public static final GeoPoint THREE_KM_AWAY = GeoPoint.of(12.6662, -8.0029);
    public static final GeoPoint FAR_AWAY = GeoPoint.of(12.9000, -8.0029);
    public static final Money DELIVERY_FEE = Money.of(2000, CurrencyCode.XOF);
    public static final Money DRIVER_FEE = Money.of(150, CurrencyCode.XOF);

    private static final AtomicInteger PHONE_SEQUENCE = new AtomicInteger(1000);

    private final DriverAccountRepository accounts;
    private final StorefrontSeed seed;

    public DispatchScenario(DriverAccountRepository accounts, StorefrontSeed seed) {
        this.accounts = accounts;
        this.seed = seed;
    }

    public UUID approvedDriver() {
        var phone = "+22375" + String.format("%06d", PHONE_SEQUENCE.incrementAndGet());
        var account = DriverAccount.registerViaPhone(PhoneNumber.of(phone), Instant.now());
        account.approve();
        return accounts.save(account).id();
    }

    public UUID pendingDriver() {
        var phone = "+22375" + String.format("%06d", PHONE_SEQUENCE.incrementAndGet());
        return accounts.save(DriverAccount.registerViaPhone(PhoneNumber.of(phone), Instant.now())).id();
    }

    public OrderReadyForPickup readyOrder(UUID customerId, Instant readyAt) {
        var business = seed.business("Le Jardin", "ACTIVE");
        var location = seed.location(business, "Jardin Hamdallaye", RESTAURANT.latitude(), RESTAURANT.longitude(), "OPEN", 5000);
        var reference = "AMS-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();
        var orderId = seed.orderWithTotal(customerId, business, location, reference, "READY_FOR_PICKUP", 6890, readyAt);
        return new OrderReadyForPickup(
            orderId, reference, customerId, business, location, "Le Jardin", "Avenue de l'Indépendance, Bamako",
            "+22370000001", RESTAURANT.latitude(), RESTAURANT.longitude(), 12.6700, -7.9900, "blue gate", "Rue 20",
            "Sebenikoro", "Bamako", "3rd floor", "Call before arriving", "Awa Traore", "+22370000000", 3,
            DELIVERY_FEE, DRIVER_FEE, 4800, readyAt);
    }
}
