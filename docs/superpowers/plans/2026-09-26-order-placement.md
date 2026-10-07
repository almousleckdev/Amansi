# Order Placement Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A customer with a cart chooses a delivery address, sees the exact total (menu subtotal + delivery fee + Amansi's commission), places the order with the total they saw, and can list, read and cancel their orders while `PLACED`; the order is an immutable snapshot and the cart is converted atomically.

**Architecture:** A pure `OrderPricing` function computes the fee and commission from integer arithmetic. An `Order` aggregate (in `cartordering`, beside the cart) holds the snapshot. Persistence is plain JDBC into three `cartordering` tables protected by the same two row-level-security scopes as the cart (tenant and customer). `OrderService` is not transactional: it reads the location and menu through the storefront queries first, then calls a transactional, `@CustomerScoped` bean that takes the per-customer lock, checks the cart is unchanged, inserts the order and converts the cart.

**Tech Stack:** Java 21, Spring Boot 4.1.1, Spring Modulith, PostgreSQL 18, Flyway, JdbcTemplate, JUnit 5, AssertJ, Testcontainers, MockMvc.

**Spec:** `docs/superpowers/specs/2026-09-26-order-placement-design.md`

## Global Constraints

- **No comments in source files** (SQL and tests included). No inline fully qualified class names: use imports.
- **Never edit an applied Flyway migration.** The new migration is `V38__orders.sql` (`V37` is the cart, already on `main`). If a higher migration exists when you start, use the next free number and say so in your report.
- **Layering per module:** `interfaces -> application -> domain <- infrastructure`. The domain depends on nothing outside itself except `sharedkernel` and `platform.api` exceptions.
- **Module boundaries:** `cartordering` uses only the published `@NamedInterface` types `StorefrontLocationQueryService` (vendormanagement.application), `StorefrontMenuQueryService` (catalog.application), `CustomerScoped` (customeridentity.application) and the new `AddressQueryService` (addressesgeo.application), plus open modules. It must never import another module's domain or infrastructure types.
- **Storefront reads are refused inside a read-write transaction** (`@StorefrontRead` requires its own read-only transaction). `OrderService` and `CartService` must NOT be `@Transactional`; they read first, then call a transactional bean.
- **Money is whole XOF** in the existing `Money` type, all integer arithmetic, halves rounded up:
  - `deliveryFee = min(maxFee, baseFee + (perKmFee * distanceMetres + 500) / 1000)` with the distance rounded to whole metres (`Math.round`) first;
  - `commission = (subtotal * rateBasisPoints + 5000) / 10000`;
  - `total = subtotal + deliveryFee + commission`;
  - defaults (configuration `amansi.pricing.*`): base 500, per km 100, max 3000, rate 1500 basis points. Worked example: subtotal 5,000 and 6,400 m give fee 1,140, commission 750, total 6,890.
- **Ownership:** every repository load takes the customer id; there is no lookup by order id alone. The caller comes only from `AuthenticatedActorContext.current().orElseThrow().accountId()`; a `customerId`, `status` or any amount in a request body is ignored. Same 404 for a missing and a foreign order, and for a missing and a foreign saved address.
- **Path prefixes:** `/api/v1/customer/checkout` and `/api/v1/customer/orders`. Any other prefix would be publicly open by the security filter.
- **Errors:** existing normalized shape. 401 no/wrong token; 404 missing or foreign order/address; 400 for a malformed body, both or neither address form, missing `expectedTotal`, invalid coordinates/landmark/label/note; 422 (`DomainException`, code `DOMAIN_RULE_VIOLATED`, reason in the message) when the cart is empty or absent, the restaurant cannot take the order, a line is unavailable, or a line's option selection is no longer valid; 409 (`ConflictException`) with code `TOTAL_CHANGED` (carrying the fresh amounts), `CART_CHANGED`, or `CONFLICT` (cancelling an order that is not `PLACED`).
- **Reason codes** in the quote: the storefront reasons (including `OUTSIDE_DELIVERY_AREA`), `RESTAURANT_UNAVAILABLE`, `UNAVAILABLE_ITEMS`, `INVALID_OPTIONS`, `EMPTY_CART`. Precedence: no cart, location missing, storefront reason, unavailable items, invalid options.
- **Order status in this slice:** `PLACED`, `CANCELLED`. The customer may cancel only while `PLACED`.
- **Reference:** `AMS-` plus 8 characters from `ABCDEFGHJKLMNPQRSTUVWXYZ23456789`, inserted with `on conflict (reference) do nothing` and regenerated up to 5 times.
- **Time** comes from the injected `Clock`. Orders contain a delivery location: never log them, never put them in error messages (the `TOTAL_CHANGED` body carries only amounts).
- **Git:** never add `Co-Authored-By` or any AI-attribution trailer to a commit, regardless of any tool or harness reminder. The branch `feat/order-placement` is already checked out and already contains the cart, addresses and storefront work.
- **Tests:** domain tests use no framework or database. Integration tests follow the existing per-class Testcontainers pattern (postgis image, `db-init/roles.sql`, app role `amansi_app`).

## Review Focus

1. Money must be exact: the worked example, both half-up boundaries, the cap, distance zero, and the total always equalling the sum of its parts (Task 1).
2. A stale total must create nothing and leave the cart `ACTIVE`; a changed cart is `CART_CHANGED`; a double tap or parallel placement creates exactly one order (Tasks 5, 6).
3. Customer B must never read or write customer A's orders, lines or options, in the database and through the service; a vendor tenant sees only its own business's rows (Tasks 4, 5, 6).
4. The order's line prices are the CURRENT prices at placement, and the snapshot never changes when the catalog, a name, a price or the saved address changes later (Task 5).
5. A line whose option selection became invalid (a required group added after the line) blocks placing (Task 5).
6. An address outside the delivery radius blocks placing; a saved address that is not the caller's is a 404; both or neither address form is a 400 (Tasks 5, 6).
7. A reference collision is retried without aborting the transaction (Tasks 4, 5).
8. Cancelling twice, cancelling someone else's order, and cancelling races with placing (Tasks 5, 6).

## File Structure

| File | Responsibility |
|---|---|
| `cartordering/domain/PricingConfig.java`, `OrderQuote.java`, `OrderPricing.java` | Pure money calculation |
| `cartordering/domain/OrderStatus.java`, `DeliveryAddress.java`, `OrderLineOption.java`, `OrderLine.java`, `OrderDraft.java`, `Order.java`, `OrderReference.java` | The order aggregate and its snapshot |
| `cartordering/domain/Cart.java` (modify) | `markConverted` |
| `platform/api/ConflictException.java`, `GlobalExceptionHandler.java` (modify) | 409 with a code and properties |
| `addressesgeo/application/AddressQueryService.java` | Published address snapshot query |
| `db/migration/V38__orders.sql` | Order tables, indexes, RLS, grants |
| `cartordering/domain/OrderRepository.java`, `infrastructure/OrderRepositoryImpl.java` | Persistence |
| `cartordering/application/CartPricing.java` (create), `CartService.java`, `CartView.java` (modify) | Line pricing extracted for reuse; option deltas exposed internally |
| `cartordering/application/PricingConfiguration.java`, `DeliveryChoice.java`, `CheckoutQuote.java`, `OrderTransactions.java`, `OrderService.java` | Checkout and order application layer |
| `cartordering/interfaces/CheckoutRequest.java`, `CheckoutQuoteResponse.java`, `OrderResponse.java`, `CheckoutController.java`, `OrderController.java` | HTTP API |
| `resources/application.yml` (modify) | `amansi.pricing.*` |
| `test/.../testsupport/StorefrontSeed.java` (modify) | Order seeding and truncation |

Working directory for every command: `backend/` unless stated. Tests run with `./mvnw -o test -Dtest=<Class>`. Never connect to the local development database container `amansi-postgres`.

---

### Task 1: The pricing function

**Files:**
- Create: `backend/src/main/java/com/amansi/cartordering/domain/PricingConfig.java`, `OrderQuote.java`, `OrderPricing.java`
- Test: `backend/src/test/java/com/amansi/cartordering/domain/OrderPricingTests.java`

**Interfaces:**
- Produces:
  - `PricingConfig(long deliveryBaseFee, long deliveryFeePerKm, long deliveryMaxFee, int commissionRateBasisPoints)` (validates: all non-negative, `deliveryMaxFee >= deliveryBaseFee`, rate at most 10,000)
  - `OrderQuote(Money subtotal, Money deliveryFee, Money commission, Money total, int commissionRateBasisPoints, long distanceMeters)`
  - `OrderPricing.quote(Money subtotal, double distanceMeters, PricingConfig config): OrderQuote` (rejects a negative, `NaN` or infinite distance with `IllegalArgumentException`)

- [ ] **Step 1: Write the failing test**

```java
package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class OrderPricingTests {

    private static final PricingConfig DEFAULTS = new PricingConfig(500, 100, 3000, 1500);

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    @Test
    void theWorkedExample() {
        var quote = OrderPricing.quote(xof(5000), 6400, DEFAULTS);

        assertThat(quote.subtotal()).isEqualTo(xof(5000));
        assertThat(quote.deliveryFee()).isEqualTo(xof(1140));
        assertThat(quote.commission()).isEqualTo(xof(750));
        assertThat(quote.total()).isEqualTo(xof(6890));
        assertThat(quote.commissionRateBasisPoints()).isEqualTo(1500);
        assertThat(quote.distanceMeters()).isEqualTo(6400);
    }

    @Test
    void commissionRoundsHalvesUp() {
        assertThat(OrderPricing.quote(xof(5010), 0, DEFAULTS).commission()).isEqualTo(xof(752));
        assertThat(OrderPricing.quote(xof(5030), 0, DEFAULTS).commission()).isEqualTo(xof(755));
        assertThat(OrderPricing.quote(xof(5003), 0, DEFAULTS).commission()).isEqualTo(xof(750));
        assertThat(OrderPricing.quote(xof(5004), 0, DEFAULTS).commission()).isEqualTo(xof(751));
    }

    @Test
    void aZeroSubtotalHasNoCommission() {
        assertThat(OrderPricing.quote(xof(0), 1000, DEFAULTS).commission()).isEqualTo(xof(0));
    }

    @Test
    void theFeeAtDistanceZeroIsTheBaseFee() {
        assertThat(OrderPricing.quote(xof(5000), 0, DEFAULTS).deliveryFee()).isEqualTo(xof(500));
    }

    @Test
    void theDistancePartOfTheFeeRoundsHalvesUpToWholeXof() {
        assertThat(OrderPricing.quote(xof(5000), 4, DEFAULTS).deliveryFee()).isEqualTo(xof(500));
        assertThat(OrderPricing.quote(xof(5000), 5, DEFAULTS).deliveryFee()).isEqualTo(xof(501));
        assertThat(OrderPricing.quote(xof(5000), 100, DEFAULTS).deliveryFee()).isEqualTo(xof(510));
        assertThat(OrderPricing.quote(xof(5000), 6437, DEFAULTS).deliveryFee()).isEqualTo(xof(1144));
    }

    @Test
    void theDistanceIsRoundedToWholeMetresHalfUpAndReportedRounded() {
        var quote = OrderPricing.quote(xof(5000), 6399.5, DEFAULTS);

        assertThat(quote.distanceMeters()).isEqualTo(6400);
        assertThat(quote.deliveryFee()).isEqualTo(xof(1140));
        assertThat(OrderPricing.quote(xof(5000), 6399.4, DEFAULTS).distanceMeters()).isEqualTo(6399);
    }

    @Test
    void theFeeIsCappedAtTheMaximum() {
        assertThat(OrderPricing.quote(xof(5000), 25000, DEFAULTS).deliveryFee()).isEqualTo(xof(3000));
        assertThat(OrderPricing.quote(xof(5000), 24999, DEFAULTS).deliveryFee()).isEqualTo(xof(3000));
        assertThat(OrderPricing.quote(xof(5000), 24000, DEFAULTS).deliveryFee()).isEqualTo(xof(2900));
        assertThat(OrderPricing.quote(xof(5000), 25100, DEFAULTS).deliveryFee()).isEqualTo(xof(3000));
        assertThat(OrderPricing.quote(xof(5000), 100000, DEFAULTS).deliveryFee()).isEqualTo(xof(3000));
    }

    @Test
    void theTotalIsAlwaysTheSumOfItsParts() {
        for (long subtotal : new long[] {0, 1, 999, 5000, 5010, 123457}) {
            for (double metres : new double[] {0, 1, 499.5, 6400, 24999, 30000}) {
                var quote = OrderPricing.quote(xof(subtotal), metres, DEFAULTS);

                assertThat(quote.total()).isEqualTo(quote.subtotal().add(quote.deliveryFee()).add(quote.commission()));
            }
        }
    }

    @Test
    void theConfigurationValuesAreHonored() {
        var custom = new PricingConfig(1000, 200, 5000, 500);

        var quote = OrderPricing.quote(xof(10000), 2500, custom);

        assertThat(quote.deliveryFee()).isEqualTo(xof(1500));
        assertThat(quote.commission()).isEqualTo(xof(500));
        assertThat(quote.commissionRateBasisPoints()).isEqualTo(500);
        assertThat(quote.total()).isEqualTo(xof(12000));
    }

    @Test
    void invalidDistancesAreRejected() {
        assertThatThrownBy(() -> OrderPricing.quote(xof(5000), -1, DEFAULTS)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> OrderPricing.quote(xof(5000), Double.NaN, DEFAULTS)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> OrderPricing.quote(xof(5000), Double.POSITIVE_INFINITY, DEFAULTS))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void invalidConfigurationIsRejected() {
        assertThatThrownBy(() -> new PricingConfig(-1, 100, 3000, 1500)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new PricingConfig(500, -1, 3000, 1500)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new PricingConfig(500, 100, 400, 1500)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new PricingConfig(500, 100, 3000, -1)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new PricingConfig(500, 100, 3000, 10001)).isInstanceOf(IllegalArgumentException.class);
    }
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `./mvnw -o test -Dtest=OrderPricingTests`
Expected: compilation FAIL (the types do not exist).

- [ ] **Step 3: Write the implementation**

`PricingConfig.java`:
```java
package com.amansi.cartordering.domain;

public record PricingConfig(long deliveryBaseFee, long deliveryFeePerKm, long deliveryMaxFee, int commissionRateBasisPoints) {

    public PricingConfig {
        if (deliveryBaseFee < 0 || deliveryFeePerKm < 0 || deliveryMaxFee < deliveryBaseFee
                || commissionRateBasisPoints < 0 || commissionRateBasisPoints > 10_000) {
            throw new IllegalArgumentException("invalid pricing configuration");
        }
    }
}
```

`OrderQuote.java`:
```java
package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

public record OrderQuote(
    Money subtotal,
    Money deliveryFee,
    Money commission,
    Money total,
    int commissionRateBasisPoints,
    long distanceMeters) {
}
```

`OrderPricing.java`:
```java
package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

public final class OrderPricing {

    private static final long METRES_PER_KILOMETRE = 1000L;
    private static final long BASIS_POINTS_DENOMINATOR = 10_000L;

    private OrderPricing() {
    }

    public static OrderQuote quote(Money subtotal, double distanceMeters, PricingConfig config) {
        if (Double.isNaN(distanceMeters) || Double.isInfinite(distanceMeters) || distanceMeters < 0) {
            throw new IllegalArgumentException("the distance must be a non-negative finite number");
        }
        var metres = Math.round(distanceMeters);
        var currency = subtotal.currency();
        var distanceFee = Math.addExact(
            Math.multiplyExact(config.deliveryFeePerKm(), metres), METRES_PER_KILOMETRE / 2) / METRES_PER_KILOMETRE;
        var deliveryFee = Money.of(
            Math.min(config.deliveryMaxFee(), Math.addExact(config.deliveryBaseFee(), distanceFee)), currency);
        var commission = Money.of(
            Math.addExact(
                Math.multiplyExact(subtotal.amountMinorUnits(), (long) config.commissionRateBasisPoints()),
                BASIS_POINTS_DENOMINATOR / 2) / BASIS_POINTS_DENOMINATOR,
            currency);
        return new OrderQuote(
            subtotal, deliveryFee, commission, subtotal.add(deliveryFee).add(commission),
            config.commissionRateBasisPoints(), metres);
    }
}
```

- [ ] **Step 4: Run the tests to verify they pass**

Run: `./mvnw -o test -Dtest=OrderPricingTests`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add src/main/java src/test/java
git commit -m "feat: order pricing with the delivery fee, the commission and the total in whole XOF"
```

---

### Task 2: The `Order` aggregate

