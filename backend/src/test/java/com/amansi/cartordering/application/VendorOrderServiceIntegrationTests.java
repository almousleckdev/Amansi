package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.CancelReason;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.VendorOrderSort;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.application.ResolvedVendorStaffActor;
import com.amansi.vendormanagement.application.VendorStaffActorContext;
import com.amansi.vendormanagement.domain.VendorPermission;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;

import java.lang.reflect.Modifier;
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.function.Supplier;

import static com.amansi.vendormanagement.domain.VendorStaffRole.MANAGER;
import static com.amansi.vendormanagement.domain.VendorStaffRole.OWNER;
import static com.amansi.vendormanagement.domain.VendorStaffRole.STAFF;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class VendorOrderServiceIntegrationTests extends PostgresIntegrationTest {

    private static final Instant NOON = Instant.parse("2026-09-26T12:00:00Z");
    private static final Instant PAID_AT = NOON.minusSeconds(60);

    @TestConfiguration
    static class FixedNoon {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(NOON, ZoneOffset.UTC);
        }
    }

    @Autowired
    VendorOrderService service;

    @Autowired
    OrderService customerOrders;

    @Autowired
    CustomerAccountRepository customerAccounts;

    @Autowired
    VendorResponseTimeoutService timeout;

    @Autowired
    VendorResponseWindow window;

    StorefrontSeed seed;
    UUID businessA;
    UUID businessB;
    UUID locationA;
    Map<UUID, UUID> locations;
    Map<UUID, UUID> products;
    Map<UUID, UUID> options;

    @BeforeEach
    void seedRestaurants() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        businessA = seed.business("Chez Awa", "ACTIVE");
        businessB = seed.business("Chez Bakary", "ACTIVE");
        locationA = seed.location(businessA, "Awa Hamdallaye", 12.64, -8.0, "OPEN", 5000);
        var locationB = seed.location(businessB, "Bakary ACI", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(locationA, businessA, "08:00", "22:00");
        seed.hoursEveryDay(locationB, businessB, "08:00", "22:00");
        var category = seed.category("Mains", "ACTIVE");
        var productA = seed.product(businessA, category, "Riz gras", 2500, "ACTIVE");
        var productB = seed.product(businessB, category, "Riz gras", 2500, "ACTIVE");
        var optionA = seed.option(businessA, seed.optionGroup(businessA, productA, "Size", true, 1, 1, 1), "Large", 500, 1);
        var optionB = seed.option(businessB, seed.optionGroup(businessB, productB, "Size", true, 1, 1, 1), "Large", 500, 1);
        locations = Map.of(businessA, locationA, businessB, locationB);
        products = Map.of(businessA, productA, businessB, productB);
        options = Map.of(businessA, optionA, businessB, optionB);
    }

    @AfterEach
    void clearContexts() {
        TenantContext.clear();
        VendorStaffActorContext.clear();
        AuthenticatedActorContext.clear();
    }

    private <T> T asVendor(UUID businessId, VendorStaffRole role, Supplier<T> work) {
        TenantContext.set(TenantId.of(businessId));
        VendorStaffActorContext.set(new ResolvedVendorStaffActor(UUID.randomUUID(), role));
        try {
            return work.get();
        } finally {
            VendorStaffActorContext.clear();
            TenantContext.clear();
        }
    }

    private <T> T asCustomer(UUID customer, Supplier<T> action) {
        AuthenticatedActorContext.set(new AuthenticatedToken(customer, ActorType.CUSTOMER, TokenPurpose.ACCESS));
        try {
            return action.get();
        } finally {
            AuthenticatedActorContext.clear();
        }
    }

    private UUID paidOrder(UUID business, String reference, String status) {
        var id = seed.orderWithTotal(UUID.randomUUID(), business, locations.get(business), reference, "PENDING_PAYMENT", 6890, NOON);
        var line = seed.orderLine(id, business, products.get(business), 2, 3000);
        seed.orderLineOption(line, business, options.get(business));
        seed.markOrderPaid(id, PAID_AT);
        if (!status.equals("PLACED")) {
            seed.setOrderStatus(id, status);
        }
        return id;
    }

    @Test
    void theVendorSeesWhoOrderedWithTheirNameAndPhoto() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22376004444"), NOON);
        account.updateProfile("Awa Traoré", null);
        account.attachAvatar("https://files.example/awa.jpg");
        var customer = customerAccounts.save(account).id();
        var id = seed.orderWithTotal(customer, businessA, locationA, "AMS-FFFFFFFF", "PENDING_PAYMENT", 6890, NOON);
        seed.orderLine(id, businessA, products.get(businessA), 1, 3000);
        seed.markOrderPaid(id, PAID_AT);
        var strangerOrder = paidOrder(businessA, "AMS-GGGGGGGG", "PLACED");

        var known = asVendor(businessA, STAFF, () -> service.get(id));
        var unknown = asVendor(businessA, STAFF, () -> service.get(strangerOrder));

        assertThat(known.customer().name()).isEqualTo("Awa Traoré");
        assertThat(known.customer().avatarUrl()).isEqualTo("https://files.example/awa.jpg");
        assertThat(unknown.customer()).isNull();
    }

    @Test
    void theHappyPathRecordsEachStepAndTheStatuses() {
        var id = paidOrder(businessA, "AMS-AAAAAAAA", "PLACED");

        var accepted = asVendor(businessA, OWNER, () -> service.accept(id, 15));
        var preparing = asVendor(businessA, OWNER, () -> service.startPreparing(id));
        var ready = asVendor(businessA, OWNER, () -> service.markReady(id));

        assertThat(accepted.order().status()).isEqualTo(OrderStatus.ACCEPTED);
        assertThat(preparing.order().status()).isEqualTo(OrderStatus.PREPARING);
        assertThat(ready.order().status()).isEqualTo(OrderStatus.READY_FOR_PICKUP);
        assertThat(ready.order().acceptedAt()).isEqualTo(NOON);
        assertThat(seed.orderStatus(id)).isEqualTo("READY_FOR_PICKUP");
    }

    @Test
    void rejectAndVendorCancelStoreTheReason() {
        var toReject = paidOrder(businessA, "AMS-BBBBBBBB", "PLACED");
        var toCancel = paidOrder(businessA, "AMS-CCCCCCCC", "ACCEPTED");

        var rejected = asVendor(businessA, MANAGER, () -> service.reject(toReject, "  closed early  "));
        var cancelled = asVendor(businessA, STAFF, () -> service.cancel(toCancel, "out of rice"));

        assertThat(rejected.order().status()).isEqualTo(OrderStatus.REJECTED);
        assertThat(rejected.order().statusReason()).isEqualTo("closed early");
        assertThat(cancelled.order().status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(cancelled.order().cancelReason()).isEqualTo(CancelReason.VENDOR_CANCELLED);
        assertThat(cancelled.order().statusReason()).isEqualTo("out of rice");
    }

    @Test
    void invalidTransitionsAreConflictsAndChangeNothing() {
        var placed = paidOrder(businessA, "AMS-DDDDDDDD", "PLACED");
        var preparing = paidOrder(businessA, "AMS-EEEEEEEE", "PREPARING");

        assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.startPreparing(placed))).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.markReady(placed))).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.cancel(placed, "no"))).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.cancel(preparing, "too late"))).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.reject(preparing, "too late"))).isInstanceOf(ConflictException.class);
        assertThat(seed.orderStatus(placed)).isEqualTo("PLACED");
        assertThat(seed.orderStatus(preparing)).isEqualTo("PREPARING");
    }

    @Test
    void blankOrTooLongReasonsAreRefusedBeforeAnythingChanges() {
        var placed = paidOrder(businessA, "AMS-FFFFFFFF", "PLACED");

        assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.reject(placed, "  "))).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.reject(placed, "x".repeat(201)))).isInstanceOf(IllegalArgumentException.class);
        assertThat(seed.orderStatus(placed)).isEqualTo("PLACED");
    }

    @Test
    void anotherBusinessAndAnUnpaidOrderLookExactlyLikeAMissingOne() {
        var foreign = paidOrder(businessB, "AMS-GGGGGGGG", "PLACED");
        var unpaid = seed.orderWithTotal(UUID.randomUUID(), businessA, locationA, "AMS-HHHHHHHH", "PENDING_PAYMENT", 6890, NOON);
        var missing = UUID.randomUUID();

        for (var id : List.of(foreign, unpaid, missing)) {
            assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.get(id)))
                .isInstanceOf(ResourceNotFoundException.class).hasMessage("order not found");
            assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.accept(id, 15))).isInstanceOf(ResourceNotFoundException.class);
            assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.reject(id, "no"))).isInstanceOf(ResourceNotFoundException.class);
            assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.startPreparing(id))).isInstanceOf(ResourceNotFoundException.class);
            assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.markReady(id))).isInstanceOf(ResourceNotFoundException.class);
            assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.cancel(id, "no"))).isInstanceOf(ResourceNotFoundException.class);
        }
        assertThat(seed.orderStatus(foreign)).isEqualTo("PLACED");
        assertThat(seed.orderStatus(unpaid)).isEqualTo("PENDING_PAYMENT");
    }

    @Test
    void theListAndCountsNeverIncludeUnpaidOrdersAndTheFilterRefusesThem() {
        paidOrder(businessA, "AMS-JJJJJJJJ", "PLACED");
        seed.orderWithTotal(UUID.randomUUID(), businessA, locationA, "AMS-KKKKKKKK", "PENDING_PAYMENT", 6890, NOON);

        var page = asVendor(businessA, OWNER, () -> service.list(Set.of(), VendorOrderSort.NEWEST, PageRequest.of(0, 20, 50)));
        var counts = asVendor(businessA, OWNER, () -> service.counts());

        assertThat(page.items()).hasSize(1);
        assertThat(counts).doesNotContainKey(OrderStatus.PENDING_PAYMENT);
        assertThat(counts).containsEntry(OrderStatus.PLACED, 1L).containsEntry(OrderStatus.ACCEPTED, 0L);
        assertThatThrownBy(() -> asVendor(businessA, OWNER, () ->
            service.list(Set.of(OrderStatus.PENDING_PAYMENT), VendorOrderSort.NEWEST, PageRequest.of(0, 20, 50))))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void respondByIsThePaymentTimePlusTheWindowOnlyForPlacedOrders() {
        var placed = paidOrder(businessA, "AMS-LLLLLLLL", "PLACED");
        var accepted = paidOrder(businessA, "AMS-MMMMMMMM", "ACCEPTED");

        var placedDetail = asVendor(businessA, OWNER, () -> service.get(placed));
        var acceptedDetail = asVendor(businessA, OWNER, () -> service.get(accepted));

        assertThat(placedDetail.respondBy()).isEqualTo(PAID_AT.plus(window.duration()));
        assertThat(acceptedDetail.respondBy()).isNull();
    }

    @Test
    void everyRoleCanReadAndAct() {
        for (var role : VendorStaffRole.values()) {
            var id = paidOrder(businessA, "AMS-R" + role.ordinal() + "AAAAAAA", "PLACED");

            var page = asVendor(businessA, role, () -> service.list(Set.of(OrderStatus.PLACED), VendorOrderSort.OLDEST, PageRequest.of(0, 20, 50)));
            var accepted = asVendor(businessA, role, () -> service.accept(id, 15));

            assertThat(page.items()).isNotEmpty();
            assertThat(accepted.order().status()).isEqualTo(OrderStatus.ACCEPTED);
        }
    }

    @Test
    void withoutAnActorTheOperationsAreDenied() {
        var id = paidOrder(businessA, "AMS-NNNNNNNN", "PLACED");
        TenantContext.set(TenantId.of(businessA));
        try {
            assertThatThrownBy(() -> service.get(id)).isInstanceOf(AuthorizationDeniedException.class);
            assertThatThrownBy(() -> service.accept(id, 15)).isInstanceOf(AuthorizationDeniedException.class);
        } finally {
            TenantContext.clear();
        }
    }

    @Test
    void everyPublicOperationDeclaresTheRightPermission() {
        var reads = Set.of("list", "counts", "get");
        var methods = Arrays.stream(VendorOrderService.class.getDeclaredMethods())
            .filter(method -> Modifier.isPublic(method.getModifiers())).toList();

        assertThat(methods).isNotEmpty();
        for (var method : methods) {
            var annotation = method.getAnnotation(RequiresVendorPermission.class);
            assertThat(annotation).as(method.getName()).isNotNull();
            var expected = reads.contains(method.getName()) ? VendorPermission.ORDER_READ : VendorPermission.ORDER_UPDATE;
            assertThat(annotation.value()).as(method.getName()).isEqualTo(expected);
            assertThat(method.isAnnotationPresent(TenantScoped.class)).as(method.getName()).isTrue();
        }
    }

    @Test
    void parallelAcceptsHaveExactlyOneWinner() throws Exception {
        var id = paidOrder(businessA, "AMS-PPPPPPPP", "PLACED");
        var pool = Executors.newFixedThreadPool(8);
        var start = new CountDownLatch(1);
        var futures = new ArrayList<Future<Boolean>>();
        for (int i = 0; i < 8; i++) {
            futures.add(pool.submit(() -> {
                start.await();
                try {
                    asVendor(businessA, OWNER, () -> service.accept(id, 15));
                    return true;
                } catch (ConflictException lost) {
                    return false;
                }
            }));
        }
        start.countDown();

        long winners = 0;
        for (var future : futures) {
            if (future.get(60, TimeUnit.SECONDS)) {
                winners++;
            }
        }
        pool.shutdown();

        assertThat(winners).isEqualTo(1);
        assertThat(seed.orderStatus(id)).isEqualTo("ACCEPTED");
    }

    @Test
    void aRacingVendorAcceptAndCustomerCancelNeverLoseEachOthersChange() throws Exception {
        for (int round = 0; round < 10; round++) {
            var customer = UUID.randomUUID();
            var id = seed.orderWithTotal(customer, businessA, locationA, String.format("AMS-C%07d", round), "PLACED", 6890, NOON);
            seed.markOrderPaid(id, PAID_AT);
            var pool = Executors.newFixedThreadPool(2);
            var start = new CountDownLatch(1);
            Callable<Boolean> accept = () -> {
                start.await();
                try {
                    asVendor(businessA, OWNER, () -> service.accept(id, 15));
                    return true;
                } catch (ConflictException lost) {
                    return false;
                }
            };
            Callable<Boolean> cancel = () -> {
                start.await();
                try {
                    asCustomer(customer, () -> customerOrders.cancel(customer, id, "changed my mind"));
                    return true;
                } catch (ConflictException lost) {
                    return false;
                }
            };
            var accepted = pool.submit(accept);
            var cancelled = pool.submit(cancel);
            start.countDown();
            var acceptWon = accepted.get(30, TimeUnit.SECONDS);
            var cancelWon = cancelled.get(30, TimeUnit.SECONDS);
            pool.shutdown();

            var order = asVendor(businessA, OWNER, () -> service.get(id)).order();
            assertThat(acceptWon || cancelWon).as("at least one winner in round " + round).isTrue();
            assertThat(order.status()).as("status in round " + round)
                .isEqualTo(cancelWon ? OrderStatus.CANCELLED : OrderStatus.ACCEPTED);
            assertThat(order.acceptedAt() != null).as("acceptance kept in round " + round).isEqualTo(acceptWon);
            assertThat(order.cancelledAt() != null).as("cancellation kept in round " + round).isEqualTo(cancelWon);
        }
    }

    @Test
    void aCustomerCanCancelRightAfterTheVendorAccepted() {
        var customer = UUID.randomUUID();
        var id = seed.orderWithTotal(customer, businessA, locationA, "AMS-CAFTER01", "PLACED", 6890, NOON);
        seed.markOrderPaid(id, PAID_AT);

        asVendor(businessA, OWNER, () -> service.accept(id, 15));
        asCustomer(customer, () -> customerOrders.cancel(customer, id, "changed my mind"));

        var order = asVendor(businessA, OWNER, () -> service.get(id)).order();
        assertThat(order.status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(order.acceptedAt()).isEqualTo(NOON);
    }

    @Test
    void aVendorCannotAcceptAnOrderTheCustomerCancelled() {
        var customer = UUID.randomUUID();
        var id = seed.orderWithTotal(customer, businessA, locationA, "AMS-CAFTER02", "PLACED", 6890, NOON);
        seed.markOrderPaid(id, PAID_AT);

        asCustomer(customer, () -> customerOrders.cancel(customer, id, "changed my mind"));

        assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.accept(id, 15)))
            .isInstanceOf(ConflictException.class);
        assertThat(seed.orderStatus(id)).isEqualTo("CANCELLED");
    }

    @Test
    void aVendorAcceptAndTheResponseTimeoutEndWithExactlyOneWinner() throws Exception {
        for (int round = 0; round < 10; round++) {
            var id = seed.orderWithTotal(UUID.randomUUID(), businessA, locationA, String.format("AMS-T%07d", round), "PLACED", 6890, NOON);
            seed.markOrderPaid(id, NOON.minus(window.duration()).minusSeconds(1));
            var pool = Executors.newFixedThreadPool(2);
            var start = new CountDownLatch(1);
            Callable<Boolean> accept = () -> {
                start.await();
                try {
                    asVendor(businessA, OWNER, () -> service.accept(id, 15));
                    return true;
                } catch (ConflictException lost) {
                    return false;
                }
            };
            Callable<Boolean> expire = () -> {
                start.await();
                return timeout.cancelUnanswered() >= 1;
            };
            var accepted = pool.submit(accept);
            var expired = pool.submit(expire);
            start.countDown();
            var acceptWon = accepted.get(30, TimeUnit.SECONDS);
            var expireWon = expired.get(30, TimeUnit.SECONDS);
            pool.shutdown();

            assertThat(acceptWon ^ expireWon).as("exactly one winner in round " + round).isTrue();
            assertThat(seed.orderStatus(id)).isEqualTo(acceptWon ? "ACCEPTED" : "CANCELLED");
        }
    }
}
