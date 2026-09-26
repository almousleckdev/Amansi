package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.Cart;
import com.amansi.cartordering.domain.CartLine;
import com.amansi.cartordering.domain.CartRepository;
import com.amansi.cartordering.domain.CartStatus;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScopedTransactionAspect;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.CustomerScopedRunner;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.BadSqlGrammarException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
@Import(CustomerScopedRunner.class)
class CartRepositoryIntegrationTests {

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
        registry.add("spring.datasource.hikari.maximum-pool-size", () -> "1");
    }

    private static final Instant NOON = Instant.parse("2026-09-25T12:00:00Z");

    @Autowired
    CartRepository repository;

    @Autowired
    CustomerScopedRunner runner;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    PlatformTransactionManager transactionManager;

    @Autowired
    TenantScopedTransactionAspect tenantAspect;

    StorefrontSeed seed;
    UUID businessA;
    UUID businessB;
    UUID locationA;
    UUID locationB;

    @BeforeEach
    void seedRestaurants() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        businessA = seed.business("Chez Awa", "ACTIVE");
        businessB = seed.business("Chez Bakary", "ACTIVE");
        locationA = seed.location(businessA, "Awa Hamdallaye", 12.64, -8.0, "OPEN", 5000);
        locationB = seed.location(businessB, "Bakary ACI", 12.64, -8.0, "OPEN", 5000);
    }

    @AfterEach
    void clearContexts() {
        AuthenticatedActorContext.clear();
        TenantContext.clear();
    }

    private <T> T asCustomer(UUID customer, Supplier<T> work) {
        AuthenticatedActorContext.set(new AuthenticatedToken(customer, ActorType.CUSTOMER, TokenPurpose.ACCESS));
        try {
            return runner.run(work);
        } finally {
            AuthenticatedActorContext.clear();
        }
    }

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    private Cart cartWithOneLine(UUID customer, UUID business, UUID location) {
        var line = CartLine.reconstitute(UUID.randomUUID(), UUID.randomUUID(), Set.of(UUID.randomUUID(), UUID.randomUUID()), 2, xof(3200), NOON, NOON);
        return Cart.reconstitute(UUID.randomUUID(), customer, business, location, CartStatus.ACTIVE, new ArrayList<>(List.of(line)), NOON, NOON);
    }

    private long countAsPlainApp(String table) {
        return new TransactionTemplate(transactionManager).execute(status ->
            jdbc.queryForObject("select count(*) from " + table, Long.class));
    }

    @Test
    void aSavedCartRoundTripsWithItsLinesAndOptions() {
        var customer = UUID.randomUUID();
        var cart = cartWithOneLine(customer, businessA, locationA);

        asCustomer(customer, () -> {
            repository.save(cart);
            return null;
        });
        var loaded = asCustomer(customer, () -> repository.findActiveByCustomerId(customer)).orElseThrow();

        assertThat(loaded.id()).isEqualTo(cart.id());
        assertThat(loaded.customerId()).isEqualTo(customer);
        assertThat(loaded.businessId()).isEqualTo(businessA);
        assertThat(loaded.locationId()).isEqualTo(locationA);
        assertThat(loaded.status()).isEqualTo(CartStatus.ACTIVE);
        assertThat(loaded.lines()).hasSize(1);
        var line = loaded.lines().get(0);
        var original = cart.lines().get(0);
        assertThat(line.id()).isEqualTo(original.id());
        assertThat(line.productId()).isEqualTo(original.productId());
        assertThat(line.optionIds()).isEqualTo(original.optionIds());
        assertThat(line.quantity()).isEqualTo(2);
        assertThat(line.unitPrice()).isEqualTo(xof(3200));
    }

    @Test
    void savingAgainReplacesTheLinesAndKeepsTheirIds() {
        var customer = UUID.randomUUID();
        var cart = cartWithOneLine(customer, businessA, locationA);
        asCustomer(customer, () -> {
            repository.save(cart);
            return null;
        });

        var keptLine = cart.lines().get(0);
        var replacement = CartLine.reconstitute(UUID.randomUUID(), UUID.randomUUID(), Set.of(), 5, xof(1000), NOON, NOON);
        var edited = Cart.reconstitute(cart.id(), customer, businessA, locationA, CartStatus.ACTIVE,
            new ArrayList<>(List.of(CartLine.reconstitute(keptLine.id(), keptLine.productId(), Set.of(), 9, keptLine.unitPrice(), NOON, NOON), replacement)),
            NOON, NOON.plusSeconds(60));
        asCustomer(customer, () -> {
            repository.save(edited);
            return null;
        });

        var loaded = asCustomer(customer, () -> repository.findActiveByCustomerId(customer)).orElseThrow();
        assertThat(loaded.lines()).hasSize(2);
        assertThat(loaded.lines()).extracting(CartLine::id).contains(keptLine.id(), replacement.id());
        assertThat(loaded.lines().stream().filter(line -> line.id().equals(keptLine.id())).findFirst().orElseThrow().quantity()).isEqualTo(9);
        assertThat(loaded.updatedAt()).isEqualTo(NOON.plusSeconds(60));
    }

    @Test
    void anAbandonedCartIsNotReturnedAsTheActiveCart() {
        var customer = UUID.randomUUID();
        var cart = cartWithOneLine(customer, businessA, locationA);
        cart.abandon(NOON);
        asCustomer(customer, () -> {
            repository.save(cart);
            return null;
        });

        assertThat(asCustomer(customer, () -> repository.findActiveByCustomerId(customer))).isEmpty();
    }

    @Test
    void theDatabaseRejectsASecondActiveCartForTheSameCustomer() {
        var customer = UUID.randomUUID();
        seed.cart(customer, businessA, locationA, "ACTIVE");

        assertThatThrownBy(() -> seed.cart(customer, businessB, locationB, "ACTIVE"))
            .isInstanceOf(DataIntegrityViolationException.class);
        seed.cart(customer, businessB, locationB, "ABANDONED");
        seed.cart(customer, businessB, locationB, "ABANDONED");
    }

    @Test
    void anotherCustomerDoesNotSeeTheCart() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var cart = cartWithOneLine(owner, businessA, locationA);
        asCustomer(owner, () -> {
            repository.save(cart);
            return null;
        });

        assertThat(asCustomer(stranger, () -> repository.findActiveByCustomerId(stranger))).isEmpty();
        assertThat(asCustomer(stranger, () -> repository.findActiveByCustomerId(owner))).isEmpty();
        assertThat(asCustomer(owner, () -> repository.findActiveByCustomerId(owner))).isPresent();
    }

    @Test
    void anotherCustomerCannotOverwriteTheCartEvenByItsId() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var cart = cartWithOneLine(owner, businessA, locationA);
        asCustomer(owner, () -> {
            repository.save(cart);
            return null;
        });
        var hijack = Cart.reconstitute(cart.id(), stranger, businessB, locationB, CartStatus.ABANDONED, List.of(), NOON, NOON.plusSeconds(60));

        assertThatThrownBy(() -> asCustomer(stranger, () -> {
            repository.save(hijack);
            return null;
        })).isInstanceOf(Exception.class);

        var reloaded = asCustomer(owner, () -> repository.findActiveByCustomerId(owner)).orElseThrow();
        assertThat(reloaded.status()).isEqualTo(CartStatus.ACTIVE);
        assertThat(reloaded.customerId()).isEqualTo(owner);
        assertThat(reloaded.lines()).hasSize(1);
        assertThat(asCustomer(stranger, () -> repository.findActiveByCustomerId(stranger))).isEmpty();
    }

    @Test
    void nothingIsVisibleWithoutACustomerScope() {
        var customer = UUID.randomUUID();
        var cart = seed.cart(customer, businessA, locationA, "ACTIVE");
        var line = seed.cartLine(cart, businessA, UUID.randomUUID(), 1, 1000);
        seed.cartLineOption(line, businessA, UUID.randomUUID());

        assertThat(countAsPlainApp("cartordering.cart")).isZero();
        assertThat(countAsPlainApp("cartordering.cart_line")).isZero();
        assertThat(countAsPlainApp("cartordering.cart_line_option")).isZero();
    }

    @Test
    void theCustomerScopeShowsOnlyThatCustomersRowsAndDoesNotLeakIntoTheNextTransaction() {
        var mine = UUID.randomUUID();
        var theirs = UUID.randomUUID();
        var myCart = seed.cart(mine, businessA, locationA, "ACTIVE");
        var theirCart = seed.cart(theirs, businessB, locationB, "ACTIVE");
        var myLine = seed.cartLine(myCart, businessA, UUID.randomUUID(), 1, 1000);
        seed.cartLine(theirCart, businessB, UUID.randomUUID(), 1, 1000);
        seed.cartLineOption(myLine, businessA, UUID.randomUUID());

        var visible = asCustomer(mine, () -> List.of(
            jdbc.queryForObject("select count(*) from cartordering.cart", Long.class),
            jdbc.queryForObject("select count(*) from cartordering.cart_line", Long.class),
            jdbc.queryForObject("select count(*) from cartordering.cart_line_option", Long.class)));

        assertThat(visible).containsExactly(1L, 1L, 1L);
        assertThat(countAsPlainApp("cartordering.cart")).isZero();
    }

    @Test
    void aVendorTenantSeesOnlyItsOwnBusinessCartsLinesAndOptions() {
        var customerOne = UUID.randomUUID();
        var customerTwo = UUID.randomUUID();
        var cartOne = seed.cart(customerOne, businessA, locationA, "ACTIVE");
        var cartTwo = seed.cart(customerTwo, businessB, locationB, "ACTIVE");
        var lineOne = seed.cartLine(cartOne, businessA, UUID.randomUUID(), 1, 1000);
        var lineTwo = seed.cartLine(cartTwo, businessB, UUID.randomUUID(), 1, 1000);
        seed.cartLineOption(lineOne, businessA, UUID.randomUUID());
        seed.cartLineOption(lineTwo, businessB, UUID.randomUUID());
        TenantContext.set(TenantId.of(businessA));

        var visible = new TransactionTemplate(transactionManager).execute(status -> {
            tenantAspect.applyTenantContext();
            return List.of(
                jdbc.queryForList("select customer_id from cartordering.cart", UUID.class),
                jdbc.queryForList("select id from cartordering.cart_line", UUID.class),
                jdbc.queryForList("select cart_line_id from cartordering.cart_line_option", UUID.class));
        });

        assertThat(visible.get(0)).containsExactly(customerOne);
        assertThat(visible.get(1)).containsExactly(lineOne);
        assertThat(visible.get(2)).containsExactly(lineOne);
    }

    @Test
    void aCustomerCannotWriteAnotherCustomersCartLinesOrOptions() {
        var alice = UUID.randomUUID();
        var bob = UUID.randomUUID();
        var bobCart = seed.cart(bob, businessB, locationB, "ACTIVE");
        var bobLine = seed.cartLine(bobCart, businessB, UUID.randomUUID(), 3, 1000);
        seed.cartLineOption(bobLine, businessB, UUID.randomUUID());

        assertThatThrownBy(() -> asCustomer(alice, () -> jdbc.update("""
            insert into cartordering.cart_line
                (id, cart_id, business_id, product_id, quantity, unit_price_minor_units, unit_price_currency, created_at, updated_at)
            values (?, ?, ?, ?, 1, 1000, 'XOF', now(), now())
            """, UUID.randomUUID(), bobCart, businessB, UUID.randomUUID()))).isInstanceOf(BadSqlGrammarException.class);
        assertThatThrownBy(() -> asCustomer(alice, () -> jdbc.update("""
            insert into cartordering.cart_line_option (id, cart_line_id, business_id, option_id)
            values (?, ?, ?, ?)
            """, UUID.randomUUID(), bobLine, businessB, UUID.randomUUID()))).isInstanceOf(BadSqlGrammarException.class);

        var affected = asCustomer(alice, () -> List.of(
            jdbc.update("update cartordering.cart_line set quantity = 9 where id = ?", bobLine),
            jdbc.update("update cartordering.cart set status = 'ABANDONED' where id = ?", bobCart),
            jdbc.update("delete from cartordering.cart_line_option where cart_line_id = ?", bobLine),
            jdbc.update("delete from cartordering.cart_line where id = ?", bobLine),
            jdbc.update("delete from cartordering.cart where id = ?", bobCart)));

        assertThat(affected).containsExactly(0, 0, 0, 0, 0);
        var bobsView = asCustomer(bob, () -> List.of(
            jdbc.queryForObject("select status from cartordering.cart where id = ?", String.class, bobCart),
            jdbc.queryForObject("select quantity from cartordering.cart_line where id = ?", Integer.class, bobLine),
            jdbc.queryForObject("select count(*) from cartordering.cart_line_option where cart_line_id = ?", Long.class, bobLine),
            jdbc.queryForObject("select count(*) from cartordering.cart_line where cart_id = ?", Long.class, bobCart)));
        assertThat(bobsView).containsExactly("ACTIVE", 3, 1L, 1L);
    }

    @Test
    void childRowsWhoseBusinessDiffersFromTheirParentsAreNotVisible() {
        var customer = UUID.randomUUID();
        var cart = seed.cart(customer, businessA, locationA, "ACTIVE");
        var good = seed.cartLine(cart, businessA, UUID.randomUUID(), 1, 1000);
        var mismatched = seed.cartLine(cart, businessB, UUID.randomUUID(), 1, 1000);
        seed.cartLineOption(good, businessA, UUID.randomUUID());
        seed.cartLineOption(good, businessB, UUID.randomUUID());
        seed.cartLineOption(mismatched, businessB, UUID.randomUUID());

        var lines = asCustomer(customer, () -> jdbc.queryForObject("select count(*) from cartordering.cart_line", Long.class));
        var options = asCustomer(customer, () -> jdbc.queryForObject("select count(*) from cartordering.cart_line_option", Long.class));

        assertThat(lines).isEqualTo(1);
        assertThat(options).isEqualTo(1);
    }
}