**Files:**
- Create: `backend/src/main/java/com/amansi/cartordering/domain/OrderStatus.java`, `DeliveryAddress.java`, `OrderLineOption.java`, `OrderLine.java`, `OrderDraft.java`, `Order.java`, `OrderReference.java`
- Modify: `backend/src/main/java/com/amansi/cartordering/domain/Cart.java` (add `markConverted`)
- Test: `backend/src/test/java/com/amansi/cartordering/domain/DeliveryAddressTests.java`, `OrderReferenceTests.java`, `OrderTests.java`, `CartConversionTests.java`

**Interfaces:**
- Consumes: `OrderQuote`, `OrderPricing`, `PricingConfig` (Task 1); `Money`, `GeoPoint`; `ConflictException`, `DomainException`.
- Produces:
  - `OrderStatus` values `PLACED`, `CANCELLED`
  - `DeliveryAddress(GeoPoint pin, String landmark, @Nullable String label, @Nullable String note)` (validated: pin finite; landmark trimmed 3 to 200; label optional trimmed 1 to 50; note optional trimmed up to 200; blank optional becomes null)
  - `OrderLineOption(UUID optionId, String optionName, Money priceDelta)`
  - `OrderLine(UUID id, UUID productId, String productName, Money unitPrice, int quantity, Money lineTotal, List<OrderLineOption> options)` with `OrderLine.of(UUID productId, String productName, Money unitPrice, int quantity, List<OrderLineOption> options)`
  - `OrderDraft(UUID customerId, UUID businessId, UUID locationId, String businessDisplayName, String locationName, DeliveryAddress delivery, OrderQuote quote, List<OrderLine> lines)` (validates: lines not empty; the lines' totals sum to `quote.subtotal()`)
  - `Order.place(OrderDraft draft, String reference, Instant now): Order`; `Order.reconstitute(UUID id, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName, String locationName, String reference, OrderStatus status, DeliveryAddress delivery, OrderQuote quote, List<OrderLine> lines, Instant placedAt, @Nullable Instant cancelledAt, Instant updatedAt)`; `cancel(Instant now)` (a non-`PLACED` order throws `ConflictException`); accessors `id()`, `customerId()`, `businessId()`, `locationId()`, `businessDisplayName()`, `locationName()`, `reference()`, `status()`, `delivery()`, `quote()`, `lines()` (unmodifiable), `placedAt()`, `cancelledAt()`, `updatedAt()`
  - `OrderReference.generate(RandomGenerator random): String` (calls `random.nextInt(32)` eight times), `OrderReference.isValid(String): boolean`
  - `Cart.markConverted(Instant now)` (requires an active cart; sets `CONVERTED`)

- [ ] **Step 1: Write the failing tests**

`DeliveryAddressTests.java`:
```java
package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DeliveryAddressTests {

    private static final GeoPoint PIN = GeoPoint.of(12.6392, -8.0029);

    @Test
    void textIsTrimmedAndBlankOptionalsBecomeAbsent() {
        var address = new DeliveryAddress(PIN, "  blue gate  ", "  Home  ", "   ");

        assertThat(address.landmark()).isEqualTo("blue gate");
        assertThat(address.label()).isEqualTo("Home");
        assertThat(address.note()).isNull();
    }

    @Test
    void optionalFieldsMayBeNull() {
        var address = new DeliveryAddress(PIN, "blue gate", null, null);

        assertThat(address.label()).isNull();
        assertThat(address.note()).isNull();
    }

    @Test
    void landmarkMustBeThreeToTwoHundredCharacters() {
        assertThat(new DeliveryAddress(PIN, "abc", null, null).landmark()).isEqualTo("abc");
        assertThat(new DeliveryAddress(PIN, "x".repeat(200), null, null).landmark()).hasSize(200);
        assertThatThrownBy(() -> new DeliveryAddress(PIN, "ab", null, null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new DeliveryAddress(PIN, "   ", null, null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new DeliveryAddress(PIN, "x".repeat(201), null, null)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void labelAndNoteHaveTheirLimits() {
        assertThat(new DeliveryAddress(PIN, "blue gate", "x".repeat(50), null).label()).hasSize(50);
        assertThat(new DeliveryAddress(PIN, "blue gate", null, "x".repeat(200)).note()).hasSize(200);
        assertThatThrownBy(() -> new DeliveryAddress(PIN, "blue gate", "x".repeat(51), null))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new DeliveryAddress(PIN, "blue gate", null, "x".repeat(201)))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void nonFiniteCoordinatesAreRejected() {
        assertThatThrownBy(() -> new DeliveryAddress(GeoPoint.of(Double.NaN, -8.0), "blue gate", null, null))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new DeliveryAddress(GeoPoint.of(12.0, Double.NaN), "blue gate", null, null))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
```

`OrderReferenceTests.java`:
```java
package com.amansi.cartordering.domain;

import org.junit.jupiter.api.Test;

import java.security.SecureRandom;
import java.util.HashSet;
import java.util.random.RandomGenerator;

import static org.assertj.core.api.Assertions.assertThat;

class OrderReferenceTests {

    private static final class Scripted implements RandomGenerator {

        private final int value;

        private Scripted(int value) {
            this.value = value;
        }

        @Override
        public long nextLong() {
            return value;
        }

        @Override
        public int nextInt(int bound) {
            return value;
        }
    }

    @Test
    void aReferenceIsThePrefixPlusEightCharactersFromTheAlphabet() {
        var reference = OrderReference.generate(new SecureRandom());

        assertThat(reference).matches("AMS-[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{8}");
        assertThat(OrderReference.isValid(reference)).isTrue();
    }

    @Test
    void theAlphabetHasNoAmbiguousCharacters() {
        var seen = new HashSet<Character>();
        var random = new SecureRandom();
        for (int i = 0; i < 500; i++) {
            OrderReference.generate(random).substring(4).chars().forEach(c -> seen.add((char) c));
        }

        assertThat(seen).doesNotContain('I', 'O', '0', '1');
        assertThat(seen.size()).isGreaterThan(20);
    }

    @Test
    void theReferenceIsDrivenByTheGivenRandomSource() {
        assertThat(OrderReference.generate(new Scripted(0))).isEqualTo("AMS-AAAAAAAA");
        assertThat(OrderReference.generate(new Scripted(31))).isEqualTo("AMS-99999999");
    }

    @Test
    void validityChecksTheWholeFormat() {
        assertThat(OrderReference.isValid("AMS-ABCDEFGH")).isTrue();
        assertThat(OrderReference.isValid("AMS-ABCDEFG")).isFalse();
        assertThat(OrderReference.isValid("AMS-ABCDEFGHI")).isFalse();
        assertThat(OrderReference.isValid("XYZ-ABCDEFGH")).isFalse();
        assertThat(OrderReference.isValid("AMS-ABCDEFG0")).isFalse();
        assertThat(OrderReference.isValid("AMS-abcdefgh")).isFalse();
    }
}
```

`OrderTests.java`:
```java
package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class OrderTests {

    private static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");
    private static final PricingConfig CONFIG = new PricingConfig(500, 100, 3000, 1500);
    private static final UUID CUSTOMER = UUID.randomUUID();
    private static final UUID BUSINESS = UUID.randomUUID();
    private static final UUID LOCATION = UUID.randomUUID();

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    private static OrderLine rizLine() {
        return OrderLine.of(UUID.randomUUID(), "Riz gras", xof(3000), 2,
            List.of(new OrderLineOption(UUID.randomUUID(), "Large", xof(500))));
    }

    private static OrderDraft draft(List<OrderLine> lines, Money subtotal) {
        return new OrderDraft(
            CUSTOMER, BUSINESS, LOCATION, "Chez Awa", "Awa Hamdallaye",
            new DeliveryAddress(GeoPoint.of(12.6968, -8.0029), "blue gate", "Home", "call on arrival"),
            OrderPricing.quote(subtotal, 6400, CONFIG), lines);
    }

    private static OrderDraft validDraft() {
        return draft(List.of(rizLine()), xof(6000));
    }

    @Test
    void placeCreatesAPlacedOrderWithTheSnapshot() {
        var order = Order.place(validDraft(), "AMS-ABCDEFGH", NOW);

        assertThat(order.status()).isEqualTo(OrderStatus.PLACED);
        assertThat(order.reference()).isEqualTo("AMS-ABCDEFGH");
        assertThat(order.customerId()).isEqualTo(CUSTOMER);
        assertThat(order.businessId()).isEqualTo(BUSINESS);
        assertThat(order.locationId()).isEqualTo(LOCATION);
        assertThat(order.businessDisplayName()).isEqualTo("Chez Awa");
        assertThat(order.locationName()).isEqualTo("Awa Hamdallaye");
        assertThat(order.delivery().landmark()).isEqualTo("blue gate");
        assertThat(order.quote().total()).isEqualTo(xof(6000 + 1140 + 900));
        assertThat(order.lines()).hasSize(1);
        assertThat(order.lines().get(0).lineTotal()).isEqualTo(xof(6000));
        assertThat(order.placedAt()).isEqualTo(NOW);
        assertThat(order.updatedAt()).isEqualTo(NOW);
        assertThat(order.cancelledAt()).isNull();
        assertThat(order.id()).isNotNull();
    }

    @Test
    void aPlacedOrderCanBeCancelledOnce() {
        var order = Order.place(validDraft(), "AMS-ABCDEFGH", NOW);
        var later = NOW.plusSeconds(60);

        order.cancel(later);

        assertThat(order.status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(order.cancelledAt()).isEqualTo(later);
        assertThat(order.updatedAt()).isEqualTo(later);
        assertThatThrownBy(() -> order.cancel(later.plusSeconds(1))).isInstanceOf(ConflictException.class);
        assertThat(order.cancelledAt()).isEqualTo(later);
    }

    @Test
    void theLinesViewCannotBeModified() {
        var order = Order.place(validDraft(), "AMS-ABCDEFGH", NOW);

        assertThatThrownBy(() -> order.lines().clear()).isInstanceOf(UnsupportedOperationException.class);
    }

    @Test
    void aDraftNeedsAtLeastOneLine() {
        assertThatThrownBy(() -> draft(List.of(), xof(0))).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aDraftsLinesMustSumToTheQuotedSubtotal() {
        assertThatThrownBy(() -> draft(List.of(rizLine()), xof(5999))).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aLineTotalIsTheUnitPriceTimesTheQuantity() {
        var line = OrderLine.of(UUID.randomUUID(), "Riz", xof(2500), 3, List.of());

        assertThat(line.lineTotal()).isEqualTo(xof(7500));
        assertThatThrownBy(() -> new OrderLine(UUID.randomUUID(), UUID.randomUUID(), "Riz", xof(2500), 3, xof(7000), List.of()))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> OrderLine.of(UUID.randomUUID(), "Riz", xof(2500), 0, List.of()))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void reconstituteRestoresEveryField() {
        var id = UUID.randomUUID();
        var draft = validDraft();

        var restored = Order.reconstitute(
            id, CUSTOMER, BUSINESS, LOCATION, "Chez Awa", "Awa Hamdallaye", "AMS-ABCDEFGH", OrderStatus.CANCELLED,
            draft.delivery(), draft.quote(), draft.lines(), NOW, NOW.plusSeconds(5), NOW.plusSeconds(5));

        assertThat(restored.id()).isEqualTo(id);
        assertThat(restored.status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(restored.cancelledAt()).isEqualTo(NOW.plusSeconds(5));
        assertThat(restored.lines()).isEqualTo(draft.lines());
    }
}
```

`CartConversionTests.java`:
```java
package com.amansi.cartordering.domain;

import com.amansi.platform.api.DomainException;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class CartConversionTests {

    private static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");

    private static Cart cart() {
        return Cart.start(UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), NOW);
    }

    @Test
    void markConvertedConvertsAnActiveCart() {
        var cart = cart();
        var later = NOW.plusSeconds(30);

        cart.markConverted(later);

        assertThat(cart.status()).isEqualTo(CartStatus.CONVERTED);
        assertThat(cart.updatedAt()).isEqualTo(later);
    }

    @Test
    void anAbandonedOrConvertedCartCannotBeConverted() {
        var abandoned = cart();
        abandoned.abandon(NOW);
        var converted = cart();
        converted.markConverted(NOW);

        assertThatThrownBy(() -> abandoned.markConverted(NOW)).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> converted.markConverted(NOW)).isInstanceOf(DomainException.class);
    }
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `./mvnw -o test -Dtest='DeliveryAddressTests,OrderReferenceTests,OrderTests,CartConversionTests'`
Expected: compilation FAIL (the types do not exist).

- [ ] **Step 3: Write the implementation**

`OrderStatus.java`:
```java
package com.amansi.cartordering.domain;

public enum OrderStatus {
    PLACED,
    CANCELLED
}
```

`DeliveryAddress.java`:
```java
package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;

public record DeliveryAddress(GeoPoint pin, String landmark, @Nullable String label, @Nullable String note) {

    public static final int MIN_LANDMARK_LENGTH = 3;
    public static final int MAX_LANDMARK_LENGTH = 200;
    public static final int MAX_LABEL_LENGTH = 50;
    public static final int MAX_NOTE_LENGTH = 200;

    public DeliveryAddress {
        if (!Double.isFinite(pin.latitude()) || !Double.isFinite(pin.longitude())) {
            throw new IllegalArgumentException("pin coordinates must be finite numbers");
        }
        landmark = landmark.trim();
        if (landmark.length() < MIN_LANDMARK_LENGTH || landmark.length() > MAX_LANDMARK_LENGTH) {
            throw new IllegalArgumentException(
                "landmark must be " + MIN_LANDMARK_LENGTH + " to " + MAX_LANDMARK_LENGTH + " characters");
        }
        label = optional(label, MAX_LABEL_LENGTH, "label");
        note = optional(note, MAX_NOTE_LENGTH, "delivery note");
    }

    private static @Nullable String optional(@Nullable String value, int maxLength, String name) {
        if (value == null) {
            return null;
        }
        var trimmed = value.trim();
        if (trimmed.isEmpty()) {
            return null;
        }
        if (trimmed.length() > maxLength) {
            throw new IllegalArgumentException(name + " must be at most " + maxLength + " characters");
        }
        return trimmed;
    }
}
```

`OrderLineOption.java`:
```java
package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

import java.util.UUID;

public record OrderLineOption(UUID optionId, String optionName, Money priceDelta) {
}
```

`OrderLine.java`:
```java
package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

import java.util.List;
import java.util.UUID;

public record OrderLine(
    UUID id, UUID productId, String productName, Money unitPrice, int quantity, Money lineTotal,
    List<OrderLineOption> options) {

    public OrderLine {
        options = List.copyOf(options);
        if (quantity < 1) {
            throw new IllegalArgumentException("quantity must be at least 1");
        }
        if (!lineTotal.equals(unitPrice.times(quantity))) {
            throw new IllegalArgumentException("the line total must be the unit price times the quantity");
        }
    }

    public static OrderLine of(
            UUID productId, String productName, Money unitPrice, int quantity, List<OrderLineOption> options) {
        return new OrderLine(
            UUID.randomUUID(), productId, productName, unitPrice, quantity, unitPrice.times(quantity), options);
    }
}
```

`OrderDraft.java`:
```java
package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

import java.util.List;
import java.util.UUID;

public record OrderDraft(
    UUID customerId,
    UUID businessId,
    UUID locationId,
    String businessDisplayName,
    String locationName,
    DeliveryAddress delivery,
    OrderQuote quote,
    List<OrderLine> lines) {

    public OrderDraft {
        lines = List.copyOf(lines);
        if (lines.isEmpty()) {
            throw new IllegalArgumentException("an order needs at least one line");
        }
        var linesTotal = lines.stream()
            .map(OrderLine::lineTotal)
            .reduce(Money.zero(quote.subtotal().currency()), Money::add);
        if (!linesTotal.equals(quote.subtotal())) {
            throw new IllegalArgumentException("the lines must add up to the quoted subtotal");
        }
    }
}
```

`Order.java`:
```java
package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Collections;
import java.util.List;
import java.util.UUID;

public class Order {

    private final UUID id;
    private final UUID customerId;
    private final UUID businessId;
    private final UUID locationId;
    private final String businessDisplayName;
    private final String locationName;
    private final String reference;
    private OrderStatus status;
    private final DeliveryAddress delivery;
    private final OrderQuote quote;
    private final List<OrderLine> lines;
    private final Instant placedAt;
    private @Nullable Instant cancelledAt;
    private Instant updatedAt;

    private Order(
            UUID id, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName,
            String locationName, String reference, OrderStatus status, DeliveryAddress delivery, OrderQuote quote,
            List<OrderLine> lines, Instant placedAt, @Nullable Instant cancelledAt, Instant updatedAt) {
        this.id = id;
        this.customerId = customerId;
        this.businessId = businessId;
        this.locationId = locationId;
        this.businessDisplayName = businessDisplayName;
        this.locationName = locationName;
        this.reference = reference;
        this.status = status;
        this.delivery = delivery;
        this.quote = quote;
        this.lines = List.copyOf(lines);
        this.placedAt = placedAt;
        this.cancelledAt = cancelledAt;
        this.updatedAt = updatedAt;
    }

    public static Order place(OrderDraft draft, String reference, Instant now) {
        return new Order(
            UUID.randomUUID(), draft.customerId(), draft.businessId(), draft.locationId(),
            draft.businessDisplayName(), draft.locationName(), reference, OrderStatus.PLACED, draft.delivery(),
            draft.quote(), draft.lines(), now, null, now);
    }

    public static Order reconstitute(
            UUID id, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName,
            String locationName, String reference, OrderStatus status, DeliveryAddress delivery, OrderQuote quote,
            List<OrderLine> lines, Instant placedAt, @Nullable Instant cancelledAt, Instant updatedAt) {
        return new Order(
            id, customerId, businessId, locationId, businessDisplayName, locationName, reference, status, delivery,
            quote, lines, placedAt, cancelledAt, updatedAt);
    }

    public void cancel(Instant now) {
        if (status != OrderStatus.PLACED) {
            throw new ConflictException("only a placed order can be cancelled");
        }
        this.status = OrderStatus.CANCELLED;
        this.cancelledAt = now;
        this.updatedAt = now;
    }

    public UUID id() {
        return id;
    }

    public UUID customerId() {
        return customerId;
    }

    public UUID businessId() {
        return businessId;
    }

    public UUID locationId() {
        return locationId;
    }

    public String businessDisplayName() {
        return businessDisplayName;
    }

    public String locationName() {
        return locationName;
    }

    public String reference() {
        return reference;
    }

    public OrderStatus status() {
        return status;
    }

    public DeliveryAddress delivery() {
        return delivery;
    }

    public OrderQuote quote() {
        return quote;
    }

    public List<OrderLine> lines() {
        return Collections.unmodifiableList(lines);
    }

    public Instant placedAt() {
        return placedAt;
    }

    public @Nullable Instant cancelledAt() {
        return cancelledAt;
    }

    public Instant updatedAt() {
        return updatedAt;
    }
}
```

`OrderReference.java`:
```java
package com.amansi.cartordering.domain;

import java.util.random.RandomGenerator;
import java.util.regex.Pattern;

public final class OrderReference {

    private static final String PREFIX = "AMS-";
    private static final String ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private static final int LENGTH = 8;
    private static final Pattern FORMAT = Pattern.compile("AMS-[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{8}");

    private OrderReference() {
    }

    public static String generate(RandomGenerator random) {
        var reference = new StringBuilder(PREFIX);
        for (int i = 0; i < LENGTH; i++) {
            reference.append(ALPHABET.charAt(random.nextInt(ALPHABET.length())));
        }
        return reference.toString();
    }

    public static boolean isValid(String reference) {
        return FORMAT.matcher(reference).matches();
    }
}
```

In `Cart.java`, after the `abandon` method, add:
```java
    public void markConverted(Instant now) {
        requireActive();
        this.status = CartStatus.CONVERTED;
        this.updatedAt = now;
    }
```

- [ ] **Step 4: Run the tests to verify they pass**

Run: `./mvnw -o test -Dtest='DeliveryAddressTests,OrderReferenceTests,OrderTests,CartConversionTests,CartTests,OrderPricingTests'`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add src/main/java src/test/java
git commit -m "feat: order aggregate with its snapshot, the reference and cart conversion"
```

---

### Task 3: A 409 that carries a code, and the published address query

**Files:**
- Modify: `backend/src/main/java/com/amansi/platform/api/ConflictException.java`
- Modify: `backend/src/main/java/com/amansi/platform/api/GlobalExceptionHandler.java`
- Create: `backend/src/main/java/com/amansi/addressesgeo/application/AddressQueryService.java`
- Test: `backend/src/test/java/com/amansi/platform/api/ConflictExceptionMappingTests.java`, `backend/src/test/java/com/amansi/addressesgeo/application/AddressQueryServiceIntegrationTests.java`

**Interfaces:**
- Produces:
  - `ConflictException(String message, String code, Map<String, Object> properties)` besides the existing `ConflictException(String message)` (which keeps code `CONFLICT`); accessors `code()` and `properties()`. The handler puts `code` in the problem's `code` property and copies every property into the problem body.
  - `AddressQueryService.find(UUID customerId, UUID addressId): Optional<AddressSnapshot>` (`@NamedInterface`) with `AddressSnapshot(String label, double latitude, double longitude, String landmark, @Nullable String deliveryNote)`.

- [ ] **Step 1: Write the failing tests**

`ConflictExceptionMappingTests.java`:
```java
package com.amansi.platform.api;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.mock.web.MockHttpServletRequest;

import java.util.HashMap;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

class ConflictExceptionMappingTests {

    private final GlobalExceptionHandler handler = new GlobalExceptionHandler();

    @Test
    void aPlainConflictKeepsTheDefaultCode() {
        var problem = handler.handleConflict(new ConflictException("clash"), new MockHttpServletRequest("POST", "/x"));

        assertThat(problem.getStatus()).isEqualTo(HttpStatus.CONFLICT.value());
        assertThat(problem.getDetail()).isEqualTo("clash");
        assertThat(problem.getProperties()).containsEntry("code", "CONFLICT");
    }

    @Test
    void aConflictWithACodeAndPropertiesCarriesThemInTheBody() {
        var exception = new ConflictException("the total has changed", "TOTAL_CHANGED", Map.of("total", 6890L, "currency", "XOF"));

        var problem = handler.handleConflict(exception, new MockHttpServletRequest("POST", "/x"));

        assertThat(problem.getStatus()).isEqualTo(HttpStatus.CONFLICT.value());
        assertThat(problem.getProperties()).containsEntry("code", "TOTAL_CHANGED");
        assertThat(problem.getProperties()).containsEntry("total", 6890L);
        assertThat(problem.getProperties()).containsEntry("currency", "XOF");
        assertThat(problem.getProperties()).containsKey("timestamp");
    }

    @Test
    void theExceptionExposesItsCodeAndAnImmutableCopyOfItsProperties() {
        var source = new HashMap<String, Object>();
        source.put("a", 1L);
        var exception = new ConflictException("m", "SOME_CODE", source);
        source.put("b", 2L);

        assertThat(exception.code()).isEqualTo("SOME_CODE");
        assertThat(exception.properties()).containsOnlyKeys("a");
    }
}
```

`AddressQueryServiceIntegrationTests.java`:
```java
package com.amansi.addressesgeo.application;

import com.amansi.sharedkernel.GeoPoint;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class AddressQueryServiceIntegrationTests {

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

    @Autowired
    AddressService addresses;

    @Autowired
    AddressQueryService query;

    @Test
    void aCustomersOwnAddressIsReturnedAsASnapshot() {
        var customer = UUID.randomUUID();
        var saved = addresses.create(customer, "Home", GeoPoint.of(12.6392, -8.0029), "blue gate near Total", "call on arrival");

        var snapshot = query.find(customer, saved.id()).orElseThrow();

        assertThat(snapshot.label()).isEqualTo("Home");
        assertThat(snapshot.latitude()).isEqualTo(12.6392);
        assertThat(snapshot.longitude()).isEqualTo(-8.0029);
        assertThat(snapshot.landmark()).isEqualTo("blue gate near Total");
        assertThat(snapshot.deliveryNote()).isEqualTo("call on arrival");
    }

    @Test
    void anAddressWithoutANoteHasANullNote() {
        var customer = UUID.randomUUID();
        var saved = addresses.create(customer, "Work", GeoPoint.of(12.6, -8.0), "green door", null);

        assertThat(query.find(customer, saved.id()).orElseThrow().deliveryNote()).isNull();
    }

    @Test
    void anotherCustomersAddressAndAMissingOneAreBothEmpty() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var saved = addresses.create(owner, "Home", GeoPoint.of(12.6392, -8.0029), "blue gate", null);

        assertThat(query.find(stranger, saved.id())).isEmpty();
        assertThat(query.find(owner, UUID.randomUUID())).isEmpty();
    }
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `./mvnw -o test -Dtest='ConflictExceptionMappingTests,AddressQueryServiceIntegrationTests'`
Expected: compilation FAIL (`ConflictException` has no code/properties; `AddressQueryService` does not exist).

- [ ] **Step 3: Write the implementation**

Replace `ConflictException.java` with:
```java
package com.amansi.platform.api;

import java.util.Map;

public class ConflictException extends RuntimeException {

    private static final String DEFAULT_CODE = "CONFLICT";

    private final String code;
    private final Map<String, Object> properties;

    public ConflictException(String message) {
        this(message, DEFAULT_CODE, Map.of());
    }

    public ConflictException(String message, String code, Map<String, Object> properties) {
        super(message);
        this.code = code;
        this.properties = Map.copyOf(properties);
    }

    public String code() {
        return code;
    }

    public Map<String, Object> properties() {
        return properties;
    }
}
```

In `GlobalExceptionHandler.java`, replace the body of `handleConflict` with:
```java
        var problem = problemDetail(request, HttpStatus.CONFLICT, "Conflict", exception.code(), exception.getMessage());
        exception.properties().forEach(problem::setProperty);
        return problem;
```

`AddressQueryService.java`:
```java
package com.amansi.addressesgeo.application;

import com.amansi.addressesgeo.domain.AddressRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class AddressQueryService {

    private final AddressRepository repository;

    public AddressQueryService(AddressRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public Optional<AddressSnapshot> find(UUID customerId, UUID addressId) {
        return repository.findByIdAndCustomerId(addressId, customerId)
            .map(address -> new AddressSnapshot(
                address.label(), address.pin().latitude(), address.pin().longitude(), address.landmark(),
                address.deliveryNote()));
    }

    public record AddressSnapshot(
        String label, double latitude, double longitude, String landmark, @Nullable String deliveryNote) {
    }
}
```

- [ ] **Step 4: Run the tests to verify they pass, plus the existing error and address tests and module boundaries**

Run: `./mvnw -o test -Dtest='ConflictExceptionMappingTests,AddressQueryServiceIntegrationTests,GlobalExceptionHandlerTests,AddressControllerIntegrationTests,CartControllerIntegrationTests,ModularityTests'`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add src/main/java src/test/java
git commit -m "feat: conflicts that carry a code and properties, and a published address snapshot query"
```

---

### Task 4: Migration, repository and database-level isolation

**Files:**
- Create: `backend/src/main/resources/db/migration/V38__orders.sql`
- Create: `backend/src/main/java/com/amansi/cartordering/domain/OrderRepository.java`
- Create: `backend/src/main/java/com/amansi/cartordering/infrastructure/OrderRepositoryImpl.java`
- Modify: `backend/src/test/java/com/amansi/testsupport/StorefrontSeed.java`
- Test: `backend/src/test/java/com/amansi/cartordering/infrastructure/OrderRepositoryIntegrationTests.java`

**Interfaces:**
- Consumes: `Order`, `OrderLine`, `OrderLineOption`, `OrderDraft`, `OrderQuote`, `DeliveryAddress`, `OrderStatus`, `OrderPricing` (Tasks 1 and 2); `Page`, `PageRequest` (sharedkernel); `@CustomerScoped`; `CustomerScopedRunner` (test support from the cart work).
- Produces:
  - `OrderRepository`: `boolean insert(Order order)` (inserts the header with `on conflict (reference) do nothing`; returns `false` without writing lines if the reference collides, otherwise writes lines and options and returns `true`), `void update(Order order)` (updates status, `cancelled_at`, `updated_at` where the id AND customer match; throws `IllegalStateException` if the row count is not 1), `Optional<Order> findByIdAndCustomerId(UUID orderId, UUID customerId)`, `Page<Order> findByCustomerId(UUID customerId, PageRequest pageRequest)` (newest `placed_at` first, then `id`).
  - Seed helpers: `StorefrontSeed.order(UUID customerId, UUID businessId, UUID locationId, String reference, String status): UUID`, `orderLine(UUID orderId, UUID businessId, UUID productId, int quantity, long unitPriceXof): UUID`, `orderLineOption(UUID orderLineId, UUID businessId, UUID optionId)`; `reset()` also truncates the order tables.

- [ ] **Step 1: Extend the test support**

In `StorefrontSeed.java`, replace the `reset()` truncate statement with:
```java
    public void reset() {
        jdbc.execute("""
            truncate cartordering.order_line_option, cartordering.order_line, cartordering.orders,
                cartordering.cart_line_option, cartordering.cart_line, cartordering.cart,
                vendormanagement.location_opening_hours, vendormanagement.location,
                vendormanagement.vendor_staff_account, vendormanagement.business,
                catalog.option, catalog.option_group, catalog.product_image,
                catalog.menu_group_product, catalog.menu_group, catalog.product
            """);
    }
```
and add these methods:
```java
    public UUID order(UUID customerId, UUID businessId, UUID locationId, String reference, String status) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into cartordering.orders
                (id, customer_id, business_id, location_id, business_display_name, location_name, reference, status,
                 delivery_latitude, delivery_longitude, delivery_landmark, distance_meters, subtotal_minor_units,
                 delivery_fee_minor_units, commission_minor_units, commission_rate_basis_points, total_minor_units,
                 currency, placed_at, updated_at)
            values (?, ?, ?, ?, 'Chez Awa', 'Awa Hamdallaye', ?, ?, 12.6968, -8.0029, 'blue gate', 6400, 5000, 1140,
                    750, 1500, 6890, 'XOF', now(), now())
            """, id, customerId, businessId, locationId, reference, status);
        return id;
    }

    public UUID orderLine(UUID orderId, UUID businessId, UUID productId, int quantity, long unitPriceXof) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into cartordering.order_line
                (id, order_id, business_id, product_id, product_name, unit_price_minor_units, quantity,
                 line_total_minor_units, position)
            values (?, ?, ?, ?, 'Riz gras', ?, ?, ?, 0)
            """, id, orderId, businessId, productId, unitPriceXof, quantity, unitPriceXof * quantity);
        return id;
    }

    public void orderLineOption(UUID orderLineId, UUID businessId, UUID optionId) {
        jdbc.update("""
            insert into cartordering.order_line_option
                (id, order_line_id, business_id, option_id, option_name, price_delta_minor_units)
            values (?, ?, ?, ?, 'Large', 500)
            """, UUID.randomUUID(), orderLineId, businessId, optionId);
    }
```

- [ ] **Step 2: Write the failing test**

`OrderRepositoryIntegrationTests.java`:
```java
package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.DeliveryAddress;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderDraft;
import com.amansi.cartordering.domain.OrderLine;
import com.amansi.cartordering.domain.OrderLineOption;
import com.amansi.cartordering.domain.Cart;
import com.amansi.cartordering.domain.DeliveryAddress;
import com.amansi.cartordering.domain.OrderDraft;
import com.amansi.cartordering.domain.OrderLine;
import com.amansi.cartordering.domain.OrderPricing;
import com.amansi.cartordering.domain.OrderRepository;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.PricingConfig;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScopedTransactionAspect;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.CustomerScopedRunner;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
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
import java.util.List;
import java.util.UUID;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
@Import(CustomerScopedRunner.class)
class OrderRepositoryIntegrationTests {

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

    private static final Instant NOON = Instant.parse("2026-09-26T12:00:00Z");
    private static final PricingConfig CONFIG = new PricingConfig(500, 100, 3000, 1500);

    @Autowired
    OrderRepository repository;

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

    private static Order order(UUID customer, UUID business, UUID location, String reference, Instant placedAt) {
        var line = OrderLine.of(UUID.randomUUID(), "Riz gras", xof(3000), 2,
            List.of(new OrderLineOption(UUID.randomUUID(), "Large", xof(500)), new OrderLineOption(UUID.randomUUID(), "Egg", xof(200))));
        var draft = new OrderDraft(
            customer, business, location, "Chez Awa", "Awa Hamdallaye",
            new DeliveryAddress(GeoPoint.of(12.6968, -8.0029), "blue gate near Total", "Home", "call on arrival"),
            OrderPricing.quote(xof(6000), 6400, CONFIG), List.of(line));
        return Order.place(draft, reference, placedAt);
    }

    private long countAsPlainApp(String table) {
        return new TransactionTemplate(transactionManager).execute(status ->
            jdbc.queryForObject("select count(*) from " + table, Long.class));
    }

    @Test
    void aSavedOrderRoundTripsWithItsSnapshot() {
        var customer = UUID.randomUUID();
        var order = order(customer, businessA, locationA, "AMS-ABCDEFGH", NOON);

        var inserted = asCustomer(customer, () -> repository.insert(order));
        var loaded = asCustomer(customer, () -> repository.findByIdAndCustomerId(order.id(), customer)).orElseThrow();

        assertThat(inserted).isTrue();
        assertThat(loaded.id()).isEqualTo(order.id());
        assertThat(loaded.customerId()).isEqualTo(customer);
        assertThat(loaded.businessId()).isEqualTo(businessA);
        assertThat(loaded.locationId()).isEqualTo(locationA);
        assertThat(loaded.businessDisplayName()).isEqualTo("Chez Awa");
        assertThat(loaded.locationName()).isEqualTo("Awa Hamdallaye");
        assertThat(loaded.reference()).isEqualTo("AMS-ABCDEFGH");
        assertThat(loaded.status()).isEqualTo(OrderStatus.PLACED);
        assertThat(loaded.delivery().pin()).isEqualTo(GeoPoint.of(12.6968, -8.0029));
        assertThat(loaded.delivery().landmark()).isEqualTo("blue gate near Total");
        assertThat(loaded.delivery().label()).isEqualTo("Home");
        assertThat(loaded.delivery().note()).isEqualTo("call on arrival");
        assertThat(loaded.quote()).isEqualTo(order.quote());
        assertThat(loaded.placedAt()).isEqualTo(NOON);
        assertThat(loaded.cancelledAt()).isNull();
        assertThat(loaded.lines()).hasSize(1);
        var line = loaded.lines().get(0);
        assertThat(line.id()).isEqualTo(order.lines().get(0).id());
        assertThat(line.productName()).isEqualTo("Riz gras");
        assertThat(line.unitPrice()).isEqualTo(xof(3000));
        assertThat(line.quantity()).isEqualTo(2);
        assertThat(line.lineTotal()).isEqualTo(xof(6000));
        assertThat(line.options()).containsExactlyInAnyOrderElementsOf(order.lines().get(0).options());
    }

    @Test
    void anAbsentLabelAndNoteRoundTripAsNull() {
        var customer = UUID.randomUUID();
        var line = OrderLine.of(UUID.randomUUID(), "Riz gras", xof(3000), 1, List.of());
        var draft = new OrderDraft(
            customer, businessA, locationA, "Chez Awa", "Awa Hamdallaye",
            new DeliveryAddress(GeoPoint.of(12.6968, -8.0029), "blue gate", null, null),
            OrderPricing.quote(xof(3000), 0, CONFIG), List.of(line));
        var order = Order.place(draft, "AMS-ABCDEFGH", NOON);

        asCustomer(customer, () -> repository.insert(order));
        var loaded = asCustomer(customer, () -> repository.findByIdAndCustomerId(order.id(), customer)).orElseThrow();

        assertThat(loaded.delivery().label()).isNull();
        assertThat(loaded.delivery().note()).isNull();
        assertThat(loaded.lines().get(0).options()).isEmpty();
    }

    @Test
    void aCollidingReferenceInsertsNothingAndReturnsFalse() {
        var first = UUID.randomUUID();
        var second = UUID.randomUUID();
        asCustomer(first, () -> repository.insert(order(first, businessA, locationA, "AMS-ABCDEFGH", NOON)));
        var clash = order(second, businessB, locationB, "AMS-ABCDEFGH", NOON);

        var inserted = asCustomer(second, () -> repository.insert(clash));

        assertThat(inserted).isFalse();
        assertThat(asCustomer(second, () -> repository.findByIdAndCustomerId(clash.id(), second))).isEmpty();
        assertThat(asCustomer(second, () -> repository.findByCustomerId(second, PageRequest.of(0, 20, 50)).items())).isEmpty();
    }

    @Test
    void cancellingIsPersistedAndUpdatedAtChanges() {
        var customer = UUID.randomUUID();
        var order = order(customer, businessA, locationA, "AMS-ABCDEFGH", NOON);
        asCustomer(customer, () -> repository.insert(order));
        var later = NOON.plusSeconds(90);
        order.cancel(later);

        asCustomer(customer, () -> {
            repository.update(order);
            return null;
        });

        var loaded = asCustomer(customer, () -> repository.findByIdAndCustomerId(order.id(), customer)).orElseThrow();
        assertThat(loaded.status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(loaded.cancelledAt()).isEqualTo(later);
        assertThat(loaded.updatedAt()).isEqualTo(later);
    }

    @Test
    void updatingAnotherCustomersOrderFailsLoudlyAndChangesNothing() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var order = order(owner, businessA, locationA, "AMS-ABCDEFGH", NOON);
        asCustomer(owner, () -> repository.insert(order));
        var hijack = Order.reconstitute(
            order.id(), stranger, businessA, locationA, "Chez Awa", "Awa Hamdallaye", "AMS-ABCDEFGH", OrderStatus.CANCELLED,
            order.delivery(), order.quote(), order.lines(), NOON, NOON.plusSeconds(60), NOON.plusSeconds(60));

        assertThatThrownBy(() -> asCustomer(stranger, () -> {
            repository.update(hijack);
            return null;
        })).isInstanceOf(IllegalStateException.class);

        var reloaded = asCustomer(owner, () -> repository.findByIdAndCustomerId(order.id(), owner)).orElseThrow();
        assertThat(reloaded.status()).isEqualTo(OrderStatus.PLACED);
        assertThat(reloaded.cancelledAt()).isNull();
    }

    @Test
    void theListIsNewestFirstThenIdAndPagedWithATotal() {
        var customer = UUID.randomUUID();
        var oldest = order(customer, businessA, locationA, "AMS-AAAAAAAA", NOON);
        var middle = order(customer, businessA, locationA, "AMS-BBBBBBBB", NOON.plusSeconds(60));
        var newest = order(customer, businessA, locationA, "AMS-CCCCCCCC", NOON.plusSeconds(120));
        for (var order : List.of(middle, oldest, newest)) {
            asCustomer(customer, () -> repository.insert(order));
        }

        var firstPage = asCustomer(customer, () -> repository.findByCustomerId(customer, PageRequest.of(0, 2, 50)));
        var secondPage = asCustomer(customer, () -> repository.findByCustomerId(customer, PageRequest.of(1, 2, 50)));
        var beyond = asCustomer(customer, () -> repository.findByCustomerId(customer, PageRequest.of(5, 2, 50)));

        assertThat(firstPage.items()).extracting(Order::reference).containsExactly("AMS-CCCCCCCC", "AMS-BBBBBBBB");
        assertThat(secondPage.items()).extracting(Order::reference).containsExactly("AMS-AAAAAAAA");
        assertThat(firstPage.total()).isEqualTo(3);
        assertThat(secondPage.total()).isEqualTo(3);
        assertThat(beyond.items()).isEmpty();
        assertThat(beyond.total()).isEqualTo(3);
        assertThat(firstPage.items().get(0).lines()).hasSize(1);
        assertThat(firstPage.items().get(0).lines().get(0).options()).hasSize(2);
    }

    @Test
    void anotherCustomerNeverSeesTheOrder() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var order = order(owner, businessA, locationA, "AMS-ABCDEFGH", NOON);
        asCustomer(owner, () -> repository.insert(order));

        assertThat(asCustomer(stranger, () -> repository.findByIdAndCustomerId(order.id(), stranger))).isEmpty();
        assertThat(asCustomer(stranger, () -> repository.findByIdAndCustomerId(order.id(), owner))).isEmpty();
        assertThat(asCustomer(stranger, () -> repository.findByCustomerId(owner, PageRequest.of(0, 20, 50)).items())).isEmpty();
        assertThat(asCustomer(owner, () -> repository.findByIdAndCustomerId(order.id(), owner))).isPresent();
    }

    @Test
    void nothingIsVisibleWithoutACustomerScope() {
        var customer = UUID.randomUUID();
        var seeded = seed.order(customer, businessA, locationA, "AMS-ABCDEFGH", "PLACED");
        var line = seed.orderLine(seeded, businessA, UUID.randomUUID(), 1, 1000);
        seed.orderLineOption(line, businessA, UUID.randomUUID());

        assertThat(countAsPlainApp("cartordering.orders")).isZero();
        assertThat(countAsPlainApp("cartordering.order_line")).isZero();
        assertThat(countAsPlainApp("cartordering.order_line_option")).isZero();
    }

    @Test
    void theCustomerScopeShowsOnlyThatCustomersRowsAndDoesNotLeak() {
        var mine = UUID.randomUUID();
        var theirs = UUID.randomUUID();
        var myOrder = seed.order(mine, businessA, locationA, "AMS-AAAAAAAA", "PLACED");
        var theirOrder = seed.order(theirs, businessB, locationB, "AMS-BBBBBBBB", "PLACED");
        var myLine = seed.orderLine(myOrder, businessA, UUID.randomUUID(), 1, 1000);
        seed.orderLine(theirOrder, businessB, UUID.randomUUID(), 1, 1000);
        seed.orderLineOption(myLine, businessA, UUID.randomUUID());

        var visible = asCustomer(mine, () -> List.of(
            jdbc.queryForObject("select count(*) from cartordering.orders", Long.class),
            jdbc.queryForObject("select count(*) from cartordering.order_line", Long.class),
            jdbc.queryForObject("select count(*) from cartordering.order_line_option", Long.class)));

        assertThat(visible).containsExactly(1L, 1L, 1L);
        assertThat(countAsPlainApp("cartordering.orders")).isZero();
    }

    @Test
    void aVendorTenantSeesOnlyItsOwnBusinessOrdersLinesAndOptions() {
        var customerOne = UUID.randomUUID();
        var customerTwo = UUID.randomUUID();
        var orderA = seed.order(customerOne, businessA, locationA, "AMS-AAAAAAAA", "PLACED");
        var orderB = seed.order(customerTwo, businessB, locationB, "AMS-BBBBBBBB", "PLACED");
        var lineA = seed.orderLine(orderA, businessA, UUID.randomUUID(), 1, 1000);
        var lineB = seed.orderLine(orderB, businessB, UUID.randomUUID(), 1, 1000);
        seed.orderLineOption(lineA, businessA, UUID.randomUUID());
        seed.orderLineOption(lineB, businessB, UUID.randomUUID());
        TenantContext.set(TenantId.of(businessA));

        var visible = new TransactionTemplate(transactionManager).execute(status -> {
            tenantAspect.applyTenantContext();
            return List.of(
                jdbc.queryForList("select customer_id from cartordering.orders", UUID.class),
                jdbc.queryForList("select id from cartordering.order_line", UUID.class),
                jdbc.queryForList("select id from cartordering.order_line_option", UUID.class));
        });

        assertThat(visible.get(0)).containsExactly(customerOne);
        assertThat(visible.get(1)).containsExactly(lineA);
        assertThat(visible.get(2)).hasSize(1);
    }

    @Test
    void childRowsWhoseBusinessDiffersFromTheirParentsAreNotVisible() {
        var customer = UUID.randomUUID();
        var seeded = seed.order(customer, businessA, locationA, "AMS-ABCDEFGH", "PLACED");
        var good = seed.orderLine(seeded, businessA, UUID.randomUUID(), 1, 1000);
        var mismatched = seed.orderLine(seeded, businessB, UUID.randomUUID(), 1, 1000);
        seed.orderLineOption(good, businessA, UUID.randomUUID());
        seed.orderLineOption(good, businessB, UUID.randomUUID());
        seed.orderLineOption(mismatched, businessB, UUID.randomUUID());

        var lines = asCustomer(customer, () -> jdbc.queryForObject("select count(*) from cartordering.order_line", Long.class));
        var options = asCustomer(customer, () -> jdbc.queryForObject("select count(*) from cartordering.order_line_option", Long.class));

        assertThat(lines).isEqualTo(1);
        assertThat(options).isEqualTo(1);
    }

    @Test
    void aCustomerCannotWriteAnotherCustomersOrderRows() {
        var alice = UUID.randomUUID();
        var bob = UUID.randomUUID();
        var bobsOrder = seed.order(bob, businessB, locationB, "AMS-BBBBBBBB", "PLACED");
        var bobsLine = seed.orderLine(bobsOrder, businessB, UUID.randomUUID(), 3, 1000);
        var bobsOption = UUID.randomUUID();
        seed.orderLineOption(bobsLine, businessB, bobsOption);

        assertThatThrownBy(() -> asCustomer(alice, () -> jdbc.update("""
            insert into cartordering.order_line
                (id, order_id, business_id, product_id, product_name, unit_price_minor_units, quantity,
                 line_total_minor_units, position)
            values (?, ?, ?, ?, 'x', 1, 1, 1, 0)
            """, UUID.randomUUID(), bobsOrder, businessB, UUID.randomUUID())))
            .isInstanceOf(BadSqlGrammarException.class);
        assertThatThrownBy(() -> asCustomer(alice, () -> jdbc.update("""
            insert into cartordering.order_line_option
                (id, order_line_id, business_id, option_id, option_name, price_delta_minor_units)
            values (?, ?, ?, ?, 'x', 1)
            """, UUID.randomUUID(), bobsLine, businessB, UUID.randomUUID())))
            .isInstanceOf(BadSqlGrammarException.class);

        var changed = asCustomer(alice, () -> List.of(
            jdbc.update("update cartordering.order_line set quantity = 9 where id = ?", bobsLine),
            jdbc.update("update cartordering.orders set status = 'CANCELLED' where id = ?", bobsOrder),
            jdbc.update("delete from cartordering.order_line_option where order_line_id = ?", bobsLine),
            jdbc.update("delete from cartordering.order_line where id = ?", bobsLine),
            jdbc.update("delete from cartordering.orders where id = ?", bobsOrder)));
        assertThat(changed).containsExactly(0, 0, 0, 0, 0);

        var bobsRows = asCustomer(bob, () -> List.of(
            jdbc.queryForObject("select status from cartordering.orders where id = ?", String.class, bobsOrder),
            jdbc.queryForObject("select quantity from cartordering.order_line where id = ?", Integer.class, bobsLine),
            jdbc.queryForObject("select count(*) from cartordering.order_line_option where order_line_id = ?", Long.class, bobsLine)));
        assertThat(bobsRows).containsExactly("PLACED", 3, 1L);
    }
}
```

- [ ] **Step 3: Run the test to verify it fails**

Run: `./mvnw -o test -Dtest=OrderRepositoryIntegrationTests`
Expected: compilation FAIL (`OrderRepository` does not exist), and after that, failures because the tables do not exist.

- [ ] **Step 4: Write the migration**

`V38__orders.sql`:
```sql
create table cartordering.orders (
    id uuid primary key,
    customer_id uuid not null,
    business_id uuid not null,
    location_id uuid not null,
    business_display_name text not null,
    location_name text not null,
    reference text not null,
    status text not null,
    delivery_latitude double precision not null,
    delivery_longitude double precision not null,
    delivery_landmark text not null,
    delivery_label text,
    delivery_note text,
    distance_meters bigint not null,
    subtotal_minor_units bigint not null,
    delivery_fee_minor_units bigint not null,
    commission_minor_units bigint not null,
    commission_rate_basis_points integer not null,
    total_minor_units bigint not null,
    currency text not null,
    placed_at timestamptz not null,
    cancelled_at timestamptz,
    updated_at timestamptz not null
);

create unique index orders_reference_idx on cartordering.orders (reference);
create index orders_customer_placed_idx on cartordering.orders (customer_id, placed_at desc);
create index orders_business_id_idx on cartordering.orders (business_id);

create table cartordering.order_line (
    id uuid primary key,
    order_id uuid not null references cartordering.orders (id),
    business_id uuid not null,
    product_id uuid not null,
    product_name text not null,
    unit_price_minor_units bigint not null,
    quantity integer not null,
    line_total_minor_units bigint not null,
    position integer not null
);

create index order_line_order_id_idx on cartordering.order_line (order_id);
create index order_line_business_id_idx on cartordering.order_line (business_id);

create table cartordering.order_line_option (
    id uuid primary key,
    order_line_id uuid not null references cartordering.order_line (id),
    business_id uuid not null,
    option_id uuid not null,
    option_name text not null,
    price_delta_minor_units bigint not null
);

create index order_line_option_line_id_idx on cartordering.order_line_option (order_line_id);
create index order_line_option_business_id_idx on cartordering.order_line_option (business_id);

alter table cartordering.orders enable row level security;
alter table cartordering.orders force row level security;
alter table cartordering.order_line enable row level security;
alter table cartordering.order_line force row level security;
alter table cartordering.order_line_option enable row level security;
alter table cartordering.order_line_option force row level security;

create policy orders_tenant_isolation on cartordering.orders
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy orders_customer_isolation on cartordering.orders
    using (
        case
            when current_setting('app.customer_id', true) = '' then false
            else customer_id = current_setting('app.customer_id', true)::uuid
        end
    );

create policy order_line_tenant_isolation on cartordering.order_line
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy order_line_customer_isolation on cartordering.order_line
    using (
        exists (
            select 1 from cartordering.orders o
            where o.id = order_line.order_id and o.business_id = order_line.business_id)
    );

create policy order_line_option_tenant_isolation on cartordering.order_line_option
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy order_line_option_customer_isolation on cartordering.order_line_option
    using (
        exists (
            select 1 from cartordering.order_line l
            where l.id = order_line_option.order_line_id and l.business_id = order_line_option.business_id)
    );

grant select, insert, update, delete on
    cartordering.orders, cartordering.order_line, cartordering.order_line_option
    to amansi_app;
```

- [ ] **Step 5: Write the port and the JDBC implementation**

`OrderRepository.java`:
```java
package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.Optional;
import java.util.UUID;

public interface OrderRepository {

    boolean insert(Order order);

    void update(Order order);

    Optional<Order> findByIdAndCustomerId(UUID orderId, UUID customerId);

    Page<Order> findByCustomerId(UUID customerId, PageRequest pageRequest);
}
```

`OrderRepositoryImpl.java`:
```java
package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.DeliveryAddress;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderLine;
import com.amansi.cartordering.domain.OrderLineOption;
import com.amansi.cartordering.domain.OrderQuote;
import com.amansi.cartordering.domain.OrderRepository;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Repository
class OrderRepositoryImpl implements OrderRepository {

    private static final String ORDER_COLUMNS = """
        id, customer_id, business_id, location_id, business_display_name, location_name, reference, status,
        delivery_latitude, delivery_longitude, delivery_landmark, delivery_label, delivery_note, distance_meters,
        subtotal_minor_units, delivery_fee_minor_units, commission_minor_units, commission_rate_basis_points,
        total_minor_units, currency, placed_at, cancelled_at, updated_at
        """;

    private record OrderRow(
        UUID id, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName, String locationName,
        String reference, OrderStatus status, DeliveryAddress delivery, OrderQuote quote, CurrencyCode currency,
        Instant placedAt, @Nullable Instant cancelledAt, Instant updatedAt) {
    }

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    OrderRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public boolean insert(Order order) {
        var quote = order.quote();
        var delivery = order.delivery();
        var inserted = jdbc.update("""
            insert into cartordering.orders (%s)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict (reference) do nothing
            """.formatted(ORDER_COLUMNS),
            order.id(), order.customerId(), order.businessId(), order.locationId(), order.businessDisplayName(),
            order.locationName(), order.reference(), order.status().name(), delivery.pin().latitude(),
            delivery.pin().longitude(), delivery.landmark(), delivery.label(), delivery.note(),
            quote.distanceMeters(), quote.subtotal().amountMinorUnits(), quote.deliveryFee().amountMinorUnits(),
            quote.commission().amountMinorUnits(), quote.commissionRateBasisPoints(), quote.total().amountMinorUnits(),
            quote.subtotal().currency().name(), Timestamp.from(order.placedAt()), timestampOf(order.cancelledAt()),
            Timestamp.from(order.updatedAt()));
        if (inserted == 0) {
            return false;
        }
        var position = 0;
        for (var line : order.lines()) {
            jdbc.update("""
                insert into cartordering.order_line
                    (id, order_id, business_id, product_id, product_name, unit_price_minor_units, quantity,
                     line_total_minor_units, position)
                values (?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                line.id(), order.id(), order.businessId(), line.productId(), line.productName(),
                line.unitPrice().amountMinorUnits(), line.quantity(), line.lineTotal().amountMinorUnits(), position++);
            for (var option : line.options()) {
                jdbc.update("""
                    insert into cartordering.order_line_option
                        (id, order_line_id, business_id, option_id, option_name, price_delta_minor_units)
                    values (?, ?, ?, ?, ?, ?)
                    """,
                    UUID.randomUUID(), line.id(), order.businessId(), option.optionId(), option.optionName(),
                    option.priceDelta().amountMinorUnits());
            }
        }
        return true;
    }

    @Override
    public void update(Order order) {
        var affected = jdbc.update("""
            update cartordering.orders set status = ?, cancelled_at = ?, updated_at = ?
            where id = ? and customer_id = ?
            """,
            order.status().name(), timestampOf(order.cancelledAt()), Timestamp.from(order.updatedAt()), order.id(),
            order.customerId());
        if (affected != 1) {
            throw new IllegalStateException("order was not updated because it does not belong to this customer");
        }
    }

    @Override
    public Optional<Order> findByIdAndCustomerId(UUID orderId, UUID customerId) {
        var rows = jdbc.query(
            "select " + ORDER_COLUMNS + " from cartordering.orders where id = ? and customer_id = ?",
            OrderRepositoryImpl::mapRow, orderId, customerId);
        return ordersOf(rows).stream().findFirst();
    }

    @Override
    public Page<Order> findByCustomerId(UUID customerId, PageRequest pageRequest) {
        var rows = jdbc.query(
            "select " + ORDER_COLUMNS + " from cartordering.orders where customer_id = ? "
                + "order by placed_at desc, id limit ? offset ?",
            OrderRepositoryImpl::mapRow, customerId, pageRequest.size(), pageRequest.offset());
        var total = jdbc.queryForObject(
            "select count(*) from cartordering.orders where customer_id = ?", Long.class, customerId);
        return new Page<>(ordersOf(rows), pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    private static @Nullable Timestamp timestampOf(@Nullable Instant instant) {
        return instant == null ? null : Timestamp.from(instant);
    }

    private static OrderRow mapRow(ResultSet rs, int rowNum) throws SQLException {
        var currency = CurrencyCode.valueOf(rs.getString("currency"));
        var quote = new OrderQuote(
            Money.of(rs.getLong("subtotal_minor_units"), currency),
            Money.of(rs.getLong("delivery_fee_minor_units"), currency),
            Money.of(rs.getLong("commission_minor_units"), currency),
            Money.of(rs.getLong("total_minor_units"), currency),
            rs.getInt("commission_rate_basis_points"),
            rs.getLong("distance_meters"));
        var delivery = new DeliveryAddress(
            GeoPoint.of(rs.getDouble("delivery_latitude"), rs.getDouble("delivery_longitude")),
            rs.getString("delivery_landmark"), rs.getString("delivery_label"), rs.getString("delivery_note"));
        var cancelled = rs.getTimestamp("cancelled_at");
        return new OrderRow(
            (UUID) rs.getObject("id"), (UUID) rs.getObject("customer_id"), (UUID) rs.getObject("business_id"),
            (UUID) rs.getObject("location_id"), rs.getString("business_display_name"), rs.getString("location_name"),
            rs.getString("reference"), OrderStatus.valueOf(rs.getString("status")), delivery, quote, currency,
            rs.getTimestamp("placed_at").toInstant(), cancelled == null ? null : cancelled.toInstant(),
            rs.getTimestamp("updated_at").toInstant());
    }

    private List<Order> ordersOf(List<OrderRow> rows) {
        if (rows.isEmpty()) {
            return List.of();
        }
        var ids = rows.stream().map(OrderRow::id).toList();
        var currencies = new HashMap<UUID, CurrencyCode>();
        rows.forEach(row -> currencies.put(row.id(), row.currency()));
        var optionsByLine = new HashMap<UUID, List<OrderLineOption>>();
        var lineCurrency = new HashMap<UUID, CurrencyCode>();
        var linesByOrder = new HashMap<UUID, List<OrderLine>>();
        named.query("""
            select id, order_id from cartordering.order_line where order_id in (:ids)
            """,
            new MapSqlParameterSource("ids", ids),
            (RowCallbackHandler) rs -> lineCurrency.put(
                (UUID) rs.getObject("id"), currencies.get((UUID) rs.getObject("order_id"))));
        named.query("""
            select o.order_line_id, o.option_id, o.option_name, o.price_delta_minor_units
            from cartordering.order_line_option o
            join cartordering.order_line l on l.id = o.order_line_id
            where l.order_id in (:ids)
            order by o.option_name, o.id
            """,
            new MapSqlParameterSource("ids", ids),
            (RowCallbackHandler) rs -> {
                var lineId = (UUID) rs.getObject("order_line_id");
                optionsByLine.computeIfAbsent(lineId, key -> new ArrayList<>()).add(new OrderLineOption(
                    (UUID) rs.getObject("option_id"), rs.getString("option_name"),
                    Money.of(rs.getLong("price_delta_minor_units"), lineCurrency.get(lineId))));
            });
        named.query("""
            select id, order_id, product_id, product_name, unit_price_minor_units, quantity, line_total_minor_units
            from cartordering.order_line
            where order_id in (:ids)
            order by position, id
            """,
            new MapSqlParameterSource("ids", ids),
            (RowCallbackHandler) rs -> {
                var lineId = (UUID) rs.getObject("id");
                var orderId = (UUID) rs.getObject("order_id");
                var currency = currencies.get(orderId);
                linesByOrder.computeIfAbsent(orderId, key -> new ArrayList<>()).add(new OrderLine(
                    lineId, (UUID) rs.getObject("product_id"), rs.getString("product_name"),
                    Money.of(rs.getLong("unit_price_minor_units"), currency), rs.getInt("quantity"),
                    Money.of(rs.getLong("line_total_minor_units"), currency),
                    optionsByLine.getOrDefault(lineId, List.of())));
            });
        Map<UUID, List<OrderLine>> lines = linesByOrder;
        return rows.stream()
            .map(row -> Order.reconstitute(
                row.id(), row.customerId(), row.businessId(), row.locationId(), row.businessDisplayName(),
                row.locationName(), row.reference(), row.status(), row.delivery(), row.quote(),
                lines.getOrDefault(row.id(), List.of()), row.placedAt(), row.cancelledAt(), row.updatedAt()))
            .toList();
    }
}
```
Note: the three loads in `ordersOf` run as separate statements; the callers of the read paths (Task 5) run them at `REPEATABLE_READ`, exactly like the cart read.

- [ ] **Step 6: Run the tests to verify they pass, plus the regression set**

Run: `./mvnw -o test -Dtest='OrderRepositoryIntegrationTests,CartRepositoryIntegrationTests,CustomerScopedAspectIntegrationTests,StorefrontVisibilityIntegrationTests,ModuleSchemaMigrationTests,ModularityTests'`
Expected: PASS.

- [ ] **Step 7: Commit**

```bash
git add src/main src/test
git commit -m "feat: order tables with tenant and customer row-level security, and a JDBC repository"
```

---

### Task 5: The order service: quote, place, list, read and cancel

**Files:**
- Modify: `backend/src/main/resources/application.yml` (add `amansi.pricing`)
- Modify: `backend/src/main/java/com/amansi/cartordering/application/CartView.java` (option price delta), `CartService.java` (use `CartPricing`)
- Create: `backend/src/main/java/com/amansi/cartordering/application/CartPricing.java`, `PricingConfiguration.java`, `DeliveryChoice.java`, `CheckoutQuote.java`, `OrderTransactions.java`, `OrderService.java`
- Test: `backend/src/test/java/com/amansi/cartordering/application/OrderServiceIntegrationTests.java`, `OrderReferenceRetryIntegrationTests.java`

**Interfaces:**
- Consumes: everything from Tasks 1 to 4; `CartTransactions.findActive(UUID): Optional<Cart>`; `CartRepository.lockCartsOf/findActiveByCustomerId/save`; `StorefrontLocationQueryService.find(UUID, GeoPoint)`; `StorefrontMenuQueryService.menuOf(UUID)`; `AddressQueryService.find`; `CartService.addItem` (in tests).
- Produces:
  - `CartView.OptionView(UUID id, @Nullable String name, @Nullable Money priceDelta)`
  - `CartPricing.productsOf(PublicMenu): Map<UUID, PublicProduct>`, `specOf(PublicProduct): ProductSpec`, `lineView(CartLine, Map<UUID, PublicProduct>): LineView` (moved out of `CartService` unchanged in behavior)
  - `PricingConfiguration` (a `@Configuration`) providing `PricingConfig` from `amansi.pricing.*` and a `RandomGenerator` bean (a `SecureRandom`) for references
  - `DeliveryChoice(@Nullable UUID addressId, @Nullable Double latitude, @Nullable Double longitude, @Nullable String landmark, @Nullable String label, @Nullable String deliveryNote)`
  - `CheckoutQuote(Money subtotal, Money deliveryFee, Money commission, Money total, long distanceMeters, boolean canOrder, @Nullable String cannotOrderReason)`
  - `OrderService.quote(UUID customerId, DeliveryChoice choice): CheckoutQuote`, `place(UUID customerId, DeliveryChoice choice, Money expectedTotal): Order`, `list(UUID customerId, PageRequest): Page<Order>`, `get(UUID customerId, UUID orderId): Order`, `cancel(UUID customerId, UUID orderId): Order`. The calling thread must have the authenticated customer in `AuthenticatedActorContext`.
  - `OrderTransactions.place(UUID customerId, UUID cartId, Instant cartUpdatedAt, OrderDraft draft): Order` (`@Transactional @CustomerScoped`)

- [ ] **Step 1: Configuration and the extraction refactor**

In `application.yml`, inside the top-level `amansi:` block after the `cart:` entry, add:
```yaml
  pricing:
    delivery-base-fee: 500
    delivery-fee-per-km: 100
    delivery-max-fee: 3000
    commission-rate-basis-points: 1500
```

In `CartView.java`, change `OptionView` to:
```java
    public record OptionView(UUID id, @Nullable String name, @Nullable Money priceDelta) {
    }
```

Create `CartPricing.java` by moving these three methods out of `CartService` (bodies unchanged except `OptionView` now carries the delta):
```java
package com.amansi.cartordering.application;

import com.amansi.cartordering.application.CartView.LineView;
import com.amansi.cartordering.application.CartView.OptionView;
import com.amansi.cartordering.domain.CartLine;
import com.amansi.cartordering.domain.ProductSpec;
import com.amansi.cartordering.domain.ProductSpec.OptionGroupSpec;
import com.amansi.cartordering.domain.ProductSpec.OptionSpec;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicMenu;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicOption;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicProduct;
import com.amansi.sharedkernel.Money;

import java.util.HashMap;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Stream;

public final class CartPricing {

    private CartPricing() {
    }

    public static Map<UUID, PublicProduct> productsOf(PublicMenu menu) {
        var products = new HashMap<UUID, PublicProduct>();
        Stream.concat(
                menu.menuGroups().stream().flatMap(group -> group.products().stream()),
                menu.uncategorized().stream())
            .forEach(product -> products.put(product.id(), product));
        return products;
    }

    public static ProductSpec specOf(PublicProduct product) {
        return new ProductSpec(
            product.id(), product.price(),
            product.optionGroups().stream()
                .map(group -> new OptionGroupSpec(
                    group.id(), group.required(), group.minSelections(), group.maxSelections(),
                    group.options().stream().map(option -> new OptionSpec(option.id(), option.priceDelta())).toList()))
                .toList());
    }

    public static LineView lineView(CartLine line, Map<UUID, PublicProduct> products) {
        var product = products.get(line.productId());
        Map<UUID, PublicOption> options = new HashMap<>();
        if (product != null) {
            product.optionGroups().forEach(group -> group.options().forEach(option -> options.put(option.id(), option)));
        }
        var available = product != null && options.keySet().containsAll(line.optionIds());
        var optionViews = line.optionIds().stream()
            .map(id -> new OptionView(
                id, options.containsKey(id) ? options.get(id).name() : null,
                options.containsKey(id) ? options.get(id).priceDelta() : null))
            .toList();
        if (!available) {
            return new LineView(
                line.id(), line.productId(), product == null ? null : product.name(), optionViews, line.quantity(),
                line.unitPrice(), null, false, null, false);
        }
        var current = line.optionIds().stream()
            .map(id -> options.get(id).priceDelta())
            .reduce(product.price(), Money::add);
        return new LineView(
            line.id(), line.productId(), product.name(), optionViews, line.quantity(), line.unitPrice(), current,
            !current.equals(line.unitPrice()), current.times(line.quantity()), true);
    }
}
```
In `CartService.java`: delete the private `lineView`, `productsOf` and `specOf` methods and their now-unused imports; replace their call sites with `CartPricing.lineView(...)`, `CartPricing.productsOf(...)` and `CartPricing.specOf(...)`. In `CartResponse.java` nothing changes (`new Option(option.id(), option.name())` still compiles).

Run the existing cart tests to prove the refactor changed no behavior: `./mvnw -o test -Dtest='CartServiceIntegrationTests,CartControllerIntegrationTests,CartTests'` (expected PASS) and commit it separately:
```bash
git add src/main src/test
git commit -m "refactor: extract cart line pricing so checkout can reuse it"
```

- [ ] **Step 2: Write the failing tests**

`OrderServiceIntegrationTests.java`:
```java
package com.amansi.cartordering.application;

import com.amansi.addressesgeo.application.AddressService;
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
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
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
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class OrderServiceIntegrationTests {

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
            return Clock.fixed(Instant.parse("2026-09-26T12:00:00Z"), ZoneOffset.UTC);
        }
    }

    private static final PricingConfig CONFIG = new PricingConfig(500, 100, 3000, 1500);
    private static final double NEAR_LATITUDE = 12.6968;
    private static final double LONGITUDE = -8.0029;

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
        return new DeliveryChoice(null, latitude, LONGITUDE, "blue gate near Total", "Home", "call on arrival");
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

        var expected = OrderPricing.quote(xof(6000), quote.distanceMeters(), CONFIG);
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
        fillCart(customer, regular, 1);
        var saved = addresses.create(customer, "Home", GeoPoint.of(NEAR_LATITUDE, LONGITUDE), "blue gate near Total", null);

        var fromSaved = quote(customer, new DeliveryChoice(saved.id(), null, null, null, null, null));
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
        fillCart(customer, regular, 1);

        var quote = quote(customer, oneOff(13.2));

        assertThat(quote.canOrder()).isFalse();
        assertThat(quote.cannotOrderReason()).isEqualTo("OUTSIDE_DELIVERY_AREA");
        assertThat(quote.deliveryFee()).isEqualTo(xof(3000));
    }

    @Test
    void anUnavailableLineBlocksTheQuote() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 1);
        seed.setProductStatus(riz, "INACTIVE");

        var quote = quote(customer, near());

        assertThat(quote.canOrder()).isFalse();
        assertThat(quote.cannotOrderReason()).isEqualTo("UNAVAILABLE_ITEMS");
    }

    @Test
    void anOptionSelectionThatBecameInvalidBlocksTheQuote() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 1);
        var spice = seed.optionGroup(business, riz, "Spice", true, 1, 1, 3);
        seed.option(business, spice, "Mild", 0, 1);

        var quote = quote(customer, near());

        assertThat(quote.canOrder()).isFalse();
        assertThat(quote.cannotOrderReason()).isEqualTo("INVALID_OPTIONS");
    }

    @Test
    void aSuspendedBusinessCannotBeOrdered() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 1);
        seed.setBusinessStatus(business, "SUSPENDED");

        var quote = quote(customer, near());

        assertThat(quote.canOrder()).isFalse();
        assertThat(quote.cannotOrderReason()).isIn("RESTAURANT_UNAVAILABLE", "BUSINESS_NOT_ACTIVE");
    }

    @Test
    void placingCreatesThePlacedOrderWithTheFullSnapshotAndConvertsTheCart() {
        var customer = UUID.randomUUID();
        fillCart(customer, large, 2);
        var quote = quote(customer, near());

        var order = place(customer, near(), quote.total());

        assertThat(order.status()).isEqualTo(OrderStatus.PLACED);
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
        fillCart(customer, regular, 1);
        seed.setProductPrice(riz, 3000);
        var quote = quote(customer, near());

        var order = place(customer, near(), quote.total());

        assertThat(order.lines().get(0).unitPrice()).isEqualTo(xof(3000));
        assertThat(order.quote().subtotal()).isEqualTo(xof(3000));
    }

    @Test
    void aStaleTotalCreatesNothingAndCarriesTheFreshAmounts() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 1);
        var quote = quote(customer, near());
        seed.setProductPrice(riz, 3000);

        var thrown = catchThrowableOf(() -> place(customer, near(), quote.total()));

        assertThat(thrown).isInstanceOf(ConflictException.class);
        var conflict = (ConflictException) thrown;
        assertThat(conflict.code()).isEqualTo("TOTAL_CHANGED");
        assertThat(conflict.properties()).containsKeys("subtotal", "deliveryFee", "commission", "total", "currency");
        assertThat(conflict.properties().get("subtotal")).isEqualTo(3000L);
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
        fillCart(customer, regular, 1);
        var quote = quote(customer, near());
        seed.setLocationStatus(location, "CLOSED");

        assertThatThrownBy(() -> place(customer, near(), quote.total())).isInstanceOf(DomainException.class);
        assertThat(seed.activeCartCount(customer)).isEqualTo(1);
    }

    @Test
    void placingIsRefusedForAnAddressOutsideTheRadius() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 1);

        assertThatThrownBy(() -> place(customer, oneOff(13.2), xof(1000))).isInstanceOf(DomainException.class);
        assertThat(seed.activeCartCount(customer)).isEqualTo(1);
    }

    @Test
    void placingIsRefusedWhenALinesOptionSelectionBecameInvalid() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 1);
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
        fillCart(customer, regular, 1);
        var foreign = addresses.create(stranger, "Elsewhere", GeoPoint.of(NEAR_LATITUDE, LONGITUDE), "green door", null);

        assertThatThrownBy(() -> quote(customer, new DeliveryChoice(foreign.id(), null, null, null, null, null)))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> quote(customer, new DeliveryChoice(UUID.randomUUID(), null, null, null, null, null)))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> quote(customer, new DeliveryChoice(foreign.id(), NEAR_LATITUDE, LONGITUDE, "blue gate", null, null)))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> quote(customer, new DeliveryChoice(null, null, null, null, null, null)))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> quote(customer, new DeliveryChoice(null, NEAR_LATITUDE, null, "blue gate", null, null)))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aCartThatChangedWhilePlacingIsAConflictAndLeavesNoOrder() {
        var customer = UUID.randomUUID();
        fillCart(customer, regular, 1);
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
        fillCart(customer, large, 1);
        var saved = addresses.create(customer, "Home", GeoPoint.of(NEAR_LATITUDE, LONGITUDE), "blue gate near Total", "call on arrival");
        var choice = new DeliveryChoice(saved.id(), null, null, null, null, null);
        var quote = quote(customer, choice);
        var order = place(customer, choice, quote.total());

        seed.setProductPrice(riz, 9999);
        seed.setProductStatus(riz, "INACTIVE");
        addresses.update(customer, saved.id(), "Work", GeoPoint.of(12.9, -8.5), "somewhere else", null);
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
        fillCart(customer, regular, 1);
        var order = place(customer, near(), quote(customer, near()).total());

        assertThatThrownBy(() -> asCustomer(stranger, () -> orders.cancel(stranger, order.id())))
            .isInstanceOf(ResourceNotFoundException.class);
        var cancelled = asCustomer(customer, () -> orders.cancel(customer, order.id()));
        assertThat(cancelled.status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(cancelled.cancelledAt()).isNotNull();
        assertThatThrownBy(() -> asCustomer(customer, () -> orders.cancel(customer, order.id())))
            .isInstanceOf(ConflictException.class);
        assertThat(asCustomer(customer, () -> orders.get(customer, order.id())).status()).isEqualTo(OrderStatus.CANCELLED);
    }

    @Test
    void ordersAreListedNewestFirstPagedAndOnlyForTheirOwner() {
        var customer = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var references = new ArrayList<String>();
        for (int i = 0; i < 3; i++) {
            fillCart(customer, regular, 1);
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
        fillCart(owner, regular, 1);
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
        fillCart(customer, regular, 1);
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
            OrderPricing.quote(xof(2500), quote.distanceMeters(), CONFIG), List.of(line));
    }

    private static Throwable catchThrowableOf(Runnable action) {
        try {
            action.run();
        } catch (RuntimeException e) {
            return e;
        }
        throw new AssertionError("expected an exception");
    }
}
```
`OrderReferenceRetryIntegrationTests.java`:
```java
package com.amansi.cartordering.application;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.util.List;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.function.Supplier;
import java.util.random.RandomGenerator;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class OrderReferenceRetryIntegrationTests {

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

    static class ScriptedRandom implements RandomGenerator {

        private static final int[] SCRIPT = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1};
        private final AtomicInteger position = new AtomicInteger();

        @Override
        public long nextLong() {
            return 0;
        }

        @Override
        public int nextInt(int bound) {
            return SCRIPT[position.getAndIncrement() % SCRIPT.length];
        }
    }

    @TestConfiguration
    static class ScriptedReferences {

        @Bean
        @Primary
        RandomGenerator scriptedRandom() {
            return new ScriptedRandom();
        }
    }

    @Autowired
    OrderService orders;

    @Autowired
    CartService carts;

    StorefrontSeed seed;
    UUID business;
    UUID location;
    UUID product;

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        product = seed.product(business, seed.category("Mains", "ACTIVE"), "Attieke", 1500, "ACTIVE");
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

    private String placeOrder(UUID customer) {
        var choice = new DeliveryChoice(null, 12.6968, -8.0029, "blue gate near Total", null, null);
        asCustomer(customer, () -> carts.addItem(customer, location, product, List.of(), 1));
        var total = asCustomer(customer, () -> orders.quote(customer, choice)).total();
        return asCustomer(customer, () -> orders.place(customer, choice, total)).reference();
    }

    @Test
    void aCollidingReferenceIsRegeneratedAndBothOrdersAreCreated() {
        var first = placeOrder(UUID.randomUUID());
        var second = placeOrder(UUID.randomUUID());

        assertThat(first).isEqualTo("AMS-AAAAAAAA");
        assertThat(second).isEqualTo("AMS-BBBBBBBB");
    }
}
```
(The scripted source returns 0 for the first eight draws (first order), 0 again for the next eight (the second order's first attempt, which collides with the first), then 1 for the eight after that, so the second order ends up with `AMS-BBBBBBBB`.)

- [ ] **Step 3: Run the tests to verify they fail**

Run: `./mvnw -o test -Dtest='OrderServiceIntegrationTests,OrderReferenceRetryIntegrationTests'`
Expected: compilation FAIL (`OrderService`, `OrderTransactions`, `DeliveryChoice`, `CheckoutQuote` do not exist).

- [ ] **Step 4: Write the application layer**

`PricingConfiguration.java`:
```java
package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.PricingConfig;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.security.SecureRandom;
import java.util.random.RandomGenerator;

@Configuration
class PricingConfiguration {

    @Bean
    PricingConfig pricingConfig(
            @Value("${amansi.pricing.delivery-base-fee:500}") long deliveryBaseFee,
            @Value("${amansi.pricing.delivery-fee-per-km:100}") long deliveryFeePerKm,
            @Value("${amansi.pricing.delivery-max-fee:3000}") long deliveryMaxFee,
            @Value("${amansi.pricing.commission-rate-basis-points:1500}") int commissionRateBasisPoints) {
        return new PricingConfig(deliveryBaseFee, deliveryFeePerKm, deliveryMaxFee, commissionRateBasisPoints);
    }

    @Bean
    RandomGenerator orderReferenceRandom() {
        return new SecureRandom();
    }
}
```

`DeliveryChoice.java`:
```java
package com.amansi.cartordering.application;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record DeliveryChoice(
    @Nullable UUID addressId,
    @Nullable Double latitude,
    @Nullable Double longitude,
    @Nullable String landmark,
    @Nullable String label,
    @Nullable String deliveryNote) {
}
```

`CheckoutQuote.java`:
```java
package com.amansi.cartordering.application;

import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

public record CheckoutQuote(
    Money subtotal,
    Money deliveryFee,
    Money commission,
    Money total,
    long distanceMeters,
    boolean canOrder,
    @Nullable String cannotOrderReason) {

    public static CheckoutQuote unavailable(String reason) {
        var zero = Money.zero(CurrencyCode.XOF);
        return new CheckoutQuote(zero, zero, zero, zero, 0, false, reason);
    }
}
```

`OrderTransactions.java`:
```java
package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.CartRepository;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderDraft;
import com.amansi.cartordering.domain.OrderReference;
import com.amansi.cartordering.domain.OrderRepository;
import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import java.util.random.RandomGenerator;

@Service
public class OrderTransactions {

    private static final int MAX_REFERENCE_ATTEMPTS = 5;

    private final CartRepository carts;
    private final OrderRepository orders;
    private final Clock clock;
    private final RandomGenerator random;

    public OrderTransactions(CartRepository carts, OrderRepository orders, Clock clock, RandomGenerator random) {
        this.carts = carts;
        this.orders = orders;
        this.clock = clock;
        this.random = random;
    }

    @Transactional
    @CustomerScoped
    public Order place(UUID customerId, UUID cartId, Instant cartUpdatedAt, OrderDraft draft) {
        carts.lockCartsOf(customerId);
        var cart = carts.findActiveByCustomerId(customerId)
            .orElseThrow(() -> new DomainException("cannot place the order: EMPTY_CART"));
        if (!cart.id().equals(cartId) || !cart.updatedAt().equals(cartUpdatedAt)) {
            throw new ConflictException("the cart changed while the order was being placed", "CART_CHANGED", Map.of());
        }
        var now = clock.instant();
        for (int attempt = 0; attempt < MAX_REFERENCE_ATTEMPTS; attempt++) {
            var order = Order.place(draft, OrderReference.generate(random), now);
            if (orders.insert(order)) {
                cart.markConverted(now);
                carts.save(cart);
                return order;
            }
        }
        throw new IllegalStateException("could not generate a unique order reference");
    }

    @Transactional
    @CustomerScoped
    public Order cancel(UUID customerId, UUID orderId) {
        carts.lockCartsOf(customerId);
        var order = orders.findByIdAndCustomerId(orderId, customerId)
            .orElseThrow(() -> new ResourceNotFoundException("order not found"));
        order.cancel(clock.instant());
        orders.update(order);
        return order;
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    @CustomerScoped
    public Page<Order> list(UUID customerId, PageRequest pageRequest) {
        return orders.findByCustomerId(customerId, pageRequest);
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    @CustomerScoped
    public Order get(UUID customerId, UUID orderId) {
        return orders.findByIdAndCustomerId(orderId, customerId)
            .orElseThrow(() -> new ResourceNotFoundException("order not found"));
    }
}
```

`OrderService.java`:
```java
package com.amansi.cartordering.application;

import com.amansi.addressesgeo.application.AddressQueryService;
import com.amansi.cartordering.application.CartView.LineView;
import com.amansi.cartordering.domain.Cart;
import com.amansi.cartordering.domain.DeliveryAddress;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderDraft;
import com.amansi.cartordering.domain.OrderLine;
import com.amansi.cartordering.domain.OrderLineOption;
import com.amansi.cartordering.domain.OrderPricing;
import com.amansi.cartordering.domain.OrderQuote;
import com.amansi.cartordering.domain.PricingConfig;
import com.amansi.catalog.application.StorefrontMenuQueryService;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicProduct;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService.PublicLocation;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Service
public class OrderService {

    private record Priced(
        Cart cart, DeliveryAddress delivery, Optional<PublicLocation> location, List<LineView> lines,
        OrderQuote quote, @Nullable String reason) {
    }

    private final CartTransactions cartTransactions;
    private final OrderTransactions transactions;
    private final StorefrontLocationQueryService locations;
    private final StorefrontMenuQueryService menus;
    private final AddressQueryService addresses;
    private final PricingConfig pricing;

    public OrderService(
            CartTransactions cartTransactions, OrderTransactions transactions, StorefrontLocationQueryService locations,
            StorefrontMenuQueryService menus, AddressQueryService addresses, PricingConfig pricing) {
        this.cartTransactions = cartTransactions;
        this.transactions = transactions;
        this.locations = locations;
        this.menus = menus;
        this.addresses = addresses;
        this.pricing = pricing;
    }

    public CheckoutQuote quote(UUID customerId, DeliveryChoice choice) {
        var delivery = resolve(customerId, choice);
        return price(customerId, delivery)
            .map(priced -> new CheckoutQuote(
                priced.quote().subtotal(), priced.quote().deliveryFee(), priced.quote().commission(),
                priced.quote().total(), priced.quote().distanceMeters(), priced.reason() == null, priced.reason()))
            .orElseGet(() -> CheckoutQuote.unavailable("EMPTY_CART"));
    }

    public Order place(UUID customerId, DeliveryChoice choice, Money expectedTotal) {
        var delivery = resolve(customerId, choice);
        var priced = price(customerId, delivery)
            .orElseThrow(() -> new DomainException("cannot place the order: EMPTY_CART"));
        if (priced.reason() != null) {
            throw new DomainException("cannot place the order: " + priced.reason());
        }
        var quote = priced.quote();
        if (!quote.total().equals(expectedTotal)) {
            throw new ConflictException("the total has changed", "TOTAL_CHANGED", Map.of(
                "subtotal", quote.subtotal().amountMinorUnits(),
                "deliveryFee", quote.deliveryFee().amountMinorUnits(),
                "commission", quote.commission().amountMinorUnits(),
                "total", quote.total().amountMinorUnits(),
                "currency", quote.total().currency().name()));
        }
        var location = priced.location().orElseThrow();
        var draft = new OrderDraft(
            customerId, priced.cart().businessId(), priced.cart().locationId(), location.businessDisplayName(),
            location.name(), delivery, quote, orderLinesOf(priced.lines()));
        return transactions.place(customerId, priced.cart().id(), priced.cart().updatedAt(), draft);
    }

    public Page<Order> list(UUID customerId, PageRequest pageRequest) {
        return transactions.list(customerId, pageRequest);
    }

    public Order get(UUID customerId, UUID orderId) {
        return transactions.get(customerId, orderId);
    }

    public Order cancel(UUID customerId, UUID orderId) {
        return transactions.cancel(customerId, orderId);
    }

    private DeliveryAddress resolve(UUID customerId, DeliveryChoice choice) {
        if (choice.addressId() != null) {
            if (choice.latitude() != null || choice.longitude() != null || choice.landmark() != null
                    || choice.label() != null || choice.deliveryNote() != null) {
                throw new IllegalArgumentException("give either a saved address or a delivery pin, not both");
            }
            var saved = addresses.find(customerId, choice.addressId())
                .orElseThrow(() -> new ResourceNotFoundException("address not found"));
            return new DeliveryAddress(
                GeoPoint.of(saved.latitude(), saved.longitude()), saved.landmark(), saved.label(), saved.deliveryNote());
        }
        if (choice.latitude() == null || choice.longitude() == null || choice.landmark() == null) {
            throw new IllegalArgumentException("give a saved address or a delivery pin with a landmark");
        }
        return new DeliveryAddress(
            GeoPoint.of(choice.latitude(), choice.longitude()), choice.landmark(), choice.label(), choice.deliveryNote());
    }

    private Optional<Priced> price(UUID customerId, DeliveryAddress delivery) {
        return cartTransactions.findActive(customerId).map(cart -> {
            var location = locations.find(cart.locationId(), delivery.pin());
            var products = CartPricing.productsOf(menus.menuOf(cart.businessId()));
            var lines = cart.lines().stream().map(line -> CartPricing.lineView(line, products)).toList();
            var subtotal = lines.stream()
                .filter(LineView::available)
                .map(LineView::lineTotal)
                .reduce(Money.zero(CurrencyCode.XOF), Money::add);
            var distance = location.map(found -> found.distanceMeters() == null ? 0.0 : found.distanceMeters()).orElse(0.0);
            var quote = OrderPricing.quote(subtotal, distance, pricing);
            return new Priced(cart, delivery, location, lines, quote, reasonFor(location, lines, products));
        });
    }

    private static @Nullable String reasonFor(
            Optional<PublicLocation> location, List<LineView> lines, Map<UUID, PublicProduct> products) {
        if (location.isEmpty()) {
            return "RESTAURANT_UNAVAILABLE";
        }
        if (!location.get().canOrder()) {
            return location.get().cannotOrderReason();
        }
        if (lines.stream().anyMatch(line -> !line.available())) {
            return "UNAVAILABLE_ITEMS";
        }
        for (var line : lines) {
            var product = products.get(line.productId());
            try {
                CartPricing.specOf(product).unitPriceFor(
                    new LinkedHashSet<>(line.options().stream().map(CartView.OptionView::id).toList()));
            } catch (IllegalArgumentException invalid) {
                return "INVALID_OPTIONS";
            }
        }
        return null;
    }

    private static List<OrderLine> orderLinesOf(List<LineView> lines) {
        return lines.stream()
            .map(line -> OrderLine.of(
                line.productId(), line.productName(), line.currentUnitPrice(), line.quantity(),
                line.options().stream()
                    .map(option -> new OrderLineOption(option.id(), option.name(), option.priceDelta()))
                    .toList()))
            .toList();
    }
}
```

- [ ] **Step 5: Run the tests to verify they pass, three times for the concurrency tests, and the regression set**

Run: `./mvnw -o test -Dtest='OrderServiceIntegrationTests,OrderReferenceRetryIntegrationTests,CartServiceIntegrationTests,OrderRepositoryIntegrationTests,ModularityTests'`
Then: `for i in 1 2 3; do ./mvnw -o test -Dtest=OrderServiceIntegrationTests || break; done`
Expected: PASS every time. The parallel-placement test must be stable, not lucky.

- [ ] **Step 6: Commit**

```bash
git add src/main src/test
git commit -m "feat: order service with a two-step checkout, an atomic placement and customer-scoped order reads"
```

---

### Task 6: The HTTP API

**Files:**
- Create: `backend/src/main/java/com/amansi/cartordering/interfaces/CheckoutRequest.java`, `CheckoutQuoteResponse.java`, `OrderResponse.java`, `CheckoutController.java`, `OrderController.java`
- Test: `backend/src/test/java/com/amansi/cartordering/interfaces/OrderControllerIntegrationTests.java`

**Interfaces:**
- Consumes: `OrderService`, `CheckoutQuote`, `DeliveryChoice` (Task 5); `Order`; `CartResponse.Price` (same package; `Price.from(Money)` is package-private); `Page`, `PageRequest`; `AuthenticatedActorContext`.
- Produces: `POST /api/v1/customer/checkout/quote`, `POST /api/v1/customer/orders`, `GET /api/v1/customer/orders`, `GET /api/v1/customer/orders/{orderId}`, `POST /api/v1/customer/orders/{orderId}/cancel`.

- [ ] **Step 1: Write the failing test**

```java
package com.amansi.cartordering.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.UUID;
import java.util.regex.Pattern;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.matchesPattern;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@Testcontainers
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class OrderControllerIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @Container
    static GenericContainer<?> redis = new GenericContainer<>(DockerImageName.parse("redis:7-alpine"))
        .withExposedPorts(6379);

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
        registry.add("spring.data.redis.host", redis::getHost);
        registry.add("spring.data.redis.port", () -> redis.getMappedPort(6379));
    }

    @TestConfiguration
    static class FixedNoon {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(Instant.parse("2026-09-26T12:00:00Z"), ZoneOffset.UTC);
        }
    }

    private static final String CART = "/api/v1/customer/cart";
    private static final String QUOTE = "/api/v1/customer/checkout/quote";
    private static final String ORDERS = "/api/v1/customer/orders";
    private static final Pattern ORDER_ID = Pattern.compile("\"id\"\\s*:\\s*\"([0-9a-f-]{36})\"");
    private static final Pattern TOTAL = Pattern.compile("\"total\"\\s*:\\s*\\{\\s*\"amountMinorUnits\"\\s*:\\s*(\\d+)");
    private static final String ONE_OFF = "\"latitude\":12.6968,\"longitude\":-8.0029,\"landmark\":\"blue gate near Total\"";

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    StorefrontSeed seed;
    String customerToken;
    String otherCustomerToken;
    UUID business;
    UUID location;
    UUID riz;
    UUID regular;

    private String tokenFor(ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(UUID.randomUUID(), type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        customerToken = tokenFor(ActorType.CUSTOMER);
        otherCustomerToken = tokenFor(ActorType.CUSTOMER);
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        var category = seed.category("Mains", "ACTIVE");
        riz = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        var size = seed.optionGroup(business, riz, "Size", true, 1, 1, 1);
        regular = seed.option(business, size, "Regular", 0, 1);
    }

    private void fillCart(String token, int quantity) throws Exception {
        mockMvc.perform(post(CART + "/items").header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"locationId\":\"%s\",\"productId\":\"%s\",\"optionIds\":[\"%s\"],\"quantity\":%d}"
                    .formatted(location, riz, regular, quantity)))
            .andExpect(status().isCreated());
    }

    private long quotedTotal(String token) throws Exception {
        var body = mockMvc.perform(post(QUOTE).header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON).content("{" + ONE_OFF + "}"))
            .andExpect(status().isOk())
            .andReturn().getResponse().getContentAsString();
        var matcher = TOTAL.matcher(body);
        assertThat(matcher.find()).isTrue();
        return Long.parseLong(matcher.group(1));
    }

    private static String placeBody(String address, long total) {
        return "{%s,\"expectedTotal\":{\"amountMinorUnits\":%d,\"currency\":\"XOF\"}}".formatted(address, total);
    }

    private MvcResult place(String token, long total) throws Exception {
        return mockMvc.perform(post(ORDERS).header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, total)))
            .andExpect(status().isCreated())
            .andReturn();
    }

    private String orderId(MvcResult result) throws Exception {
        var matcher = ORDER_ID.matcher(result.getResponse().getContentAsString());
        assertThat(matcher.find()).isTrue();
        return matcher.group(1);
    }

    @Test
    void everyRouteRequiresACustomerToken() throws Exception {
        var vendorToken = tokenFor(ActorType.VENDOR_STAFF);
        var id = UUID.randomUUID();
        var body = "{" + ONE_OFF + "}";

        mockMvc.perform(post(QUOTE).contentType(MediaType.APPLICATION_JSON).content(body)).andExpect(status().isUnauthorized());
        mockMvc.perform(post(QUOTE).header("Authorization", vendorToken).contentType(MediaType.APPLICATION_JSON).content(body))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(post(ORDERS).contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, 1)))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(post(ORDERS).header("Authorization", vendorToken).contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, 1)))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(get(ORDERS)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(ORDERS).header("Authorization", vendorToken)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(ORDERS + "/" + id)).andExpect(status().isUnauthorized());
        mockMvc.perform(post(ORDERS + "/" + id + "/cancel")).andExpect(status().isUnauthorized());
        mockMvc.perform(post(ORDERS + "/" + id + "/cancel").header("Authorization", vendorToken)).andExpect(status().isUnauthorized());
    }

    @Test
    void theQuoteShowsTheSubtotalFeeCommissionAndTotal() throws Exception {
        fillCart(customerToken, 2);

        mockMvc.perform(post(QUOTE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{" + ONE_OFF + "}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.subtotal.amountMinorUnits").value(5000))
            .andExpect(jsonPath("$.subtotal.currency").value("XOF"))
            .andExpect(jsonPath("$.commission.amountMinorUnits").value(750))
            .andExpect(jsonPath("$.deliveryFee.amountMinorUnits").isNumber())
            .andExpect(jsonPath("$.total.amountMinorUnits").isNumber())
            .andExpect(jsonPath("$.distanceMeters").isNumber())
            .andExpect(jsonPath("$.canOrder").value(true))
            .andExpect(jsonPath("$.customerId").doesNotExist());
    }

    @Test
    void aQuoteForAnEmptyCartCannotBeOrdered() throws Exception {
        mockMvc.perform(post(QUOTE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{" + ONE_OFF + "}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.canOrder").value(false))
            .andExpect(jsonPath("$.cannotOrderReason").value("EMPTY_CART"))
            .andExpect(jsonPath("$.total.amountMinorUnits").value(0));
    }

    @Test
    void placingReturns201WithTheOrderAndTheCartIsConverted() throws Exception {
        fillCart(customerToken, 2);
        var total = quotedTotal(customerToken);

        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, total)))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.reference").value(matchesPattern("AMS-[A-Z2-9]{8}")))
            .andExpect(jsonPath("$.status").value("PLACED"))
            .andExpect(jsonPath("$.business.displayName").value("Chez Awa"))
            .andExpect(jsonPath("$.location.name").value("Awa Hamdallaye"))
            .andExpect(jsonPath("$.delivery.landmark").value("blue gate near Total"))
            .andExpect(jsonPath("$.lines.length()").value(1))
            .andExpect(jsonPath("$.lines[0].productName").value("Riz gras"))
            .andExpect(jsonPath("$.lines[0].quantity").value(2))
            .andExpect(jsonPath("$.lines[0].lineTotal.amountMinorUnits").value(5000))
            .andExpect(jsonPath("$.subtotal.amountMinorUnits").value(5000))
            .andExpect(jsonPath("$.commission.amountMinorUnits").value(750))
            .andExpect(jsonPath("$.commissionRateBasisPoints").value(1500))
            .andExpect(jsonPath("$.total.amountMinorUnits").value(total))
            .andExpect(jsonPath("$.placedAt").exists())
            .andExpect(jsonPath("$.cancelledAt").doesNotExist())
            .andExpect(jsonPath("$.customerId").doesNotExist());

        mockMvc.perform(get(CART).header("Authorization", customerToken))
            .andExpect(jsonPath("$.lines.length()").value(0));
    }

    @Test
    void aStaleTotalIsAConflictWithTheFreshAmounts() throws Exception {
        fillCart(customerToken, 1);
        var total = quotedTotal(customerToken);
        seed.setProductPrice(riz, 3000);

        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, total)))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TOTAL_CHANGED"))
            .andExpect(jsonPath("$.subtotal").value(3000))
            .andExpect(jsonPath("$.total").isNumber())
            .andExpect(jsonPath("$.currency").value("XOF"));
        mockMvc.perform(get(CART).header("Authorization", customerToken))
            .andExpect(jsonPath("$.lines.length()").value(1));
        mockMvc.perform(get(ORDERS).header("Authorization", customerToken))
            .andExpect(jsonPath("$.items.length()").value(0));
    }

    @Test
    void placingWithAnEmptyCartOrAClosedRestaurantIsUnprocessable() throws Exception {
        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, 1000)))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.code").value("DOMAIN_RULE_VIOLATED"))
            .andExpect(jsonPath("$.detail").value(containsString("EMPTY_CART")));

        fillCart(customerToken, 1);
        var total = quotedTotal(customerToken);
        seed.setLocationStatus(location, "CLOSED");
        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, total)))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.detail").value(containsString("LOCATION_CLOSED")));
    }

    @Test
    void anAddressOutsideTheRadiusIsUnprocessable() throws Exception {
        fillCart(customerToken, 1);

        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(placeBody("\"latitude\":13.2,\"longitude\":-8.0029,\"landmark\":\"far away place\"", 1000)))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.detail").value(containsString("OUTSIDE_DELIVERY_AREA")));
    }

    @Test
    void invalidRequestBodiesAreBadRequests() throws Exception {
        fillCart(customerToken, 1);
        var bad = new String[] {
            "{\"latitude\":12.6968,\"longitude\":-8.0029,\"landmark\":\"ab\",\"expectedTotal\":{\"amountMinorUnits\":1000,\"currency\":\"XOF\"}}",
            "{\"latitude\":91,\"longitude\":-8.0029,\"landmark\":\"blue gate\",\"expectedTotal\":{\"amountMinorUnits\":1000,\"currency\":\"XOF\"}}",
            "{\"latitude\":12.6968,\"landmark\":\"blue gate\",\"expectedTotal\":{\"amountMinorUnits\":1000,\"currency\":\"XOF\"}}",
            "{\"addressId\":\"%s\",\"latitude\":12.6968,\"longitude\":-8.0029,\"landmark\":\"blue gate\",\"expectedTotal\":{\"amountMinorUnits\":1000,\"currency\":\"XOF\"}}".formatted(UUID.randomUUID()),
            "{\"expectedTotal\":{\"amountMinorUnits\":1000,\"currency\":\"XOF\"}}",
            "{" + ONE_OFF + "}",
            "{" + ONE_OFF + ",\"expectedTotal\":{\"amountMinorUnits\":-5,\"currency\":\"XOF\"}}",
            "{" + ONE_OFF + ",\"expectedTotal\":{\"amountMinorUnits\":1000,\"currency\":\"EUR-X\"}}",
            "{" + ONE_OFF + ",\"expectedTotal\":{\"currency\":\"XOF\"}}",
            "{not json"
        };

        for (var json : bad) {
            mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                    .contentType(MediaType.APPLICATION_JSON).content(json))
                .andExpect(status().isBadRequest());
        }
        mockMvc.perform(post(ORDERS).header("Authorization", customerToken).contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isBadRequest());
        mockMvc.perform(get(ORDERS).header("Authorization", customerToken))
            .andExpect(jsonPath("$.items.length()").value(0));
    }

    @Test
    void aForeignOrMissingSavedAddressIsNotFound() throws Exception {
        fillCart(customerToken, 1);

        mockMvc.perform(post(QUOTE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{\"addressId\":\"%s\"}".formatted(UUID.randomUUID())))
            .andExpect(status().isNotFound());
    }

    @Test
    void bodyFieldsThatAreNotPartOfTheRequestAreIgnored() throws Exception {
        fillCart(customerToken, 1);
        var total = quotedTotal(customerToken);
        var json = "{%s,\"expectedTotal\":{\"amountMinorUnits\":%d,\"currency\":\"XOF\"},\"customerId\":\"%s\",\"status\":\"CANCELLED\",\"total\":{\"amountMinorUnits\":1,\"currency\":\"XOF\"}}"
            .formatted(ONE_OFF, total, UUID.randomUUID());

        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(json))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.status").value("PLACED"))
            .andExpect(jsonPath("$.total.amountMinorUnits").value(total));
        mockMvc.perform(get(ORDERS).header("Authorization", otherCustomerToken))
            .andExpect(jsonPath("$.items.length()").value(0));
    }

    @Test
    void ordersAreListedReadAndCancelledByTheirOwner() throws Exception {
        fillCart(customerToken, 1);
        var first = orderId(place(customerToken, quotedTotal(customerToken)));
        fillCart(customerToken, 1);
        var second = orderId(place(customerToken, quotedTotal(customerToken)));

        mockMvc.perform(get(ORDERS).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(2))
            .andExpect(jsonPath("$.items.length()").value(2))
            .andExpect(jsonPath("$.items[0].id").value(second))
            .andExpect(jsonPath("$.items[1].id").value(first));
        mockMvc.perform(get(ORDERS).param("size", "1").header("Authorization", customerToken))
            .andExpect(jsonPath("$.items.length()").value(1))
            .andExpect(jsonPath("$.size").value(1))
            .andExpect(jsonPath("$.total").value(2));
        mockMvc.perform(get(ORDERS).param("size", "1000").header("Authorization", customerToken))
            .andExpect(jsonPath("$.size").value(50));
        mockMvc.perform(get(ORDERS + "/" + first).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.id").value(first))
            .andExpect(jsonPath("$.lines.length()").value(1));

        mockMvc.perform(post(ORDERS + "/" + first + "/cancel").header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("CANCELLED"))
            .andExpect(jsonPath("$.cancelledAt").exists());
        mockMvc.perform(post(ORDERS + "/" + first + "/cancel").header("Authorization", customerToken))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("CONFLICT"));
    }

    @Test
    void invalidPagingIsABadRequest() throws Exception {
        mockMvc.perform(get(ORDERS).param("page", "-1").header("Authorization", customerToken)).andExpect(status().isBadRequest());
        mockMvc.perform(get(ORDERS).param("size", "0").header("Authorization", customerToken)).andExpect(status().isBadRequest());
    }

    @Test
    void aForeignOrderAndAMissingOrderGetTheSameNotFound() throws Exception {
        fillCart(customerToken, 1);
        var mine = orderId(place(customerToken, quotedTotal(customerToken)));
        var missing = UUID.randomUUID().toString();

        for (var id : new String[] {mine, missing}) {
            mockMvc.perform(get(ORDERS + "/" + id).header("Authorization", otherCustomerToken))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
            mockMvc.perform(post(ORDERS + "/" + id + "/cancel").header("Authorization", otherCustomerToken))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
        }
        mockMvc.perform(get(ORDERS + "/" + mine).header("Authorization", customerToken))
            .andExpect(jsonPath("$.status").value("PLACED"));
    }
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `./mvnw -o test -Dtest=OrderControllerIntegrationTests`
Expected: FAIL (the routes do not exist: 404 or 401).

- [ ] **Step 3: Write the requests, responses and controllers**

`CheckoutRequest.java`:
```java
package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.DeliveryChoice;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record CheckoutRequest(
    @Nullable UUID addressId,
    @Nullable Double latitude,
    @Nullable Double longitude,
    @Nullable String landmark,
    @Nullable String label,
    @Nullable String deliveryNote,
    @Nullable @Valid ExpectedTotal expectedTotal) {

    public record ExpectedTotal(@NotNull Long amountMinorUnits, @NotNull String currency) {

        Money toMoney() {
            return Money.of(amountMinorUnits, CurrencyCode.valueOf(currency));
        }
    }

    DeliveryChoice toChoice() {
        return new DeliveryChoice(addressId, latitude, longitude, landmark, label, deliveryNote);
    }

    Money requiredExpectedTotal() {
        if (expectedTotal == null) {
            throw new IllegalArgumentException("expectedTotal is required");
        }
        return expectedTotal.toMoney();
    }
}
```

`CheckoutQuoteResponse.java`:
```java
package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.CheckoutQuote;
import com.amansi.cartordering.interfaces.CartResponse.Price;
import org.jspecify.annotations.Nullable;

public record CheckoutQuoteResponse(
    Price subtotal,
    Price deliveryFee,
    Price commission,
    Price total,
    long distanceMeters,
    boolean canOrder,
    @Nullable String cannotOrderReason) {

    static CheckoutQuoteResponse from(CheckoutQuote quote) {
        return new CheckoutQuoteResponse(
            Price.from(quote.subtotal()), Price.from(quote.deliveryFee()), Price.from(quote.commission()),
            Price.from(quote.total()), quote.distanceMeters(), quote.canOrder(), quote.cannotOrderReason());
    }
}
```

`OrderResponse.java`:
```java
package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.interfaces.CartResponse.Price;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record OrderResponse(
    UUID id,
    String reference,
    String status,
    Business business,
    Location location,
    Delivery delivery,
    List<Line> lines,
    Price subtotal,
    Price deliveryFee,
    Price commission,
    int commissionRateBasisPoints,
    Price total,
    Instant placedAt,
    @Nullable Instant cancelledAt) {

    public record Business(UUID id, String displayName) {
    }

    public record Location(UUID id, String name) {
    }

    public record Delivery(
        double latitude, double longitude, String landmark, @Nullable String label, @Nullable String note,
        long distanceMeters) {
    }

    public record Option(UUID id, String name, Price priceDelta) {
    }

    public record Line(
        UUID id, UUID productId, String productName, List<Option> options, int quantity, Price unitPrice,
        Price lineTotal) {
    }

    public static OrderResponse from(Order order) {
        var quote = order.quote();
        var delivery = order.delivery();
        return new OrderResponse(
            order.id(), order.reference(), order.status().name(),
            new Business(order.businessId(), order.businessDisplayName()),
            new Location(order.locationId(), order.locationName()),
            new Delivery(
                delivery.pin().latitude(), delivery.pin().longitude(), delivery.landmark(), delivery.label(),
                delivery.note(), quote.distanceMeters()),
            order.lines().stream()
                .map(line -> new Line(
                    line.id(), line.productId(), line.productName(),
                    line.options().stream()
                        .map(option -> new Option(option.optionId(), option.optionName(), Price.from(option.priceDelta())))
                        .toList(),
                    line.quantity(), Price.from(line.unitPrice()), Price.from(line.lineTotal())))
                .toList(),
            Price.from(quote.subtotal()), Price.from(quote.deliveryFee()), Price.from(quote.commission()),
            quote.commissionRateBasisPoints(), Price.from(quote.total()), order.placedAt(), order.cancelledAt());
    }
}
```

`CheckoutController.java`:
```java
package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.OrderService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/checkout")
public class CheckoutController {

    private final OrderService service;

    public CheckoutController(OrderService service) {
        this.service = service;
    }

    @PostMapping("/quote")
    public CheckoutQuoteResponse quote(@Valid @RequestBody CheckoutRequest request) {
        return CheckoutQuoteResponse.from(service.quote(currentCustomerId(), request.toChoice()));
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
```

`OrderController.java`:
```java
package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.OrderService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/orders")
public class OrderController {

    private static final int MAX_PAGE_SIZE = 50;

    private final OrderService service;

    public OrderController(OrderService service) {
        this.service = service;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public OrderResponse place(@Valid @RequestBody CheckoutRequest request) {
        return OrderResponse.from(service.place(currentCustomerId(), request.toChoice(), request.requiredExpectedTotal()));
    }

    @GetMapping
    public Page<OrderResponse> list(
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.list(currentCustomerId(), PageRequest.of(page, size, MAX_PAGE_SIZE)).map(OrderResponse::from);
    }

    @GetMapping("/{orderId}")
    public OrderResponse get(@PathVariable UUID orderId) {
        return OrderResponse.from(service.get(currentCustomerId(), orderId));
    }

    @PostMapping("/{orderId}/cancel")
    public OrderResponse cancel(@PathVariable UUID orderId) {
        return OrderResponse.from(service.cancel(currentCustomerId(), orderId));
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
```

- [ ] **Step 4: Run the tests to verify they pass, plus the regression set**

Run: `./mvnw -o test -Dtest='OrderControllerIntegrationTests,CartControllerIntegrationTests,AddressControllerIntegrationTests,GlobalExceptionHandlerTests,ModularityTests'`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add src/main src/test
git commit -m "feat: checkout quote and customer order endpoints"
```

---

### Task 7: Documentation and full verification

**Files:**
- Modify: `docs/DOMAIN_MODEL.md` (§9 and §10)
- Modify: `docs/MULTI_TENANCY.md` (§7)
- Modify: `docs/PRODUCT_REQUIREMENTS.md` (§7 decisions table)

- [ ] **Step 1: Update `DOMAIN_MODEL.md` §9**

Directly after the paragraph that ends with `DeliveryTask reference, status, timestamps per status transition.`, add this paragraph exactly:
```
Order placement (confirmed 2026-09-26) is a two-step checkout. A quote prices the customer's cart
for a chosen delivery address (a saved address, or a one-off pin and landmark typed at checkout and
stored only inside the Order) and creates nothing. Placing the order carries the total the
customer saw; it is refused with a conflict if the current total differs, or if the cart changed
while placing. Placing re-checks that the Location can take the order (including the delivery
radius), that every line is still available, and that every line's option selection is still valid
against the current option rules, then creates the Order and converts the Cart in one transaction.
The Order snapshot holds the customer, Business and Location (with the restaurant and location
names), a human-readable reference (`AMS-` plus 8 characters), the delivery pin, landmark, label and
note, the distance, each line's product and option names and prices at placement, the menu
subtotal, the delivery fee, the commission amount and the rate used, and the total. Until the
payment and vendor slices exist an Order is created `PLACED` and the customer may cancel it while
it is `PLACED`.
```

- [ ] **Step 2: Update `DOMAIN_MODEL.md` §10**

Replace this exact text:
```
default rate for V1 is **15% per order** and is configuration, not a constant in code. An Order's
commission is computed using the CommissionRule effective **at order placement time** — later
rate changes never retroactively alter historical orders (mirrors the Catalog-snapshot
invariant in §9). **[OPEN: PRQ-24]** Which amounts the percentage applies to (item subtotal only,
or also the delivery fee), and how promotions affect the base, are not decided.
```
with:
```
default rate for V1 is **15% of the menu subtotal** (never of the delivery fee) and is
configuration, not a constant in code. The commission is **charged to the customer on top** of the
food and the delivery fee, rounded to the nearest whole XOF with halves up (751.5 becomes 752). An
Order's commission is computed using the CommissionRule effective **at order placement time** —
later rate changes never retroactively alter historical orders (mirrors the Catalog-snapshot
invariant in §9). **[OPEN]** How promotions affect the commission base is not decided (no
promotions exist yet).
```
Replace this exact text:
```
- **Vendor earnings** — what the Business earns from an Order after commission.
- **Driver earnings** — what the driver earns for a delivery. **[OPEN: PRQ-24]** the calculation
  rule is not decided.
```
with:
```
- **Vendor earnings** — what the Business earns from an Order: **100% of its menu subtotal** (the
  commission is charged to the customer, not deducted from the vendor).
- **Driver earnings** — what the driver earns for a delivery: **the delivery fee**.
```
Replace this exact text:
```
**Delivery fee (confirmed 2026-09-25).** The fee is platform-calculated and **distance-based**, not
flat-rate, and is computed at checkout from the pickup and delivery GeoPoints. Its parameters are
configuration. **[OPEN: PRQ-23]** The formula is not decided. Like commission, the fee charged is
a snapshot on the Order and never changes after placement.
```
with:
```
**Delivery fee and total (confirmed 2026-09-26).** The fee is platform-calculated and
**distance-based**: 500 XOF plus 100 XOF per kilometre, measured in a straight line between the
Location's pin and the delivery pin, in whole XOF (halves up), never above 3,000 XOF. Its
parameters are configuration. The customer pays the **menu subtotal + the delivery fee + the
commission**. Worked example: food 5,000 XOF, 6.4 km gives a delivery fee of 1,140 XOF, the 15%
commission is 750 XOF, and the customer pays 6,890 XOF; the restaurant earns 5,000, the driver
1,140 and Amansi 750. The fee and the commission are snapshots on the Order and never change after
placement.
```

- [ ] **Step 3: Update `MULTI_TENANCY.md` §7**

In the table, directly after the row that begins `| Cart, Cart line, Cart line option (customer-scoped access) |`, add:
```
| Order, Order line, Order line option (customer-scoped access) | Tenant-scoped (`business_id`, `location_id`) and customer-scoped (`customer_id`), exactly like the Cart: the standard tenant policy plus a customer policy keyed on `app.customer_id` set by `@CustomerScoped`; line and option rows follow their parent and must carry the same `business_id`. A vendor tenant sees only its own business's orders (the vendor's order actions arrive in a later slice) |
```
In the paragraph that begins `Customer-scoped access is a fourth scope`, replace the phrase `a cart at one restaurant today, orders across many restaurants later` with `a cart at one restaurant, and their orders across many restaurants` (the phrase may be split across a line break; keep the paragraph's wrapping tidy).

- [ ] **Step 4: Update `PRODUCT_REQUIREMENTS.md` §7**

Add a row to the confirmed-decisions table, after the "Cart" row:
```
| Order placement (confirmed 2026-09-26) | Two-step checkout: a quote for the chosen delivery address (saved, or a one-off pin and landmark stored only inside the order), then placing the order with the total the customer saw; refused if the total or the cart changed. The customer pays the menu subtotal + the delivery fee (500 XOF + 100 XOF per km in a straight line, capped at 3,000 XOF) + the 15% commission; the restaurant earns 100% of the subtotal, the driver the delivery fee, Amansi the commission. Placing re-checks the restaurant, the delivery radius, availability and option rules and converts the cart atomically; the order is an immutable snapshot with a random `AMS-` reference. The customer can list, read and cancel their orders while `PLACED`. Payment, the vendor's actions and earnings records are later slices. Implemented: `/api/v1/customer/checkout/quote` and `/api/v1/customer/orders`. |
```

- [ ] **Step 5: Run the complete backend suite**

Run: `./mvnw -o verify`
Then total the reports:
```bash
python3 - <<'PYEOF'
import glob,re
t=f=e=s=0
for p in glob.glob('target/surefire-reports/TEST-*.xml'):
    m=re.search(r'tests="(\d+)" errors="(\d+)" skipped="(\d+)" failures="(\d+)"',open(p).read(2000))
    if m:
        a,b,c,d=map(int,m.groups());t+=a;e+=b;s+=c;f+=d
print(t,"tests",f,"failures",e,"errors",s,"skipped")
PYEOF
```
Expected: `BUILD SUCCESS`, 0 failures, 0 errors. The Surefire "kill self fork JVM" line at shutdown is the existing container teardown noise.

- [ ] **Step 6: Commit**

```bash
git add ../docs
git commit -m "docs: record order placement, the money model and the order snapshot"
```

---

## Self-Review

**Spec coverage**

| Spec requirement | Task |
|---|---|
| Money rules as integer formulas, configuration | 1, 5 |
| Order aggregate, snapshot, statuses, reference | 2 |
| Cart conversion | 2, 5 |
| Conflict with a code and properties (`TOTAL_CHANGED`, `CART_CHANGED`) | 3 |
| Published address query | 3 |
| `V38`, RLS on three tables, unique reference, indexes, grants | 4 |
| Repository with ownership guard, collision handling | 4 |
| Quote and place flow, `expectedTotal`, `CART_CHANGED`, re-validation of options, radius | 5 |
| List, read, cancel; per-customer lock | 5 |
| Endpoints, error table, ignored body fields | 6 |
| Isolation, atomicity, concurrency, snapshot immutability tests | 4, 5, 6 |
| Docs (DOMAIN_MODEL §9/§10, MULTI_TENANCY §7, PRODUCT_REQUIREMENTS §7) | 7 |

**Additions to the spec made by the plan (recorded here so the reviewer sees them):** the order stores `business_display_name` and `location_name` (a snapshot of the restaurant and location names, needed to show an order in a list after the restaurant changes); an `INVALID_OPTIONS` quote reason; the cart line `OptionView` exposes the option's price delta internally so the order can snapshot it (the cart API response is unchanged).

**Placeholder scan:** none. Four instructions in the plan tell the implementer to tidy inline fully qualified names or unused imports in the code as shown before compiling (Tasks 2, 5); the intended code is otherwise complete.

**Type consistency:** `PricingConfig`, `OrderQuote`, `OrderPricing.quote`, `DeliveryAddress`, `OrderLine`, `OrderLineOption`, `OrderDraft`, `Order`, `OrderRepository` methods, `DeliveryChoice`, `CheckoutQuote`, `OrderService` and `OrderTransactions` signatures, and the seed helper names are used identically across Tasks 1 to 6.

**Review Focus coverage:** 1 (Task 1 tests), 2 (Task 5 stale-total, changed-cart and parallel tests; Task 6 stale-total test), 3 (Task 4 isolation tests, Task 5 foreign-order test, Task 6 identical-404 test), 4 (Task 5 current-price and snapshot-immutability tests), 5 (Task 5 invalid-options tests), 6 (Task 5 radius and address tests, Task 6 bad-body tests), 7 (Task 4 collision test, Task 5 retry test), 8 (Task 5 cancel tests, Task 6 cancel tests).
