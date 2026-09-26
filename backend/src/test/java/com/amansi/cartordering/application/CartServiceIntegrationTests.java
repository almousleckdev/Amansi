package com.amansi.cartordering.application;

import com.amansi.cartordering.application.CartView.LineView;
import com.amansi.cartordering.domain.Cart;
import com.amansi.cartordering.domain.CartRepository;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.TimeUnit;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class CartServiceIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
    }

    @TestConfiguration
    static class FixedNoon {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(Instant.parse("2026-09-25T12:00:00Z"), ZoneOffset.UTC);
        }
    }

    static final List<String> observedIsolations = new CopyOnWriteArrayList<>();

    @TestConfiguration
    static class IsolationRecording {

        @Bean
        @Primary
        CartRepository recordingCartRepository(@Qualifier("cartRepositoryImpl") CartRepository delegate, JdbcTemplate jdbc) {
            return new CartRepository() {
                @Override
                public Optional<Cart> findActiveByCustomerId(UUID customerId) {
                    observedIsolations.add(jdbc.queryForObject("show transaction_isolation", String.class));
                    return delegate.findActiveByCustomerId(customerId);
                }

                @Override
                public void save(Cart cart) {
                    delegate.save(cart);
                }

                @Override
                public void lockCartsOf(UUID customerId) {
                    delegate.lockCartsOf(customerId);
                }
            };
        }
    }

    @Autowired
    CartService service;

    StorefrontSeed seed;
    UUID business;
    UUID location;
    UUID category;
    UUID riz;
    UUID regular;
    UUID large;
    UUID egg;

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        observedIsolations.clear();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        category = seed.category("Mains", "ACTIVE");
        riz = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        var size = seed.optionGroup(business, riz, "Size", true, 1, 1, 1);
        regular = seed.option(business, size, "Regular", 0, 1);
        large = seed.option(business, size, "Large", 500, 2);
        var extras = seed.optionGroup(business, riz, "Extras", false, 0, 2, 2);
        egg = seed.option(business, extras, "Egg", 200, 1);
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

    private CartView add(UUID customer, UUID product, List<UUID> options, int quantity) {
        return asCustomer(customer, () -> service.addItem(customer, location, product, options, quantity));
    }

    private CartView view(UUID customer) {
        return asCustomer(customer, () -> service.view(customer));
    }

    @Test
    void addingTheFirstItemCreatesTheCartForThatLocation() {
        var customer = UUID.randomUUID();

        var cart = add(customer, riz, List.of(regular), 1);

        assertThat(cart.location().id()).isEqualTo(location);
        assertThat(cart.location().name()).isEqualTo("Awa Hamdallaye");
        assertThat(cart.location().businessDisplayName()).isEqualTo("Chez Awa");
        assertThat(cart.lines()).hasSize(1);
        var line = cart.lines().get(0);
        assertThat(line.productName()).isEqualTo("Riz gras");
        assertThat(line.quantity()).isEqualTo(1);
        assertThat(line.unitPrice()).isEqualTo(xof(2500));
        assertThat(line.currentUnitPrice()).isEqualTo(xof(2500));
        assertThat(line.priceChanged()).isFalse();
        assertThat(line.lineTotal()).isEqualTo(xof(2500));
        assertThat(line.available()).isTrue();
        assertThat(cart.subtotal()).isEqualTo(xof(2500));
        assertThat(cart.canOrder()).isTrue();
        assertThat(cart.cannotOrderReason()).isNull();
        assertThat(seed.activeCartCount(customer)).isEqualTo(1);
    }

    @Test
    void optionsAddTheirPriceDeltasToTheUnitPrice() {
        var customer = UUID.randomUUID();

        var cart = add(customer, riz, List.of(large, egg), 2);

        var line = cart.lines().get(0);
        assertThat(line.unitPrice()).isEqualTo(xof(3200));
        assertThat(line.lineTotal()).isEqualTo(xof(6400));
        assertThat(line.options()).extracting(CartView.OptionView::name).containsExactlyInAnyOrder("Large", "Egg");
        assertThat(cart.subtotal()).isEqualTo(xof(6400));
    }

    @Test
    void theSameProductAndOptionsMergeIntoOneLine() {
        var customer = UUID.randomUUID();
        add(customer, riz, List.of(regular), 1);

        var cart = add(customer, riz, List.of(regular), 2);

        assertThat(cart.lines()).hasSize(1);
        assertThat(cart.lines().get(0).quantity()).isEqualTo(3);
    }

    @Test
    void differentOptionsAreSeparateLines() {
        var customer = UUID.randomUUID();
        add(customer, riz, List.of(regular), 1);

        var cart = add(customer, riz, List.of(large), 1);

        assertThat(cart.lines()).hasSize(2);
        assertThat(cart.subtotal()).isEqualTo(xof(5500));
    }

    @Test
    void aMergedQuantityAboveTheLimitIsRejectedAndLeavesTheCartUnchanged() {
        var customer = UUID.randomUUID();
        add(customer, riz, List.of(regular), 15);

        assertThatThrownBy(() -> add(customer, riz, List.of(regular), 6)).isInstanceOf(IllegalArgumentException.class);

        assertThat(view(customer).lines().get(0).quantity()).isEqualTo(15);
    }

    @Test
    void aCartHoldsAtMostThirtyLines() {
        var customer = UUID.randomUUID();
        for (int i = 0; i < 30; i++) {
            var product = seed.product(business, category, "Dish " + i, 1000 + i, "ACTIVE");
            add(customer, product, List.of(), 1);
        }
        var thirtyFirst = seed.product(business, category, "One too many", 999, "ACTIVE");

        assertThatThrownBy(() -> add(customer, thirtyFirst, List.of(), 1)).isInstanceOf(ConflictException.class);
        assertThat(view(customer).lines()).hasSize(30);
    }

    @Test
    void addingFromAnotherLocationIsAConflictAndLeavesTheCartUnchanged() {
        var customer = UUID.randomUUID();
        add(customer, riz, List.of(regular), 1);
        var otherBusiness = seed.business("Chez Bakary", "ACTIVE");
        var otherLocation = seed.location(otherBusiness, "Bakary ACI", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(otherLocation, otherBusiness, "08:00", "22:00");
        var otherProduct = seed.product(otherBusiness, category, "Poulet", 3000, "ACTIVE");

        assertThatThrownBy(() -> asCustomer(customer, () -> service.addItem(customer, otherLocation, otherProduct, List.of(), 1)))
            .isInstanceOf(ConflictException.class);

        var cart = view(customer);
        assertThat(cart.location().id()).isEqualTo(location);
        assertThat(cart.lines()).hasSize(1);
    }

    @Test
    void aClosedRestaurantRefusesAdds() {
        var customer = UUID.randomUUID();
        seed.setLocationStatus(location, "CLOSED");

        assertThatThrownBy(() -> add(customer, riz, List.of(regular), 1)).isInstanceOf(DomainException.class);
        assertThat(seed.activeCartCount(customer)).isZero();
    }

    @Test
    void aRestaurantOutsideItsOpeningHoursRefusesAdds() {
        var customer = UUID.randomUUID();
        var lateBusiness = seed.business("Chez Late", "ACTIVE");
        var lateLocation = seed.location(lateBusiness, "Late shift", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(lateLocation, lateBusiness, "13:00", "22:00");
        var product = seed.product(lateBusiness, category, "Soup", 1000, "ACTIVE");

        assertThatThrownBy(() -> asCustomer(customer, () -> service.addItem(customer, lateLocation, product, List.of(), 1)))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void anUnknownLocationAnInactiveProductAndAnotherBusinessesProductAreNotFound() {
        var customer = UUID.randomUUID();
        var inactive = seed.product(business, category, "Sold out", 1000, "INACTIVE");
        var otherBusiness = seed.business("Chez Bakary", "ACTIVE");
        var foreignProduct = seed.product(otherBusiness, category, "Poulet", 3000, "ACTIVE");

        assertThatThrownBy(() -> asCustomer(customer, () -> service.addItem(customer, UUID.randomUUID(), riz, List.of(), 1)))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> add(customer, inactive, List.of(), 1)).isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> add(customer, foreignProduct, List.of(), 1)).isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> add(customer, UUID.randomUUID(), List.of(), 1)).isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void optionRulesAreEnforced() {
        var customer = UUID.randomUUID();

        assertThatThrownBy(() -> add(customer, riz, List.of(), 1)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> add(customer, riz, List.of(regular, large), 1)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> add(customer, riz, List.of(regular, UUID.randomUUID()), 1)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> add(customer, riz, List.of(regular, regular), 1)).isInstanceOf(IllegalArgumentException.class);
        assertThat(seed.activeCartCount(customer)).isZero();
    }

    @Test
    void changingTheQuantityUpdatesTheLineAndRejectsInvalidValues() {
        var customer = UUID.randomUUID();
        var lineId = add(customer, riz, List.of(regular), 1).lines().get(0).id();

        var cart = asCustomer(customer, () -> service.changeQuantity(customer, lineId, 7));

        assertThat(cart.lines().get(0).quantity()).isEqualTo(7);
        assertThat(cart.subtotal()).isEqualTo(xof(17500));
        assertThatThrownBy(() -> asCustomer(customer, () -> service.changeQuantity(customer, lineId, 0)))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> asCustomer(customer, () -> service.changeQuantity(customer, lineId, 21)))
            .isInstanceOf(IllegalArgumentException.class);
        assertThat(view(customer).lines().get(0).quantity()).isEqualTo(7);
    }

    @Test
    void removingALineKeepsTheCartAndRemovingTheLastOneAbandonsIt() {
        var customer = UUID.randomUUID();
        add(customer, riz, List.of(regular), 1);
        var both = add(customer, riz, List.of(large), 1);
        var first = both.lines().get(0).id();
        var second = both.lines().get(1).id();

        var afterFirst = asCustomer(customer, () -> service.removeLine(customer, first));
        assertThat(afterFirst.lines()).hasSize(1);

        var afterSecond = asCustomer(customer, () -> service.removeLine(customer, second));
        assertThat(afterSecond.lines()).isEmpty();
        assertThat(afterSecond.canOrder()).isFalse();
        assertThat(seed.activeCartCount(customer)).isZero();

        var fresh = add(customer, riz, List.of(regular), 1);
        assertThat(fresh.lines()).hasSize(1);
        assertThat(seed.activeCartCount(customer)).isEqualTo(1);
    }

    @Test
    void clearingTheCartAbandonsItAndAFreshOneCanStart() {
        var customer = UUID.randomUUID();
        add(customer, riz, List.of(regular), 2);

        asCustomer(customer, () -> {
            service.clear(customer);
            return null;
        });

        assertThat(view(customer).lines()).isEmpty();
        assertThat(seed.activeCartCount(customer)).isZero();
        assertThat(add(customer, riz, List.of(regular), 1).lines()).hasSize(1);
    }

    @Test
    void clearingWhenThereIsNoCartIsHarmless() {
        var customer = UUID.randomUUID();

        asCustomer(customer, () -> {
            service.clear(customer);
            return null;
        });

        assertThat(view(customer).lines()).isEmpty();
    }

    @Test
    void anEmptyCartViewHasNoLinesAndCannotBeOrdered() {
        var cart = view(UUID.randomUUID());

        assertThat(cart.location()).isNull();
        assertThat(cart.lines()).isEmpty();
        assertThat(cart.subtotal()).isEqualTo(xof(0));
        assertThat(cart.canOrder()).isFalse();
        assertThat(cart.cannotOrderReason()).isEqualTo("EMPTY_CART");
    }

    @Test
    void aPriceChangeIsFlaggedAndTheSubtotalUsesTheCurrentPrice() {
        var customer = UUID.randomUUID();
        add(customer, riz, List.of(large), 2);
        seed.setProductPrice(riz, 3000);

        var line = view(customer).lines().get(0);
        var cart = view(customer);

        assertThat(line.unitPrice()).isEqualTo(xof(3000));
        assertThat(line.currentUnitPrice()).isEqualTo(xof(3500));
        assertThat(line.priceChanged()).isTrue();
        assertThat(line.lineTotal()).isEqualTo(xof(7000));
        assertThat(cart.subtotal()).isEqualTo(xof(7000));
        assertThat(cart.canOrder()).isTrue();
    }

    @Test
    void anInactiveProductMakesTheLineUnavailableAndBlocksOrdering() {
        var customer = UUID.randomUUID();
        var other = seed.product(business, category, "Attieke", 1500, "ACTIVE");
        add(customer, riz, List.of(regular), 1);
        add(customer, other, List.of(), 2);
        seed.setProductStatus(riz, "INACTIVE");

        var cart = view(customer);

        var unavailable = cart.lines().stream().filter(line -> !line.available()).findFirst().orElseThrow();
        assertThat(unavailable.currentUnitPrice()).isNull();
        assertThat(unavailable.lineTotal()).isNull();
        assertThat(unavailable.priceChanged()).isFalse();
        assertThat(cart.subtotal()).isEqualTo(xof(3000));
        assertThat(cart.canOrder()).isFalse();
        assertThat(cart.cannotOrderReason()).isEqualTo("UNAVAILABLE_ITEMS");
    }

    @Test
    void anOptionSelectionThatBecameInvalidCannotBeOrdered() {
        var customer = UUID.randomUUID();
        add(customer, riz, List.of(regular), 1);
        var spice = seed.optionGroup(business, riz, "Spice", true, 1, 1, 3);
        seed.option(business, spice, "Mild", 0, 1);

        var cart = view(customer);

        assertThat(cart.canOrder()).isFalse();
        assertThat(cart.cannotOrderReason()).isEqualTo("INVALID_OPTIONS");
    }

    @Test
    void aRestaurantThatClosesLaterKeepsTheCartButCannotBeOrdered() {
        var customer = UUID.randomUUID();
        add(customer, riz, List.of(regular), 1);
        seed.setLocationStatus(location, "CLOSED");

        var cart = view(customer);

        assertThat(cart.lines()).hasSize(1);
        assertThat(cart.lines().get(0).available()).isTrue();
        assertThat(cart.subtotal()).isEqualTo(xof(2500));
        assertThat(cart.canOrder()).isFalse();
        assertThat(cart.cannotOrderReason()).isEqualTo("LOCATION_CLOSED");
    }

    @Test
    void aSuspendedBusinessKeepsTheCartButItCannotBeOrdered() {
        var customer = UUID.randomUUID();
        add(customer, riz, List.of(regular), 1);
        seed.setBusinessStatus(business, "SUSPENDED");

        var cart = view(customer);

        assertThat(cart.location()).isNull();
        assertThat(cart.lines()).hasSize(1);
        assertThat(cart.lines().get(0).available()).isFalse();
        assertThat(cart.subtotal()).isEqualTo(xof(0));
        assertThat(cart.canOrder()).isFalse();
        assertThat(cart.cannotOrderReason()).isEqualTo("RESTAURANT_UNAVAILABLE");
    }

    @Test
    void anotherCustomerNeverSeesOrChangesTheCart() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var lineId = add(owner, riz, List.of(regular), 1).lines().get(0).id();

        assertThat(view(stranger).lines()).isEmpty();
        assertThatThrownBy(() -> asCustomer(stranger, () -> service.changeQuantity(stranger, lineId, 5)))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> asCustomer(stranger, () -> service.removeLine(stranger, lineId)))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThat(view(owner).lines().get(0).quantity()).isEqualTo(1);
    }

    @Test
    void aMissingLineAndAForeignLineAreTheSameNotFound() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        add(stranger, riz, List.of(regular), 1);
        var foreignLine = view(stranger).lines().get(0).id();
        add(owner, riz, List.of(regular), 1);

        Throwable missing = catchOf(() -> asCustomer(owner, () -> service.changeQuantity(owner, UUID.randomUUID(), 2)));
        Throwable foreign = catchOf(() -> asCustomer(owner, () -> service.changeQuantity(owner, foreignLine, 2)));

        assertThat(missing).isInstanceOf(ResourceNotFoundException.class);
        assertThat(foreign).isInstanceOf(ResourceNotFoundException.class);
        assertThat(foreign.getMessage()).isEqualTo(missing.getMessage());
    }

    private static Throwable catchOf(Runnable action) {
        try {
            action.run();
        } catch (RuntimeException e) {
            return e;
        }
        throw new AssertionError("expected an exception");
    }

    @Test
    void theServiceRefusesWithoutAnAuthenticatedCustomer() {
        var customer = UUID.randomUUID();

        assertThatThrownBy(() -> service.view(customer)).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void parallelAddsOfTheSameItemLeaveOneActiveCartWithTheSummedQuantity() throws Exception {
        var customer = UUID.randomUUID();
        var pool = Executors.newFixedThreadPool(10);
        var start = new CountDownLatch(1);
        var futures = new ArrayList<Future<CartView>>();
        for (int i = 0; i < 10; i++) {
            futures.add(pool.submit(() -> {
                start.await();
                return add(customer, riz, List.of(regular), 1);
            }));
        }
        start.countDown();
        for (var future : futures) {
            future.get(60, TimeUnit.SECONDS);
        }
        pool.shutdown();

        assertThat(seed.activeCartCount(customer)).isEqualTo(1);
        var lines = view(customer).lines();
        assertThat(lines).hasSize(1);
        assertThat(lines.stream().mapToInt(LineView::quantity).sum()).isEqualTo(10);
    }

    @Test
    void viewingTheCartReadsOneSnapshotAtRepeatableRead() {
        var customer = UUID.randomUUID();
        add(customer, riz, List.of(regular), 1);
        observedIsolations.clear();

        view(customer);

        assertThat(observedIsolations).containsExactly("repeatable read");
    }

    @Test
    void writesKeepTheDefaultIsolation() {
        var customer = UUID.randomUUID();
        var lineId = add(customer, riz, List.of(regular), 1).lines().get(0).id();
        observedIsolations.clear();

        asCustomer(customer, () -> service.changeQuantity(customer, lineId, 2));

        assertThat(observedIsolations).first().isEqualTo("read committed");
    }
}
