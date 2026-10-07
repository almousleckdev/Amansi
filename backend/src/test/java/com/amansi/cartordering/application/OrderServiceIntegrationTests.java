package com.amansi.cartordering.application;

import com.amansi.testsupport.PricingFixture;
import com.amansi.addressesgeo.application.AddressService;
import com.amansi.cartordering.domain.Cart;
import com.amansi.cartordering.domain.DeliveryAddress;
import com.amansi.cartordering.domain.OrderDraft;
import com.amansi.cartordering.domain.OrderLine;
import com.amansi.cartordering.domain.OrderPricing;
import com.amansi.cartordering.domain.OrderReference;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.PricingConfig;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class OrderServiceIntegrationTests extends PostgresIntegrationTest {

    @TestConfiguration
    static class FixedNoon {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(Instant.parse("2026-09-26T12:00:00Z"), ZoneOffset.UTC);
        }
    }

    private static final PricingConfig CONFIG = PricingFixture.defaults();
    private static final double NEAR_LATITUDE = 12.6968;
    private static final double LONGITUDE = -8.0029;
    private static final String RECIPIENT_NAME = "Awa Traore";
    private static final String RECIPIENT_PHONE = "+22370000000";

    @Autowired
    OrderService orders;

    @Autowired
    CartService carts;

    @Autowired
    OrderTransactions transactions;

    @Autowired
    CartTransactions cartTransactions;

    @Autowired
    AddressService addresses;

    StorefrontSeed seed;
    UUID business;
    UUID location;
    UUID category;
    UUID riz;
    UUID regular;
    UUID large;

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, LONGITUDE, "OPEN", 10000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        category = seed.category("Mains", "ACTIVE");
        riz = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        var size = seed.optionGroup(business, riz, "Size", true, 1, 1, 1);
        regular = seed.option(business, size, "Regular", 0, 1);
        large = seed.option(business, size, "Large", 500, 2);
    }

    @AfterEach
    void clearActor() {
        AuthenticatedActorContext.clear();
    }

    private <T> T asCustomer(UUID customer, Supplier<T> action) {
        AuthenticatedActorContext.set(new AuthenticatedToken(customer, ActorType.CUSTOMER, TokenPurpose.ACCESS));
        try {
            return action.get();
        } finally {
            AuthenticatedActorContext.clear();
        }
    }

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    private static DeliveryChoice oneOff(double latitude) {
        return new DeliveryChoice(
            null, latitude, LONGITUDE, "blue gate near Total", "Home", "call on arrival", RECIPIENT_NAME,
            RECIPIENT_PHONE, null, null, null, null);
    }

    private static DeliveryChoice near() {
        return oneOff(NEAR_LATITUDE);
    }

    private void fillCart(UUID customer, UUID option, int quantity) {
        asCustomer(customer, () -> carts.addItem(customer, location, riz, List.of(option), quantity));
    }

    private CheckoutQuote quote(UUID customer, DeliveryChoice choice) {
        return asCustomer(customer, () -> orders.quote(customer, choice));
    }

    private Order place(UUID customer, DeliveryChoice choice, Money expected) {
        return asCustomer(customer, () -> orders.place(customer, choice, expected));
    }

    @Test
    void theQuoteAddsTheFeeAndTheCommissionToTheSubtotal() {
        var customer = UUID.randomUUID();
        fillCart(customer, large, 2);

        var quote = quote(customer, near());

        var expected = OrderPricing.quote(xof(6000), quote.distanceMeters(), CONFIG).orElseThrow();
        assertThat(quote.distanceMeters()).isBetween(6300L, 6500L);
        assertThat(quote.subtotal()).isEqualTo(xof(6000));
        assertThat(quote.deliveryFee()).isEqualTo(expected.deliveryFee());
        assertThat(quote.commission()).isEqualTo(xof(900));
        assertThat(quote.total()).isEqualTo(expected.total());
        assertThat(quote.canOrder()).isTrue();
        assertThat(quote.cannotOrderReason()).isNull();
    }

    @Test
    void aSavedAddressGivesTheSameQuoteAsTheSamePinTypedIn() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        var saved = addresses.create(
            customer, "Home", GeoPoint.of(NEAR_LATITUDE, LONGITUDE), "blue gate near Total", null, RECIPIENT_NAME,
            RECIPIENT_PHONE, null, null, null, null, null);

        var fromSaved = quote(customer, new DeliveryChoice(
            saved.id(), null, null, null, null, null, RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null, null));
        var fromOneOff = quote(customer, near());

        assertThat(fromSaved).isEqualTo(fromOneOff);
    }

    @Test
    void anEmptyCartQuotesZeroAndCannotBeOrdered() {
        var quote = quote(UUID.randomUUID(), near());

        assertThat(quote.subtotal()).isEqualTo(xof(0));
        assertThat(quote.total()).isEqualTo(xof(0));
        assertThat(quote.canOrder()).isFalse();
        assertThat(quote.cannotOrderReason()).isEqualTo("EMPTY_CART");
    }

    @Test
    void anAddressOutsideTheDeliveryRadiusCannotBeOrdered() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);

        var quote = quote(customer, oneOff(13.2));

        assertThat(quote.canOrder()).isFalse();
        assertThat(quote.cannotOrderReason()).isEqualTo("OUTSIDE_DELIVERY_AREA");
        assertThat(quote.deliveryFee()).isEqualTo(xof(0));
    }

    @Test
    void anOrderBelowTheMinimumCannotBePlacedAndTheQuoteSaysSo() {
        var customer = UUID.randomUUID();
        asCustomer(customer, () -> carts.addItem(customer, location, riz, List.of(regular), 1));

        var quote = quote(customer, near());

        assertThat(quote.subtotal()).isEqualTo(xof(2500));
        assertThat(quote.canOrder()).isFalse();
        assertThat(quote.cannotOrderReason()).isEqualTo("BELOW_MINIMUM_ORDER");
        assertThat(quote.minimumOrder()).isEqualTo(xof(5000));
        assertThatThrownBy(() -> place(customer, near(), quote.total()))
            .isInstanceOf(DomainException.class).hasMessageContaining("BELOW_MINIMUM_ORDER");
        assertThat(asCustomer(customer, () -> orders.list(customer, PageRequest.of(0, 20, 50))).items()).isEmpty();
    }

    @Test
    void anOrderExactlyAtTheMinimumCanBePlaced() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);

        var quote = quote(customer, near());
        var order = place(customer, near(), quote.total());

        assertThat(quote.subtotal()).isEqualTo(xof(5000));
        assertThat(quote.canOrder()).isTrue();
        assertThat(order.quote().commission()).isEqualTo(xof(750));
        assertThat(order.quote().total()).isEqualTo(xof(5000).add(order.quote().deliveryFee()).add(xof(750)));
    }

    @Test
    void theRestaurantKeepsTheFullFoodSubtotalAndTheCommissionIsAddedOnTop() {
        var customer = UUID.randomUUID();
        fillCart(customer, large, 2);

        var order = place(customer, near(), quote(customer, near()).total());

        assertThat(order.quote().subtotal()).isEqualTo(xof(6000));
        assertThat(order.quote().commission()).isEqualTo(xof(900));
        assertThat(order.quote().total()).isEqualTo(order.quote().subtotal().add(order.quote().deliveryFee()).add(order.quote().commission()));
    }

    @Test
    void sixteenKilometresOrMoreIsOutsideTheDeliveryAreaEvenForARestaurantWithAWiderRadius() {
        var wide = seed.location(business, "Awa Faladie", 12.6392, LONGITUDE, "OPEN", 50000);
        seed.hoursEveryDay(wide, business, "08:00", "22:00");
        var customer = UUID.randomUUID();
        asCustomer(customer, () -> carts.addItem(customer, wide, riz, List.of(regular), 2));

        var quote = quote(customer, oneOff(12.6392 + 0.1530));

        assertThat(quote.distanceMeters()).isGreaterThanOrEqualTo(16000L);
        assertThat(quote.canOrder()).isFalse();
        assertThat(quote.cannotOrderReason()).isEqualTo("OUTSIDE_DELIVERY_AREA");
        assertThat(quote.deliveryFee()).isEqualTo(xof(0));
        assertThatThrownBy(() -> place(customer, oneOff(12.6392 + 0.1530), quote.total()))
            .isInstanceOf(DomainException.class).hasMessageContaining("OUTSIDE_DELIVERY_AREA");
    }

    @Test
    void justInsideSixteenKilometresIsDeliveredAtTheTopOfTheRamp() {
        var wide = seed.location(business, "Awa Faladie", 12.6392, LONGITUDE, "OPEN", 50000);
        seed.hoursEveryDay(wide, business, "08:00", "22:00");
        var customer = UUID.randomUUID();
        asCustomer(customer, () -> carts.addItem(customer, wide, riz, List.of(regular), 2));

        var quote = quote(customer, oneOff(12.6392 + 0.1400));

        assertThat(quote.distanceMeters()).isBetween(15000L, 15999L);
        assertThat(quote.canOrder()).isTrue();
        assertThat(quote.deliveryFee().amountMinorUnits()).isBetween(1900L, 2000L);
    }

    @Test
    void anUnavailableLineBlocksTheQuote() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        seed.setProductStatus(riz, "INACTIVE");

        var quote = quote(customer, near());

        assertThat(quote.canOrder()).isFalse();
        assertThat(quote.cannotOrderReason()).isEqualTo("UNAVAILABLE_ITEMS");
    }

    @Test
    void anOptionSelectionThatBecameInvalidBlocksTheQuote() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        var spice = seed.optionGroup(business, riz, "Spice", true, 1, 1, 3);
        seed.option(business, spice, "Mild", 0, 1);

        var quote = quote(customer, near());

        assertThat(quote.canOrder()).isFalse();
        assertThat(quote.cannotOrderReason()).isEqualTo("INVALID_OPTIONS");
    }

    @Test
    void aSuspendedBusinessCannotBeOrdered() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        seed.setBusinessStatus(business, "SUSPENDED");

        var quote = quote(customer, near());

        assertThat(quote.canOrder()).isFalse();
        assertThat(quote.cannotOrderReason()).isIn("RESTAURANT_UNAVAILABLE", "BUSINESS_NOT_ACTIVE");
    }

    @Test
    void placingCreatesAPendingPaymentOrderWithTheFullSnapshotAndConvertsTheCart() {
        var customer = UUID.randomUUID();
        fillCart(customer, large, 2);
        var quote = quote(customer, near());

        var order = place(customer, near(), quote.total());

        assertThat(order.status()).isEqualTo(OrderStatus.PENDING_PAYMENT);
        assertThat(OrderReference.isValid(order.reference())).isTrue();
        assertThat(order.customerId()).isEqualTo(customer);
        assertThat(order.businessId()).isEqualTo(business);
        assertThat(order.locationId()).isEqualTo(location);
        assertThat(order.businessDisplayName()).isEqualTo("Chez Awa");
        assertThat(order.locationName()).isEqualTo("Awa Hamdallaye");
        assertThat(order.delivery().landmark()).isEqualTo("blue gate near Total");
        assertThat(order.delivery().label()).isEqualTo("Home");
        assertThat(order.delivery().note()).isEqualTo("call on arrival");
        assertThat(order.quote().total()).isEqualTo(quote.total());
        assertThat(order.quote().subtotal()).isEqualTo(xof(6000));
        assertThat(order.quote().commission()).isEqualTo(xof(900));
        assertThat(order.quote().driverFee()).isEqualTo(xof(0));
        assertThat(order.lines()).hasSize(1);
        var line = order.lines().get(0);
        assertThat(line.productName()).isEqualTo("Riz gras");
        assertThat(line.unitPrice()).isEqualTo(xof(3000));
        assertThat(line.quantity()).isEqualTo(2);
        assertThat(line.options()).extracting(option -> option.optionName()).containsExactly("Large");
        assertThat(line.options().get(0).priceDelta()).isEqualTo(xof(500));
        assertThat(seed.activeCartCount(customer)).isZero();
        assertThat(asCustomer(customer, () -> carts.view(customer)).lines()).isEmpty();
    }

    @Test
    void theOrderUsesTheCurrentPriceNotTheStaleAddTimePrice() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        seed.setProductPrice(riz, 3000);
        var quote = quote(customer, near());

        var order = place(customer, near(), quote.total());

        assertThat(order.lines().get(0).unitPrice()).isEqualTo(xof(3000));
        assertThat(order.quote().subtotal()).isEqualTo(xof(6000));
    }

    @Test
    void aStaleTotalCreatesNothingAndCarriesTheFreshAmounts() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        var quote = quote(customer, near());
        seed.setProductPrice(riz, 3000);

        var thrown = catchThrowableOf(() -> place(customer, near(), quote.total()));

        assertThat(thrown).isInstanceOf(ConflictException.class);
        var conflict = (ConflictException) thrown;
        assertThat(conflict.code()).isEqualTo("TOTAL_CHANGED");
        assertThat(conflict.properties()).containsKeys("subtotal", "deliveryFee", "commission", "total", "currency");
        assertThat(conflict.properties().get("subtotal")).isEqualTo(6000L);
        assertThat(seed.activeCartCount(customer)).isEqualTo(1);
        assertThat(asCustomer(customer, () -> orders.list(customer, PageRequest.of(0, 20, 50))).items()).isEmpty();
    }

    @Test
    void placingWithAnEmptyCartIsRefused() {
        var customer = UUID.randomUUID();

        assertThatThrownBy(() -> place(customer, near(), xof(1000))).isInstanceOf(DomainException.class);
    }

    @Test
    void placingIsRefusedWhenTheRestaurantCannotTakeTheOrder() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        var quote = quote(customer, near());
        seed.setLocationStatus(location, "CLOSED");

        assertThatThrownBy(() -> place(customer, near(), quote.total())).isInstanceOf(DomainException.class);
        assertThat(seed.activeCartCount(customer)).isEqualTo(1);
    }

    @Test
    void placingIsRefusedForAnAddressOutsideTheRadius() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);

        assertThatThrownBy(() -> place(customer, oneOff(13.2), xof(1000))).isInstanceOf(DomainException.class);
        assertThat(seed.activeCartCount(customer)).isEqualTo(1);
    }

    @Test
    void placingIsRefusedWhenALinesOptionSelectionBecameInvalid() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        var quote = quote(customer, near());
        var spice = seed.optionGroup(business, riz, "Spice", true, 1, 1, 3);
        seed.option(business, spice, "Mild", 0, 1);

        assertThatThrownBy(() -> place(customer, near(), quote.total())).isInstanceOf(DomainException.class);
        assertThat(seed.activeCartCount(customer)).isEqualTo(1);
    }

    @Test
    void aForeignOrMissingSavedAddressIsNotFoundAndTheFormsCannotBeMixedOrOmitted() {
        var customer = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        fillCart(customer, regular, 2);
        var foreign = addresses.create(
            stranger, "Elsewhere", GeoPoint.of(NEAR_LATITUDE, LONGITUDE), "green door", null, RECIPIENT_NAME,
            RECIPIENT_PHONE, null, null, null, null, null);

        assertThatThrownBy(() -> quote(customer, new DeliveryChoice(
                foreign.id(), null, null, null, null, null, RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null, null)))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> quote(customer, new DeliveryChoice(
                UUID.randomUUID(), null, null, null, null, null, RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null,
                null)))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> quote(customer, new DeliveryChoice(
                foreign.id(), NEAR_LATITUDE, LONGITUDE, "blue gate", null, null, RECIPIENT_NAME, RECIPIENT_PHONE,
                null, null, null, null)))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> quote(customer, new DeliveryChoice(
                null, null, null, null, null, null, RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null, null)))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> quote(customer, new DeliveryChoice(
                null, NEAR_LATITUDE, null, "blue gate", null, null, RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null,
                null)))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aCartThatChangedWhilePlacingIsAConflictAndLeavesNoOrder() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        var cart = asCustomer(customer, () -> transactionsFindActive(customer));
        var quote = quote(customer, near());
        var draft = draftFor(customer, cart.locationId(), quote);

        var thrown = catchThrowableOf(() -> asCustomer(customer, () ->
            transactions.place(customer, cart.id(), cart.updatedAt().minusSeconds(1), draft)));

        assertThat(thrown).isInstanceOf(ConflictException.class);
        assertThat(((ConflictException) thrown).code()).isEqualTo("CART_CHANGED");
        assertThat(seed.activeCartCount(customer)).isEqualTo(1);
        assertThat(asCustomer(customer, () -> orders.list(customer, PageRequest.of(0, 20, 50))).items()).isEmpty();
    }

    @Test
    void thePlacedOrderNeverChangesWhenTheCatalogOrTheSavedAddressChangesLater() {
        var customer = UUID.randomUUID();
        fillCart(customer, large, 2);
        var saved = addresses.create(
            customer, "Home", GeoPoint.of(NEAR_LATITUDE, LONGITUDE), "blue gate near Total", "call on arrival",
            RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null, null, null);
        var choice = new DeliveryChoice(
            saved.id(), null, null, null, null, null, RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null, null);
        var quote = quote(customer, choice);
        var order = place(customer, choice, quote.total());

        seed.setProductPrice(riz, 9999);
        seed.setProductStatus(riz, "INACTIVE");
        addresses.update(
            customer, saved.id(), "Work", GeoPoint.of(12.9, -8.5), "somewhere else", null, RECIPIENT_NAME,
            RECIPIENT_PHONE, null, null, null, null, null);
        addresses.delete(customer, saved.id());

        var reloaded = asCustomer(customer, () -> orders.get(customer, order.id()));
        assertThat(reloaded.lines().get(0).productName()).isEqualTo("Riz gras");
        assertThat(reloaded.lines().get(0).unitPrice()).isEqualTo(xof(3000));
        assertThat(reloaded.quote()).isEqualTo(order.quote());
        assertThat(reloaded.delivery().landmark()).isEqualTo("blue gate near Total");
        assertThat(reloaded.delivery().label()).isEqualTo("Home");
        assertThat(reloaded.delivery().pin()).isEqualTo(GeoPoint.of(NEAR_LATITUDE, LONGITUDE));
    }

    @Test
    void aPlacedOrderCanBeCancelledOnceAndSomeoneElseCannotCancelIt() {
        var customer = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        fillCart(customer, regular, 2);
        var order = place(customer, near(), quote(customer, near()).total());

        assertThatThrownBy(() -> asCustomer(stranger, () -> orders.cancel(stranger, order.id(), "changed my mind")))
            .isInstanceOf(ResourceNotFoundException.class);
        var cancelled = asCustomer(customer, () -> orders.cancel(customer, order.id(), "changed my mind"));
        assertThat(cancelled.status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(cancelled.cancelledAt()).isNotNull();
        assertThatThrownBy(() -> asCustomer(customer, () -> orders.cancel(customer, order.id(), "changed my mind")))
            .isInstanceOf(ConflictException.class);
        assertThat(asCustomer(customer, () -> orders.get(customer, order.id())).status()).isEqualTo(OrderStatus.CANCELLED);
    }

    @Test
    void ordersAreListedNewestFirstPagedAndOnlyForTheirOwner() {
        var customer = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var references = new ArrayList<String>();
        for (int i = 0; i < 3; i++) {
            fillCart(customer, regular, 2);
            references.add(place(customer, near(), quote(customer, near()).total()).reference());
        }

        var firstPage = asCustomer(customer, () -> orders.list(customer, PageRequest.of(0, 2, 50)));
        var strangersPage = asCustomer(stranger, () -> orders.list(stranger, PageRequest.of(0, 20, 50)));

        assertThat(firstPage.total()).isEqualTo(3);
        assertThat(firstPage.items()).hasSize(2);
        assertThat(strangersPage.items()).isEmpty();
        assertThat(strangersPage.total()).isZero();
        assertThat(references).doesNotHaveDuplicates();
    }

    @Test
    void aMissingOrderAndAForeignOrderAreTheSameNotFound() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        fillCart(owner, regular, 2);
        var order = place(owner, near(), quote(owner, near()).total());

        Throwable missing = catchThrowableOf(() -> asCustomer(stranger, () -> orders.get(stranger, UUID.randomUUID())));
        Throwable foreign = catchThrowableOf(() -> asCustomer(stranger, () -> orders.get(stranger, order.id())));

        assertThat(missing).isInstanceOf(ResourceNotFoundException.class);
        assertThat(foreign).isInstanceOf(ResourceNotFoundException.class);
        assertThat(foreign.getMessage()).isEqualTo(missing.getMessage());
    }

    @Test
    void parallelPlacementsOfTheSameCartCreateExactlyOneOrder() throws Exception {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        var total = quote(customer, near()).total();
        var pool = Executors.newFixedThreadPool(8);
        var start = new CountDownLatch(1);
        var futures = new ArrayList<Future<Boolean>>();
        for (int i = 0; i < 8; i++) {
            futures.add(pool.submit(() -> {
                start.await();
                try {
                    place(customer, near(), total);
                    return true;
                } catch (DomainException | ConflictException refused) {
                    return false;
                }
            }));
        }
        start.countDown();

        long placed = 0;
        for (var future : futures) {
            if (future.get(60, TimeUnit.SECONDS)) {
                placed++;
            }
        }
        pool.shutdown();

        assertThat(placed).isEqualTo(1);
        assertThat(asCustomer(customer, () -> orders.list(customer, PageRequest.of(0, 20, 50))).total()).isEqualTo(1);
        assertThat(seed.activeCartCount(customer)).isZero();
    }

    @Test
    void theServiceRefusesWithoutAnAuthenticatedCustomer() {
        var customer = UUID.randomUUID();

        assertThatThrownBy(() -> orders.list(customer, PageRequest.of(0, 20, 50))).isInstanceOf(IllegalStateException.class);
    }

    private Cart transactionsFindActive(UUID customer) {
        return cartTransactions.findActive(customer).orElseThrow();
    }

    private OrderDraft draftFor(UUID customer, UUID locationId, CheckoutQuote quote) {
        var line = OrderLine.of(riz, "Riz gras", xof(2500), 1, List.of());
        return new OrderDraft(
            customer, business, locationId, "Chez Awa", "Awa Hamdallaye",
            new DeliveryAddress(GeoPoint.of(NEAR_LATITUDE, LONGITUDE), "blue gate", null, null),
            OrderPricing.quote(xof(2500), quote.distanceMeters(), CONFIG).orElseThrow(), List.of(line));
    }

    private static Throwable catchThrowableOf(Runnable action) {
        try {
            action.run();
        } catch (RuntimeException e) {
            return e;
        }
        throw new AssertionError("expected an exception");
    }

    private com.amansi.addressesgeo.domain.Address savedAddress(UUID customer, String note) {
        return addresses.create(
            customer, "Home", GeoPoint.of(NEAR_LATITUDE, LONGITUDE), "blue gate near Total", note, RECIPIENT_NAME,
            RECIPIENT_PHONE, null, null, null, null, null);
    }

    private static DeliveryChoice savedChoice(UUID addressId, String orderNote) {
        return new DeliveryChoice(
            addressId, null, null, null, null, orderNote, RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null, null);
    }

    @Test
    void aNoteOnTheOrderReplacesTheNoteOfTheSavedAddress() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        var saved = savedAddress(customer, "Sonner deux fois");
        var total = quote(customer, savedChoice(saved.id(), null)).total();

        var order = place(customer, savedChoice(saved.id(), "Laisser à la porte"), total);

        assertThat(order.delivery().note()).isEqualTo("Laisser à la porte");
    }

    @Test
    void withoutANoteOnTheOrderTheNoteOfTheSavedAddressIsUsed() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        var saved = savedAddress(customer, "Sonner deux fois");
        var total = quote(customer, savedChoice(saved.id(), null)).total();

        var order = place(customer, savedChoice(saved.id(), null), total);

        assertThat(order.delivery().note()).isEqualTo("Sonner deux fois");
    }

    @Test
    void anOrderNoteDoesNotChangeTheSavedAddress() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        var saved = savedAddress(customer, "Sonner deux fois");
        var total = quote(customer, savedChoice(saved.id(), null)).total();

        place(customer, savedChoice(saved.id(), "Laisser à la porte"), total);

        assertThat(addresses.get(customer, saved.id()).deliveryNote()).isEqualTo("Sonner deux fois");
    }

    @Test
    void aSavedAddressStillCannotBeMixedWithAPinOrOtherAddressFields() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        var saved = savedAddress(customer, null);

        assertThatThrownBy(() -> quote(customer, new DeliveryChoice(
                saved.id(), null, null, null, null, "note", RECIPIENT_NAME, RECIPIENT_PHONE, "rue 1", null, null, null)))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void theOrderKeepsTheDishPictureAndTheLogoWhateverHappensToTheCatalogLater() {
        seed.image(business, riz, "https://img.test/riz.png", 0);
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 2);
        var order = place(customer, near(), quote(customer, near()).total());

        seed.image(business, riz, "https://img.test/other.png", 0);
        var reloaded = asCustomer(customer, () -> orders.get(customer, order.id()));

        assertThat(reloaded.lines().get(0).imageUrl()).isEqualTo("https://img.test/riz.png");
        assertThat(reloaded.businessLogoUrl()).isEqualTo("https://img.test/logo.png");
    }
}
