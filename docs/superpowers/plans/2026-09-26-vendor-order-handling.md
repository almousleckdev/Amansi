# Vendor Order Handling Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A vendor's staff sees the orders paid for at their business and can accept, reject, prepare, mark ready and (before preparation) cancel them; an order nobody answers within 15 minutes of payment is cancelled and refunded automatically; the customer sees the new status and the reason; the vendor panel gets real Orders pages.

**Architecture:** The `Order` aggregate in `cartordering` gains the vendor states and transitions. Vendor access is tenant-scoped (`@TenantScoped`, row-level security) through a single `VendorOrderService` in the style of `ProductService`, with compare-and-set status changes. A scheduled job cancels unanswered paid orders on the admin datasource, exactly like the unpaid-order expiry, and the existing payment reconciler refunds every closed-without-fulfilment order (`CANCELLED` and now `REJECTED`). The panel adds a BFF route, react-query hooks and an orders feature folder to `web/vendor`.

**Tech Stack:** Java 21, Spring Boot 4.1.1, Spring Modulith, PostgreSQL 18, Flyway, JdbcTemplate, JUnit 5, AssertJ, MockMvc, Testcontainers (shared, see `SharedContainers`); Next.js 16, React 19, TypeScript, @tanstack/react-query, Vitest, Testing Library.

**Spec:** `docs/superpowers/specs/2026-09-26-vendor-order-handling-design.md`

## Deviations and plan-level rulings (so the reviewer sees them)

1. **Permission tests.** All three staff roles (`OWNER`, `MANAGER`, `STAFF`) hold both `ORDER_READ` and `ORDER_UPDATE`, so the spec's "only `ORDER_READ` cannot act" test cannot be written with real roles. The plan tests instead that (a) no actor context means denied, (b) every public `VendorOrderService` method carries the correct `@RequiresVendorPermission` (reads `ORDER_READ`, changes `ORDER_UPDATE`) by reflection, and (c) all three roles can read and act. The panel still hides or disables action buttons without `ORDER_UPDATE`.
2. **One service class.** `VendorOrderService` carries `@Transactional @TenantScoped @RequiresVendorPermission` on each method, mirroring `ProductService`, instead of a service plus a transactions bean.
3. **`VendorResponseWindow`.** The 15-minute window is a small shared `@Component` (validated at startup) used by the timeout job and by the vendor responses' `respondBy`, so the configuration key is read once.
4. **`OrderRows` extraction.** The order row mapping and child hydration in `OrderRepositoryImpl` is extracted into a package-private `OrderRows` helper reused by the vendor repository (no duplication).
5. **Renamed query.** `cancelledAmong` becomes `closedWithoutFulfilmentAmong` (statuses `CANCELLED` and `REJECTED`) in `OrderSystemRepository` and `OrderPaymentQuery`.
6. **No shadcn tabs component exists** in `web/vendor/components/ui`; the panel's tabs are built from the existing `Button` component. No new dependency is added.
7. **Panel component tests** need a jsdom environment for `*.test.tsx`; the plan adds it to `vitest.config.ts` (with the `@` alias and a jest-dom setup file); the existing node tests keep running unchanged.

## Global Constraints

- **No comments in source files** (Java, SQL, TypeScript, TSX; tests included). Generated shadcn files are the only exception. No inline fully qualified class names in Java: use imports.
- **Never edit an applied Flyway migration.** New migration: `V42__vendor_order_handling.sql` (`V41` is the payments refund-attempt migration). Use the next free number if it moved.
- **Layering per module:** `interfaces -> application -> domain <- infrastructure`. `cartordering` must not import `paymentscommission`.
- **Module boundaries** (`ModularityTests`): `cartordering` may use the published `RequiresVendorPermission` and `VendorPermission` from `vendormanagement`, `TenantScoped` and `TenantContext` from `platform.tenancy`, and `TenantId` from `sharedkernel`, exactly as `catalog` does.
- **Vendors never see anything personal:** vendor responses contain no customer id, name, phone, address, delivery pin, delivery fee, commission or total. Only the reference, items with options and quantities, the subtotal, statuses, reasons and timestamps. A test asserts the exact JSON field set.
- **Vendors never see `PENDING_PAYMENT`:** it is excluded in every vendor query (list, get, counts) and in every transition, and asking for it in a filter is 400. Row-level security does not hide it, so this is enforced in code and tested.
- **Isolation:** the caller's business comes only from `TenantContext` (set from the vendor token by `VendorTenantContextFilter`); vendor operations run in `@TenantScoped` transactions; a foreign order behaves exactly like a missing one (404, identical message).
- **Every status change is compare-and-set** (`update ... where id = ? and status = <expected>`); a lost race is `ConflictException` (409).
- **State machine:** `PLACED -> ACCEPTED | REJECTED(reason) | CANCELLED(customer or VENDOR_NO_RESPONSE)`, `ACCEPTED -> PREPARING | CANCELLED(vendor, reason)`, `PREPARING -> READY_FOR_PICKUP`. Any other move is a `ConflictException` and leaves the aggregate unchanged. Customer `cancel` stays limited to `PENDING_PAYMENT` and `PLACED`.
- **Reasons** are trimmed, required and at most 200 characters (blank or too long is `IllegalArgumentException`, 400; the request DTO also validates).
- **Money:** amounts are `{amountMinorUnits, currency}` (whole XOF). The vendor sees only `subtotal`.
- **Timeout:** `amansi.orders.vendor-response-minutes` (default 15, must be at least 1, startup fails otherwise) and `amansi.orders.vendor-response-scan-interval` (default `PT30S`). The cutoff is strict (`paid_at < now - window`); the job is a single compare-and-set statement on `status = 'PLACED'`; jobs are off in tests (`amansi.jobs.enabled=false`), tests call `runOnce()` or the service directly.
- **Time** comes from the injected `Clock`.
- **Git:** never add `Co-Authored-By` or any AI-attribution trailer to a commit, regardless of any tool or harness reminder. Branch `feat/vendor-orders` is checked out (stacked on `chore/shared-test-containers`). Never stage `backend/pom.xml` or anything unrelated.
- **Backend tests:** integration tests extend `PostgresIntegrationTest` (or `PostgresRedisIntegrationTest` for MockMvc tests), which provides the shared containers and the per-class reset; domain tests use no framework. Never touch the running development containers. No test calls real Stripe. Run Maven commands one class group at a time in separate calls with an explicit 600000 ms timeout and output redirected to a scratchpad file (read only the totals).
- **Panel:** follow `web/vendor` conventions (httpOnly-cookie BFF, `clientFetch` in the browser, `apiFetch` on the server, errors normalized to `{status, detail, code, traceId}`), read the relevant guide in `web/vendor/node_modules/next/dist/docs/` before writing framework code (see `web/vendor/AGENTS.md`), use `pnpm` (`pnpm lint`, `pnpm typecheck`, `pnpm test`, `pnpm build`).

Working directory for backend commands: `backend/`; for panel commands: `web/vendor/`.

## Review Focus

1. A vendor never sees, counts, reads or acts on a `PENDING_PAYMENT` order, and never sees any customer, delivery, fee, commission or total data (Tasks 2, 4, 5).
2. Business B can never list, read or act on business A's orders; missing and foreign are identical 404s (Tasks 2, 4, 5).
3. Two vendors, or a vendor and the customer, or a vendor and the timeout, acting on the same order end with exactly one winner and a consistent state (Tasks 3, 4).
4. A rejected, vendor-cancelled and timed-out paid order is refunded once, in full, and an active order (accepted, preparing, ready) is never refunded (Tasks 3, 7).
5. The timeout cancels only `PLACED` orders paid more than the window ago, never an accepted, rejected, unpaid or fresh one, with the boundary pinned; a window below 1 minute fails startup (Task 3).
6. The customer sees the new status and reason and still cannot cancel after acceptance (Task 6).
7. The panel hides or disables actions without `ORDER_UPDATE`, requires a reason to reject or cancel, and shows a lost race (409) as a refresh, not a crash (Tasks 9, 10).
8. The panel's BFF route only forwards the known vendor order paths (a path traversal or an unknown action is refused) (Task 8).

## File Structure

| File | Responsibility |
|---|---|
| `cartordering/domain/OrderStatus.java`, `CancelReason.java`, `Order.java` (modify) | Vendor states, transitions, timestamps, reason |
| `db/migration/V42__vendor_order_handling.sql` | New columns and indexes |
| `cartordering/infrastructure/OrderRows.java` (create), `OrderRepositoryImpl.java` (modify) | Shared row mapping and persistence of the new columns |
| `cartordering/domain/VendorOrderRepository.java`, `VendorOrderSort.java`, `infrastructure/VendorOrderRepositoryImpl.java` | Tenant-path reads and compare-and-set updates |
| `cartordering/domain/OrderSystemRepository.java`, `infrastructure/OrderSystemRepositoryImpl.java` (modify) | `expireUnansweredPaid`, renamed `closedWithoutFulfilmentAmong` |
| `cartordering/application/VendorResponseWindow.java`, `VendorResponseTimeoutService.java`, `VendorResponseTimeoutJob.java` | The 15-minute timeout |
| `cartordering/application/OrderPaymentQuery.java` (modify) | Renamed published query |
| `cartordering/application/VendorOrderService.java`, `VendorOrderDetail.java` | The vendor operations |
| `cartordering/interfaces/VendorOrderController.java`, `VendorOrderResponse.java`, `ReasonRequest.java`, `OrderResponse.java` (modify) | Vendor API and the customer response additions |
| `web/vendor/lib/orders/*`, `app/api/orders/[...path]/route.ts`, `components/orders/*`, `app/(dashboard)/orders/*/page.tsx` | Panel |
| `docs/*` | Documentation |

---

### Task 1: Order aggregate: vendor states and transitions

**Files:**
- Modify: `backend/src/main/java/com/amansi/cartordering/domain/OrderStatus.java`, `CancelReason.java`, `Order.java`
- Test: `backend/src/test/java/com/amansi/cartordering/domain/OrderTransitionTests.java` (create); compile fixes in every existing caller of `Order.reconstitute`

**Interfaces:**
- Produces:
  - `OrderStatus`: `PENDING_PAYMENT, PLACED, ACCEPTED, REJECTED, PREPARING, READY_FOR_PICKUP, CANCELLED`
  - `CancelReason`: `CUSTOMER_REQUEST, PAYMENT_EXPIRED, VENDOR_CANCELLED, VENDOR_NO_RESPONSE`
  - `Order.accept(Instant)`, `reject(Instant, String reason)`, `startPreparing(Instant)`, `markReady(Instant)`, `cancelByVendor(Instant, String reason)`; each `ConflictException` unless from its allowed status, leaving the aggregate unchanged; reasons via `IllegalArgumentException` when blank or over 200 characters (trimmed); accessors `acceptedAt()`, `preparingAt()`, `readyAt()`, `rejectedAt()`, `statusReason()` (all nullable)
  - `Order.reconstitute(id, customerId, businessId, locationId, businessDisplayName, locationName, reference, status, delivery, quote, lines, placedAt, @Nullable paidAt, @Nullable acceptedAt, @Nullable preparingAt, @Nullable readyAt, @Nullable rejectedAt, @Nullable cancelledAt, @Nullable CancelReason cancelReason, @Nullable String statusReason, updatedAt)`

- [ ] **Step 1: Write the failing test**

`OrderTransitionTests.java` (domain test, no framework):
```java
package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;

import java.time.Instant;
import java.util.EnumSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.function.BiConsumer;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class OrderTransitionTests {

    private static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");
    private static final Instant LATER = NOW.plusSeconds(60);
    private static final PricingConfig CONFIG = new PricingConfig(500, 100, 3000, 1500);

    private static Order orderIn(OrderStatus status) {
        var line = OrderLine.of(UUID.randomUUID(), "Riz gras", Money.of(3000, CurrencyCode.XOF), 2, List.of());
        var quote = OrderPricing.quote(Money.of(6000, CurrencyCode.XOF), 6400, CONFIG);
        return Order.reconstitute(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), "Chez Awa", "Awa Hamdallaye",
            "AMS-ABCDEFGH", status, new DeliveryAddress(GeoPoint.of(12.6968, -8.0029), "blue gate", null, null),
            quote, List.of(line), NOW, status == OrderStatus.PENDING_PAYMENT ? null : NOW, null, null, null, null,
            null, null, null, NOW);
    }

    private static void assertUnchanged(Order order, OrderStatus status) {
        assertThat(order.status()).isEqualTo(status);
        assertThat(order.updatedAt()).isEqualTo(NOW);
        assertThat(order.acceptedAt()).isNull();
        assertThat(order.preparingAt()).isNull();
        assertThat(order.readyAt()).isNull();
        assertThat(order.rejectedAt()).isNull();
        assertThat(order.cancelledAt()).isNull();
        assertThat(order.cancelReason()).isNull();
        assertThat(order.statusReason()).isNull();
    }

    private static void assertMatrix(
            Set<OrderStatus> allowed, OrderStatus status, BiConsumer<Order, Instant> operation, OrderStatus target) {
        var order = orderIn(status);
        if (allowed.contains(status)) {
            operation.accept(order, LATER);
            assertThat(order.status()).isEqualTo(target);
            assertThat(order.updatedAt()).isEqualTo(LATER);
        } else {
            assertThatThrownBy(() -> operation.accept(order, LATER)).isInstanceOf(ConflictException.class);
            assertUnchanged(order, status);
        }
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void acceptIsOnlyAllowedFromPlaced(OrderStatus status) {
        assertMatrix(EnumSet.of(OrderStatus.PLACED), status, Order::accept, OrderStatus.ACCEPTED);
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void startPreparingIsOnlyAllowedFromAccepted(OrderStatus status) {
        assertMatrix(EnumSet.of(OrderStatus.ACCEPTED), status, Order::startPreparing, OrderStatus.PREPARING);
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void markReadyIsOnlyAllowedFromPreparing(OrderStatus status) {
        assertMatrix(EnumSet.of(OrderStatus.PREPARING), status, Order::markReady, OrderStatus.READY_FOR_PICKUP);
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void rejectIsOnlyAllowedFromPlaced(OrderStatus status) {
        assertMatrix(EnumSet.of(OrderStatus.PLACED), status, (order, now) -> order.reject(now, "closed early"),
            OrderStatus.REJECTED);
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void vendorCancelIsOnlyAllowedFromAccepted(OrderStatus status) {
        assertMatrix(EnumSet.of(OrderStatus.ACCEPTED), status, (order, now) -> order.cancelByVendor(now, "out of rice"),
            OrderStatus.CANCELLED);
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void customerCancelIsOnlyAllowedBeforeAcceptance(OrderStatus status) {
        assertMatrix(EnumSet.of(OrderStatus.PENDING_PAYMENT, OrderStatus.PLACED), status,
            (order, now) -> order.cancel(now, CancelReason.CUSTOMER_REQUEST), OrderStatus.CANCELLED);
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void markPaidIsOnlyAllowedFromPendingPayment(OrderStatus status) {
        assertMatrix(EnumSet.of(OrderStatus.PENDING_PAYMENT), status, Order::markPaid, OrderStatus.PLACED);
    }

    @Test
    void theHappyPathRecordsEveryTimestamp() {
        var order = orderIn(OrderStatus.PLACED);

        order.accept(NOW.plusSeconds(10));
        order.startPreparing(NOW.plusSeconds(20));
        order.markReady(NOW.plusSeconds(30));

        assertThat(order.status()).isEqualTo(OrderStatus.READY_FOR_PICKUP);
        assertThat(order.acceptedAt()).isEqualTo(NOW.plusSeconds(10));
        assertThat(order.preparingAt()).isEqualTo(NOW.plusSeconds(20));
        assertThat(order.readyAt()).isEqualTo(NOW.plusSeconds(30));
        assertThat(order.updatedAt()).isEqualTo(NOW.plusSeconds(30));
        assertThat(order.cancelReason()).isNull();
    }

    @Test
    void rejectingStoresTheTrimmedReasonAndTheTime() {
        var order = orderIn(OrderStatus.PLACED);

        order.reject(LATER, "  closed early today  ");

        assertThat(order.status()).isEqualTo(OrderStatus.REJECTED);
        assertThat(order.rejectedAt()).isEqualTo(LATER);
        assertThat(order.statusReason()).isEqualTo("closed early today");
        assertThat(order.cancelReason()).isNull();
    }

    @Test
    void aVendorCancelStoresTheReasonAndTheVendorCancelReason() {
        var order = orderIn(OrderStatus.ACCEPTED);

        order.cancelByVendor(LATER, "out of rice");

        assertThat(order.status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(order.cancelledAt()).isEqualTo(LATER);
        assertThat(order.cancelReason()).isEqualTo(CancelReason.VENDOR_CANCELLED);
        assertThat(order.statusReason()).isEqualTo("out of rice");
    }

    @Test
    void reasonsMustBeBetweenOneAndTwoHundredCharactersAfterTrimming() {
        var placed = orderIn(OrderStatus.PLACED);
        var accepted = orderIn(OrderStatus.ACCEPTED);

        assertThatThrownBy(() -> placed.reject(LATER, "   ")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> placed.reject(LATER, "x".repeat(201))).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> accepted.cancelByVendor(LATER, "")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> accepted.cancelByVendor(LATER, "y".repeat(201))).isInstanceOf(IllegalArgumentException.class);
        assertThat(placed.status()).isEqualTo(OrderStatus.PLACED);
        assertThat(accepted.status()).isEqualTo(OrderStatus.ACCEPTED);

        placed.reject(LATER, "x".repeat(200));
        assertThat(placed.statusReason()).hasSize(200);
    }

    @Test
    void reconstituteRestoresTheVendorFields() {
        var restored = Order.reconstitute(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), "Chez Awa", "Awa Hamdallaye",
            "AMS-ABCDEFGH", OrderStatus.CANCELLED, new DeliveryAddress(GeoPoint.of(12.6, -8.0), "blue gate", null, null),
            OrderPricing.quote(Money.of(6000, CurrencyCode.XOF), 0, CONFIG), List.of(
                OrderLine.of(UUID.randomUUID(), "Riz", Money.of(3000, CurrencyCode.XOF), 2, List.of())),
            NOW, NOW, NOW.plusSeconds(1), NOW.plusSeconds(2), NOW.plusSeconds(3), null, NOW.plusSeconds(4),
            CancelReason.VENDOR_CANCELLED, "out of rice", NOW.plusSeconds(4));

        assertThat(restored.acceptedAt()).isEqualTo(NOW.plusSeconds(1));
        assertThat(restored.preparingAt()).isEqualTo(NOW.plusSeconds(2));
        assertThat(restored.readyAt()).isEqualTo(NOW.plusSeconds(3));
        assertThat(restored.rejectedAt()).isNull();
        assertThat(restored.cancelReason()).isEqualTo(CancelReason.VENDOR_CANCELLED);
        assertThat(restored.statusReason()).isEqualTo("out of rice");
    }
}
```

- [ ] **Step 2: Run to verify failure** — `./mvnw -o test -Dtest=OrderTransitionTests` — Expected: compilation FAIL.

- [ ] **Step 3: Implement**

`OrderStatus.java`:
```java
package com.amansi.cartordering.domain;

public enum OrderStatus {
    PENDING_PAYMENT,
    PLACED,
    ACCEPTED,
    REJECTED,
    PREPARING,
    READY_FOR_PICKUP,
    CANCELLED
}
```
`CancelReason.java`:
```java
package com.amansi.cartordering.domain;

public enum CancelReason {
    CUSTOMER_REQUEST,
    PAYMENT_EXPIRED,
    VENDOR_CANCELLED,
    VENDOR_NO_RESPONSE
}
```
In `Order.java`: add nullable fields `acceptedAt`, `preparingAt`, `readyAt`, `rejectedAt` (`Instant`) and `statusReason` (`String`); extend the private constructor and `reconstitute` to the signature in Interfaces (order: `placedAt, paidAt, acceptedAt, preparingAt, readyAt, rejectedAt, cancelledAt, cancelReason, statusReason, updatedAt`); `place` passes `null` for the new ones. Add:
```java
    private static final int MAX_REASON_LENGTH = 200;

    public void accept(Instant now) {
        requireStatus(OrderStatus.PLACED, "accepted");
        this.status = OrderStatus.ACCEPTED;
        this.acceptedAt = now;
        this.updatedAt = now;
    }

    public void reject(Instant now, String reason) {
        requireStatus(OrderStatus.PLACED, "rejected");
        var normalized = normalizedReason(reason);
        this.status = OrderStatus.REJECTED;
        this.rejectedAt = now;
        this.statusReason = normalized;
        this.updatedAt = now;
    }

    public void startPreparing(Instant now) {
        requireStatus(OrderStatus.ACCEPTED, "prepared");
        this.status = OrderStatus.PREPARING;
        this.preparingAt = now;
        this.updatedAt = now;
    }

    public void markReady(Instant now) {
        requireStatus(OrderStatus.PREPARING, "marked ready");
        this.status = OrderStatus.READY_FOR_PICKUP;
        this.readyAt = now;
        this.updatedAt = now;
    }

    public void cancelByVendor(Instant now, String reason) {
        requireStatus(OrderStatus.ACCEPTED, "cancelled by the vendor");
        var normalized = normalizedReason(reason);
        this.status = OrderStatus.CANCELLED;
        this.cancelledAt = now;
        this.cancelReason = CancelReason.VENDOR_CANCELLED;
        this.statusReason = normalized;
        this.updatedAt = now;
    }

    private void requireStatus(OrderStatus expected, String action) {
        if (status != expected) {
            throw new ConflictException("this order cannot be " + action + " from its current status");
        }
    }

    private static String normalizedReason(String reason) {
        var trimmed = reason.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_REASON_LENGTH) {
            throw new IllegalArgumentException("the reason must be 1 to " + MAX_REASON_LENGTH + " characters");
        }
        return trimmed;
    }
```
plus accessors `acceptedAt()`, `preparingAt()`, `readyAt()`, `rejectedAt()`, `statusReason()` (each `@Nullable`). Fix every caller of the old `Order.reconstitute` so main and test code compile: `OrderRepositoryImpl` passes `null` for `acceptedAt, preparingAt, readyAt, rejectedAt, statusReason` for now (Task 2 replaces this with real persistence); tests (`OrderTests`, `OrderRepositoryIntegrationTests`, `OrderPaymentServicesIntegrationTests` and any other) get the new argument list with `null`s. The existing `Order.cancel` stays as is.

- [ ] **Step 4: Run to verify** — `./mvnw -o test -Dtest='OrderTransitionTests,OrderTests,CartConversionTests'` then the classes you touched: `OrderRepositoryIntegrationTests`, `OrderServiceIntegrationTests`, `ModularityTests` — Expected: PASS.

- [ ] **Step 5: Commit**
```bash
git add src/main src/test
git commit -m "feat: order vendor states and their transitions"
```

---

### Task 2: Migration V42, persistence of the vendor fields, and the vendor repository

**Files:**
- Create: `backend/src/main/resources/db/migration/V42__vendor_order_handling.sql`, `backend/src/main/java/com/amansi/cartordering/infrastructure/OrderRows.java`, `backend/src/main/java/com/amansi/cartordering/domain/VendorOrderRepository.java`, `VendorOrderSort.java`, `backend/src/main/java/com/amansi/cartordering/infrastructure/VendorOrderRepositoryImpl.java`
- Modify: `backend/src/main/java/com/amansi/cartordering/infrastructure/OrderRepositoryImpl.java`, `backend/src/test/java/com/amansi/testsupport/StorefrontSeed.java`
- Test: `backend/src/test/java/com/amansi/cartordering/infrastructure/VendorOrderRepositoryIntegrationTests.java`, extend `OrderRepositoryIntegrationTests`

**Interfaces:**
- Produces:
  - `VendorOrderSort` enum `NEWEST`, `OLDEST`
  - `VendorOrderRepository` (application pool; runs under the tenant scope and its row-level security): `Optional<Order> findById(UUID orderId)`, `Page<Order> list(Set<OrderStatus> statuses, VendorOrderSort sort, PageRequest pageRequest)`, `Map<OrderStatus, Long> counts()`, `boolean update(Order order, OrderStatus expectedStatus)`. Every query excludes `PENDING_PAYMENT`.
  - `OrderRows` (package-private in `infrastructure`): the shared `COLUMNS`, row mapper and child hydration used by both repository implementations.
  - Seed helpers `staffAccount(UUID businessId, String role)`, `setOrderStatusReason(UUID orderId, String reason)`.

- [ ] **Step 1: Write the failing test**

`VendorOrderRepositoryIntegrationTests.java` (extends `PostgresIntegrationTest`; `@SpringBootTest`; copy the tenant-scope helper from `PaymentRepositoryIntegrationTests.aVendorTenantSeesOnlyItsOwnBusinessPayments` — a `TransactionTemplate` on the application transaction manager, `TenantContext.set(TenantId.of(business))`, then `tenantAspect.applyTenantContext()` inside the transaction; expose a helper `asTenant(UUID business, Supplier<T> work)` that runs `work` inside such a transaction and clears the context in `finally`). Seed with `StorefrontSeed` (`business`, `location`, `orderWithTotal`, `orderLine`, `orderLineOption`, `markOrderPaid`):
```java
    @Test
    void aTenantListsOnlyItsOwnPaidOrdersNewestFirst() {
        var older = paidOrder(businessA, "AMS-AAAAAAAA", "PLACED", NOON.minusSeconds(120));
        var newer = paidOrder(businessA, "AMS-BBBBBBBB", "ACCEPTED", NOON.minusSeconds(60));
        paidOrder(businessB, "AMS-CCCCCCCC", "PLACED", NOON);

        var page = asTenant(businessA, () -> repository.list(ALL_PAID, VendorOrderSort.NEWEST, PageRequest.of(0, 20, 50)));

        assertThat(page.items()).extracting(Order::id).containsExactly(newer, older);
        assertThat(page.total()).isEqualTo(2);
    }

    @Test
    void oldestFirstAndPagingAndTheStatusFilterWork() {
        var first = paidOrder(businessA, "AMS-AAAAAAAA", "PLACED", NOON.minusSeconds(300));
        var second = paidOrder(businessA, "AMS-BBBBBBBB", "PLACED", NOON.minusSeconds(200));
        paidOrder(businessA, "AMS-CCCCCCCC", "READY_FOR_PICKUP", NOON.minusSeconds(100));

        var oldest = asTenant(businessA, () -> repository.list(Set.of(OrderStatus.PLACED), VendorOrderSort.OLDEST, PageRequest.of(0, 1, 50)));
        var secondPage = asTenant(businessA, () -> repository.list(Set.of(OrderStatus.PLACED), VendorOrderSort.OLDEST, PageRequest.of(1, 1, 50)));

        assertThat(oldest.items()).extracting(Order::id).containsExactly(first);
        assertThat(secondPage.items()).extracting(Order::id).containsExactly(second);
        assertThat(oldest.total()).isEqualTo(2);
    }

    @Test
    void anUnpaidOrderIsNeverListedFoundOrCountedEvenIfAskedFor() {
        var unpaid = seed.orderWithTotal(UUID.randomUUID(), businessA, locationA, "AMS-DDDDDDDD", "PENDING_PAYMENT", 6890, NOON);

        var listed = asTenant(businessA, () -> repository.list(EnumSet.allOf(OrderStatus.class), VendorOrderSort.NEWEST, PageRequest.of(0, 20, 50)));
        var found = asTenant(businessA, () -> repository.findById(unpaid));
        var counts = asTenant(businessA, () -> repository.counts());

        assertThat(listed.items()).isEmpty();
        assertThat(found).isEmpty();
        assertThat(counts).doesNotContainKey(OrderStatus.PENDING_PAYMENT);
    }

    @Test
    void anotherBusinessesOrderIsInvisibleAndCannotBeUpdated() {
        var foreign = paidOrder(businessB, "AMS-EEEEEEEE", "PLACED", NOON);

        var found = asTenant(businessA, () -> repository.findById(foreign));
        var updated = asTenant(businessA, () -> {
            var order = Order.reconstitute(
                foreign, UUID.randomUUID(), businessB, locationB, "Chez Bakary", "Bakary ACI", "AMS-EEEEEEEE",
                OrderStatus.ACCEPTED, delivery(), quote(), List.of(line()), NOON, NOON, NOON, null, null, null, null,
                null, null, NOON);
            return repository.update(order, OrderStatus.PLACED);
        });

        assertThat(found).isEmpty();
        assertThat(updated).isFalse();
        assertThat(seed.orderStatus(foreign)).isEqualTo("PLACED");
    }

    @Test
    void withoutATenantScopeNothingIsVisible() {
        paidOrder(businessA, "AMS-FFFFFFFF", "PLACED", NOON);

        var page = new TransactionTemplate(transactionManager).execute(status ->
            repository.list(ALL_PAID, VendorOrderSort.NEWEST, PageRequest.of(0, 20, 50)));

        assertThat(page.items()).isEmpty();
    }

    @Test
    void countsGroupTheBusinessOrdersByStatus() {
        paidOrder(businessA, "AMS-GGGGGGGG", "PLACED", NOON);
        paidOrder(businessA, "AMS-HHHHHHHH", "PLACED", NOON);
        paidOrder(businessA, "AMS-JJJJJJJJ", "REJECTED", NOON);
        paidOrder(businessB, "AMS-KKKKKKKK", "PLACED", NOON);

        var counts = asTenant(businessA, () -> repository.counts());

        assertThat(counts).containsEntry(OrderStatus.PLACED, 2L).containsEntry(OrderStatus.REJECTED, 1L);
    }

    @Test
    void anOrderLoadsWithItsLinesAndOptions() {
        var id = paidOrder(businessA, "AMS-LLLLLLLL", "PLACED", NOON);

        var order = asTenant(businessA, () -> repository.findById(id)).orElseThrow();

        assertThat(order.lines()).hasSize(1);
        assertThat(order.lines().get(0).productName()).isEqualTo("Riz gras");
        assertThat(order.lines().get(0).options()).hasSize(1);
        assertThat(order.quote().subtotal().amountMinorUnits()).isEqualTo(5000);
    }

    @Test
    void updateIsCompareAndSetAndPersistsTheVendorFields() {
        var id = paidOrder(businessA, "AMS-MMMMMMMM", "PLACED", NOON);
        var order = asTenant(businessA, () -> repository.findById(id)).orElseThrow();
        order.reject(NOON.plusSeconds(30), "closed early");

        var lost = asTenant(businessA, () -> repository.update(order, OrderStatus.ACCEPTED));
        var won = asTenant(businessA, () -> repository.update(order, OrderStatus.PLACED));

        assertThat(lost).isFalse();
        assertThat(won).isTrue();
        var reloaded = asTenant(businessA, () -> repository.findById(id)).orElseThrow();
        assertThat(reloaded.status()).isEqualTo(OrderStatus.REJECTED);
        assertThat(reloaded.rejectedAt()).isEqualTo(NOON.plusSeconds(30));
        assertThat(reloaded.statusReason()).isEqualTo("closed early");
    }
```
Helper `paidOrder(businessId, reference, status, paidAt)` seeds `orderWithTotal(UUID.randomUUID(), business, locationOf(business), reference, status, 6890, paidAt)`, one `orderLine` and one `orderLineOption`, then `markOrderPaid(id, paidAt)` and returns the id; `ALL_PAID` is `EnumSet.complementOf(EnumSet.of(OrderStatus.PENDING_PAYMENT))`; `delivery()`, `quote()` and `line()` build the domain values as in `OrderTransitionTests`. The subtotal seeded by `orderWithTotal` is 5000 (delivery 1140, commission 750, total 6890), which `anOrderLoadsWithItsLinesAndOptions` asserts.

In `OrderRepositoryIntegrationTests` add a round-trip test that a customer-path `insert` and `findByIdAndCustomerId` preserve `acceptedAt`, `preparingAt`, `readyAt`, `rejectedAt` and `statusReason` for an order built with `Order.reconstitute` (non-null values), and that `update(order, expected)` writes them.

- [ ] **Step 2: Run to verify failure** — `./mvnw -o test -Dtest=VendorOrderRepositoryIntegrationTests` — Expected: compilation FAIL.

- [ ] **Step 3: Implement**

`V42__vendor_order_handling.sql`:
```sql
alter table cartordering.orders add column accepted_at timestamptz;
alter table cartordering.orders add column preparing_at timestamptz;
alter table cartordering.orders add column ready_at timestamptz;
alter table cartordering.orders add column rejected_at timestamptz;
alter table cartordering.orders add column status_reason text;

create index orders_business_status_paid_idx on cartordering.orders (business_id, status, paid_at desc);
create index orders_placed_paid_idx on cartordering.orders (paid_at) where status = 'PLACED';
```

`OrderRows.java`: move the order column list, the row record and mapper, and the child hydration (`ordersOf`) out of `OrderRepositoryImpl` into this package-private final class with static members (`COLUMNS`, `map(ResultSet, int)`, and `hydrate(NamedParameterJdbcTemplate, List<OrderRow>)` returning `List<Order>`), extending them with the five new columns (`accepted_at`, `preparing_at`, `ready_at`, `rejected_at`, `status_reason`) mapped into `Order.reconstitute`. `OrderRepositoryImpl` then uses `OrderRows` for its loads, adds the five new columns to `insert` (extend the column list and the positional placeholders in the same order) and to `update`:
```java
    @Override
    public boolean update(Order order, OrderStatus expectedStatus) {
        var affected = jdbc.update("""
            update cartordering.orders
            set status = ?, paid_at = ?, accepted_at = ?, preparing_at = ?, ready_at = ?, rejected_at = ?,
                cancelled_at = ?, cancel_reason = ?, status_reason = ?, updated_at = ?
            where id = ? and customer_id = ? and status = ?
            """,
            order.status().name(), OrderRows.timestampOf(order.paidAt()), OrderRows.timestampOf(order.acceptedAt()),
            OrderRows.timestampOf(order.preparingAt()), OrderRows.timestampOf(order.readyAt()),
            OrderRows.timestampOf(order.rejectedAt()), OrderRows.timestampOf(order.cancelledAt()),
            order.cancelReason() == null ? null : order.cancelReason().name(), order.statusReason(),
            Timestamp.from(order.updatedAt()), order.id(), order.customerId(), expectedStatus.name());
        return affected == 1;
    }
```
(Keep the existing `cancelReasonName` helper if the implementation already has one; the point is that no logic is duplicated between the two repositories.)

`VendorOrderSort.java`:
```java
package com.amansi.cartordering.domain;

public enum VendorOrderSort {
    NEWEST,
    OLDEST
}
```
`VendorOrderRepository.java`:
```java
package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface VendorOrderRepository {

    Optional<Order> findById(UUID orderId);

    Page<Order> list(Set<OrderStatus> statuses, VendorOrderSort sort, PageRequest pageRequest);

    Map<OrderStatus, Long> counts();

    boolean update(Order order, OrderStatus expectedStatus);
}
```
`VendorOrderRepositoryImpl.java` (`@Repository`, package-private, application-pool `JdbcTemplate`, `NamedParameterJdbcTemplate` over it):
```java
    private static final String NOT_UNPAID = "status <> 'PENDING_PAYMENT'";

    @Override
    public Optional<Order> findById(UUID orderId) {
        var rows = jdbc.query(
            "select " + OrderRows.COLUMNS + " from cartordering.orders where id = ? and " + NOT_UNPAID,
            OrderRows::map, orderId);
        return OrderRows.hydrate(named, rows).stream().findFirst();
    }

    @Override
    public Page<Order> list(Set<OrderStatus> statuses, VendorOrderSort sort, PageRequest pageRequest) {
        if (statuses.isEmpty()) {
            return new Page<>(List.of(), pageRequest.page(), pageRequest.size(), 0);
        }
        var names = statuses.stream().map(Enum::name).toList();
        var direction = sort == VendorOrderSort.OLDEST ? "asc" : "desc";
        var parameters = new MapSqlParameterSource("statuses", names)
            .addValue("limit", pageRequest.size()).addValue("offset", pageRequest.offset());
        var rows = named.query(
            "select " + OrderRows.COLUMNS + " from cartordering.orders where status in (:statuses) and " + NOT_UNPAID
                + " order by paid_at " + direction + ", id limit :limit offset :offset",
            parameters, OrderRows::map);
        var total = named.queryForObject(
            "select count(*) from cartordering.orders where status in (:statuses) and " + NOT_UNPAID, parameters, Long.class);
        return new Page<>(OrderRows.hydrate(named, rows), pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public Map<OrderStatus, Long> counts() {
        var counts = new EnumMap<OrderStatus, Long>(OrderStatus.class);
        jdbc.query("select status, count(*) as total from cartordering.orders where " + NOT_UNPAID + " group by status",
            (RowCallbackHandler) rs -> counts.put(OrderStatus.valueOf(rs.getString("status")), rs.getLong("total")));
        return counts;
    }

    @Override
    public boolean update(Order order, OrderStatus expectedStatus) {
        return jdbc.update("""
            update cartordering.orders
            set status = ?, accepted_at = ?, preparing_at = ?, ready_at = ?, rejected_at = ?, cancelled_at = ?,
                cancel_reason = ?, status_reason = ?, updated_at = ?
            where id = ? and status = ? and status <> 'PENDING_PAYMENT'
            """,
            order.status().name(), OrderRows.timestampOf(order.acceptedAt()), OrderRows.timestampOf(order.preparingAt()),
            OrderRows.timestampOf(order.readyAt()), OrderRows.timestampOf(order.rejectedAt()),
            OrderRows.timestampOf(order.cancelledAt()),
            order.cancelReason() == null ? null : order.cancelReason().name(), order.statusReason(),
            Timestamp.from(order.updatedAt()), order.id(), expectedStatus.name()) == 1;
    }
```
The queries carry no business id on purpose: they run under the tenant scope and its row-level security policy (a missing tenant scope yields no rows). The vendor `update` never touches customer or business columns.

`StorefrontSeed`: add `staffAccount(UUID businessId, String role)` (the existing `staffAccount(businessId)` delegates to it with `'OWNER'`) and `setOrderStatusReason(UUID orderId, String reason)`.

- [ ] **Step 4: Run to verify** — `./mvnw -o test -Dtest='VendorOrderRepositoryIntegrationTests,OrderRepositoryIntegrationTests,OrderSystemRepositoryIntegrationTests,ModuleSchemaMigrationTests,ModularityTests'` (separate calls) — Expected: PASS.

- [ ] **Step 5: Commit**
```bash
git add src/main src/test
git commit -m "feat: vendor order fields, migration V42 and the tenant-scoped vendor order repository"
```

---

### Task 3: Response timeout and the wider refund query

**Files:**
- Create: `backend/src/main/java/com/amansi/cartordering/application/VendorResponseWindow.java`, `VendorResponseTimeoutService.java`, `VendorResponseTimeoutJob.java`
- Modify: `backend/src/main/java/com/amansi/cartordering/domain/OrderSystemRepository.java`, `infrastructure/OrderSystemRepositoryImpl.java`, `application/OrderPaymentQuery.java`, `backend/src/main/java/com/amansi/paymentscommission/application/PaymentReconciler.java` (call site), `backend/src/main/resources/application.yml`, existing tests that call `cancelledAmong`
- Test: extend `OrderSystemRepositoryIntegrationTests`; create `VendorResponseTimeoutIntegrationTests`, `VendorResponseWindowTests`

**Interfaces:**
- Produces:
  - `OrderSystemRepository.expireUnansweredPaid(Instant paidBefore, Instant now): int` (single statement: `PLACED` with `paid_at < paidBefore` becomes `CANCELLED`, `cancel_reason = 'VENDOR_NO_RESPONSE'`, `cancelled_at = now`, `updated_at = now`)
  - `OrderSystemRepository.closedWithoutFulfilmentAmong(Set<UUID>): Set<UUID>` (statuses `CANCELLED` and `REJECTED`; replaces `cancelledAmong`); the same rename on `OrderPaymentQuery`
  - `VendorResponseWindow(long minutes)` (`@Component`, `@Value("${amansi.orders.vendor-response-minutes:15}")`, `IllegalArgumentException` when `minutes < 1`): `Duration duration()`
  - `VendorResponseTimeoutService.cancelUnanswered(): int`; `VendorResponseTimeoutJob.runOnce()` scheduled by `${amansi.orders.vendor-response-scan-interval:PT30S}`

- [ ] **Step 1: Write the failing tests**

`VendorResponseWindowTests.java` (no framework):
```java
    @Test
    void theWindowIsTheConfiguredNumberOfMinutes() {
        assertThat(new VendorResponseWindow(15).duration()).isEqualTo(Duration.ofMinutes(15));
        assertThat(new VendorResponseWindow(1).duration()).isEqualTo(Duration.ofMinutes(1));
    }

    @Test
    void aWindowBelowOneMinuteIsRefused() {
        assertThatThrownBy(() -> new VendorResponseWindow(0)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new VendorResponseWindow(-5)).isInstanceOf(IllegalArgumentException.class);
    }
```
Add to `OrderSystemRepositoryIntegrationTests`:
```java
    @Test
    void unansweredPaidOrdersOlderThanTheCutoffAreCancelledWithTheReason() {
        var stale = order("AMS-AAAAAAAA", "PLACED", NOON.minusSeconds(3600));
        seed.markOrderPaid(stale, NOON.minusSeconds(1200));
        var fresh = order("AMS-BBBBBBBB", "PLACED", NOON.minusSeconds(3600));
        seed.markOrderPaid(fresh, NOON.minusSeconds(60));
        var accepted = order("AMS-CCCCCCCC", "ACCEPTED", NOON.minusSeconds(3600));
        seed.markOrderPaid(accepted, NOON.minusSeconds(1200));
        var rejected = order("AMS-DDDDDDDD", "REJECTED", NOON.minusSeconds(3600));
        seed.markOrderPaid(rejected, NOON.minusSeconds(1200));
        var unpaid = order("AMS-EEEEEEEE", "PENDING_PAYMENT", NOON.minusSeconds(3600));

        var cancelled = system.expireUnansweredPaid(NOON.minusSeconds(900), NOON);

        assertThat(cancelled).isEqualTo(1);
        assertThat(seed.orderStatus(stale)).isEqualTo("CANCELLED");
        assertThat(seed.orderCancelReason(stale)).isEqualTo("VENDOR_NO_RESPONSE");
        assertThat(seed.orderStatus(fresh)).isEqualTo("PLACED");
        assertThat(seed.orderStatus(accepted)).isEqualTo("ACCEPTED");
        assertThat(seed.orderStatus(rejected)).isEqualTo("REJECTED");
        assertThat(seed.orderStatus(unpaid)).isEqualTo("PENDING_PAYMENT");
    }

    @Test
    void theCutoffIsStrictSoAnOrderPaidExactlyAtItIsKept() {
        var boundary = order("AMS-FFFFFFFF", "PLACED", NOON.minusSeconds(3600));
        seed.markOrderPaid(boundary, NOON.minusSeconds(900));

        var cancelled = system.expireUnansweredPaid(NOON.minusSeconds(900), NOON);

        assertThat(cancelled).isZero();
        assertThat(seed.orderStatus(boundary)).isEqualTo("PLACED");
    }

    @Test
    void closedWithoutFulfilmentCoversCancelledAndRejectedOnly() {
        var cancelled = order("AMS-GGGGGGGG", "CANCELLED", NOON);
        var rejected = order("AMS-HHHHHHHH", "REJECTED", NOON);
        var placed = order("AMS-JJJJJJJJ", "PLACED", NOON);
        var accepted = order("AMS-KKKKKKKK", "ACCEPTED", NOON);
        var preparing = order("AMS-LLLLLLLL", "PREPARING", NOON);
        var ready = order("AMS-MMMMMMMM", "READY_FOR_PICKUP", NOON);
        var pending = order("AMS-NNNNNNNN", "PENDING_PAYMENT", NOON);

        var result = system.closedWithoutFulfilmentAmong(Set.of(cancelled, rejected, placed, accepted, preparing, ready, pending));

        assertThat(result).containsExactlyInAnyOrder(cancelled, rejected);
        assertThat(system.closedWithoutFulfilmentAmong(Set.of())).isEmpty();
    }
```
`VendorResponseTimeoutIntegrationTests.java` (SpringBootTest with a `@TestConfiguration` fixed `Clock` at `2026-09-26T12:00:00Z`; autowire `VendorResponseTimeoutService`, `VendorResponseTimeoutJob`, the seed):
```java
    @Test
    void theServiceCancelsOnlyOrdersPaidMoreThanTheWindowAgo() {
        var stale = paid("AMS-AAAAAAAA", "PLACED", NOON.minus(Duration.ofMinutes(16)));
        var fresh = paid("AMS-BBBBBBBB", "PLACED", NOON.minus(Duration.ofMinutes(14)));
        var accepted = paid("AMS-CCCCCCCC", "ACCEPTED", NOON.minus(Duration.ofMinutes(60)));

        var cancelled = service.cancelUnanswered();

        assertThat(cancelled).isEqualTo(1);
        assertThat(seed.orderStatus(stale)).isEqualTo("CANCELLED");
        assertThat(seed.orderStatus(fresh)).isEqualTo("PLACED");
        assertThat(seed.orderStatus(accepted)).isEqualTo("ACCEPTED");
    }

    @Test
    void theJobRunsTheServiceOnDemand() {
        var stale = paid("AMS-DDDDDDDD", "PLACED", NOON.minus(Duration.ofMinutes(30)));

        job.runOnce();

        assertThat(seed.orderStatus(stale)).isEqualTo("CANCELLED");
    }
```
`paid(reference, status, paidAt)` seeds `orderWithTotal(UUID.randomUUID(), business, location, reference, status, 6890, paidAt.minusSeconds(60))` and `markOrderPaid(id, paidAt)`. Update `OrderPaymentServicesIntegrationTests` and any test using `cancelledAmong` to the new name (`closedWithoutFulfilmentAmong`).

- [ ] **Step 2: Run to verify failure** — `./mvnw -o test -Dtest='VendorResponseWindowTests,OrderSystemRepositoryIntegrationTests'` — Expected: compilation FAIL.

- [ ] **Step 3: Implement**

`VendorResponseWindow.java`:
```java
package com.amansi.cartordering.application;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.time.Duration;

@Component
public class VendorResponseWindow {

    private final Duration duration;

    public VendorResponseWindow(@Value("${amansi.orders.vendor-response-minutes:15}") long minutes) {
        if (minutes < 1) {
            throw new IllegalArgumentException("the vendor response window must be at least one minute");
        }
        this.duration = Duration.ofMinutes(minutes);
    }

    public Duration duration() {
        return duration;
    }
}
```
`VendorResponseTimeoutService.java`:
```java
package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderSystemRepository;
import org.springframework.stereotype.Service;

import java.time.Clock;

@Service
public class VendorResponseTimeoutService {

    private final OrderSystemRepository system;
    private final VendorResponseWindow window;
    private final Clock clock;

    public VendorResponseTimeoutService(OrderSystemRepository system, VendorResponseWindow window, Clock clock) {
        this.system = system;
        this.window = window;
        this.clock = clock;
    }

    public int cancelUnanswered() {
        var now = clock.instant();
        return system.expireUnansweredPaid(now.minus(window.duration()), now);
    }
}
```
`VendorResponseTimeoutJob.java`:
```java
package com.amansi.cartordering.application;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
public class VendorResponseTimeoutJob {

    private final VendorResponseTimeoutService service;

    public VendorResponseTimeoutJob(VendorResponseTimeoutService service) {
        this.service = service;
    }

    @Scheduled(fixedDelayString = "${amansi.orders.vendor-response-scan-interval:PT30S}")
    public void runOnce() {
        service.cancelUnanswered();
    }
}
```
`OrderSystemRepository`: add `int expireUnansweredPaid(Instant paidBefore, Instant now);` and rename `cancelledAmong` to `closedWithoutFulfilmentAmong`. `OrderSystemRepositoryImpl`:
```java
    @Override
    public int expireUnansweredPaid(Instant paidBefore, Instant now) {
        return adminJdbc.update("""
            update cartordering.orders
            set status = 'CANCELLED', cancelled_at = ?, cancel_reason = 'VENDOR_NO_RESPONSE', updated_at = ?
            where status = 'PLACED' and paid_at < ?
            """, Timestamp.from(now), Timestamp.from(now), Timestamp.from(paidBefore));
    }
```
and the renamed query uses `status in ('CANCELLED', 'REJECTED') and id in (:ids)`. `OrderPaymentQuery`: rename the method to `closedWithoutFulfilmentAmong` delegating to the system repository; update its caller in `PaymentReconciler` (both sweeps) and every test.

`application.yml`, inside the existing `amansi.orders:` block add:
```yaml
    vendor-response-minutes: 15
    vendor-response-scan-interval: PT30S
```

- [ ] **Step 4: Run to verify** — separate calls: `VendorResponseWindowTests,OrderSystemRepositoryIntegrationTests`, `VendorResponseTimeoutIntegrationTests`, `OrderPaymentServicesIntegrationTests`, `PaymentFlowIntegrationTests`, `ModularityTests` — Expected: PASS.

- [ ] **Step 5: Commit**
```bash
git add src/main src/test
git commit -m "feat: cancel paid orders the vendor never answers, and refund rejected orders too"
```

---

### Task 4: `VendorOrderService`

**Files:**
- Create: `backend/src/main/java/com/amansi/cartordering/application/VendorOrderDetail.java`, `VendorOrderService.java`
- Test: `backend/src/test/java/com/amansi/cartordering/application/VendorOrderServiceIntegrationTests.java`

**Interfaces:**
- Consumes: `VendorOrderRepository`, `Order` transitions, `VendorResponseWindow`, `VendorResponseTimeoutService`, `Clock`.
- Produces:
  - `VendorOrderDetail(Order order, @Nullable Instant respondBy)`
  - `VendorOrderService`, every public method `@Transactional @TenantScoped @RequiresVendorPermission(...)`: `Page<VendorOrderDetail> list(Set<OrderStatus> statuses, VendorOrderSort sort, PageRequest pageRequest)`, `Map<OrderStatus, Long> counts()` (a map with an entry for every paid status, zero when absent), `VendorOrderDetail get(UUID orderId)` (all `ORDER_READ`); `VendorOrderDetail accept(UUID)`, `reject(UUID, String reason)`, `startPreparing(UUID)`, `markReady(UUID)`, `cancel(UUID, String reason)` (all `ORDER_UPDATE`)
  - `VendorOrderService.PAID_STATUSES`: `EnumSet.complementOf(EnumSet.of(OrderStatus.PENDING_PAYMENT))`; an empty filter means all paid statuses; a filter containing `PENDING_PAYMENT` is `IllegalArgumentException`
  - Errors: missing or foreign or unpaid order `ResourceNotFoundException("order not found")`; invalid transition `ConflictException`; a lost race `ConflictException("the order changed while it was being updated, please refresh")`

- [ ] **Step 1: Write the failing test**

`VendorOrderServiceIntegrationTests.java` (extends `PostgresIntegrationTest`, `@SpringBootTest`, with a `@TestConfiguration` fixed `Clock` at `2026-09-26T12:00:00Z`; autowire `VendorOrderService service`, `OrderService customerOrders`, `VendorResponseTimeoutService timeout`, `VendorResponseWindow window`, the seed; a helper `asVendor(UUID businessId, VendorStaffRole role, Supplier<T> work)` that sets `TenantContext.set(TenantId.of(businessId))` and `VendorStaffActorContext.set(new ResolvedVendorStaffActor(UUID.randomUUID(), role))`, runs the work and clears both in `finally`; `asCustomer` as in `OrderServiceIntegrationTests`; seed a paid order with `orderWithTotal`, `orderLine`, `orderLineOption`, `markOrderPaid`):
```java
    @Test
    void theHappyPathRecordsEachStepAndTheStatuses() {
        var id = paidOrder(businessA, "AMS-AAAAAAAA", "PLACED");

        var accepted = asVendor(businessA, OWNER, () -> service.accept(id));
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
            assertThatThrownBy(() -> asVendor(businessA, OWNER, () -> service.accept(id))).isInstanceOf(ResourceNotFoundException.class);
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
            var accepted = asVendor(businessA, role, () -> service.accept(id));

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
            assertThatThrownBy(() -> service.accept(id)).isInstanceOf(AuthorizationDeniedException.class);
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
                    asVendor(businessA, OWNER, () -> service.accept(id));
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
    void aVendorAcceptAndACustomerCancelEndWithExactlyOneWinner() throws Exception {
        for (int round = 0; round < 10; round++) {
            var customer = UUID.randomUUID();
            var id = seed.orderWithTotal(customer, businessA, locationA, String.format("AMS-C%07d", round), "PLACED", 6890, NOON);
            seed.markOrderPaid(id, PAID_AT);
            var pool = Executors.newFixedThreadPool(2);
            var start = new CountDownLatch(1);
            Callable<Boolean> accept = () -> {
                start.await();
                try {
                    asVendor(businessA, OWNER, () -> service.accept(id));
                    return true;
                } catch (ConflictException lost) {
                    return false;
                }
            };
            Callable<Boolean> cancel = () -> {
                start.await();
                try {
                    asCustomer(customer, () -> customerOrders.cancel(customer, id));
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

            assertThat(acceptWon ^ cancelWon).as("exactly one winner in round " + round).isTrue();
            assertThat(seed.orderStatus(id)).isEqualTo(acceptWon ? "ACCEPTED" : "CANCELLED");
        }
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
                    asVendor(businessA, OWNER, () -> service.accept(id));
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
```
(`PAID_AT` is `NOON.minusSeconds(60)`; `paidOrder(business, reference, status)` seeds the order for that business's location with one line and one option and `markOrderPaid(id, PAID_AT)`; import the enum constants `OWNER`, `MANAGER`, `STAFF` from `VendorStaffRole`. `AuthorizationDeniedException` is `com.amansi.platform.api.AuthorizationDeniedException`; the other imports follow the existing tests.)

- [ ] **Step 2: Run to verify failure** — `./mvnw -o test -Dtest=VendorOrderServiceIntegrationTests` — Expected: compilation FAIL.

- [ ] **Step 3: Implement**

`VendorOrderDetail.java`:
```java
package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.Order;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record VendorOrderDetail(Order order, @Nullable Instant respondBy) {
}
```
`VendorOrderService.java`:
```java
package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.VendorOrderRepository;
import com.amansi.cartordering.domain.VendorOrderSort;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.EnumMap;
import java.util.EnumSet;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Consumer;

@Service
public class VendorOrderService {

    public static final Set<OrderStatus> PAID_STATUSES = EnumSet.complementOf(EnumSet.of(OrderStatus.PENDING_PAYMENT));

    private final VendorOrderRepository repository;
    private final VendorResponseWindow window;
    private final Clock clock;

    public VendorOrderService(VendorOrderRepository repository, VendorResponseWindow window, Clock clock) {
        this.repository = repository;
        this.window = window;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_READ)
    public Page<VendorOrderDetail> list(Set<OrderStatus> statuses, VendorOrderSort sort, PageRequest pageRequest) {
        if (statuses.contains(OrderStatus.PENDING_PAYMENT)) {
            throw new IllegalArgumentException("unpaid orders are not available to vendors");
        }
        var wanted = statuses.isEmpty() ? PAID_STATUSES : statuses;
        return repository.list(wanted, sort, pageRequest).map(this::detailOf);
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_READ)
    public Map<OrderStatus, Long> counts() {
        var counts = new EnumMap<OrderStatus, Long>(OrderStatus.class);
        PAID_STATUSES.forEach(status -> counts.put(status, 0L));
        counts.putAll(repository.counts());
        return counts;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_READ)
    public VendorOrderDetail get(UUID orderId) {
        return detailOf(load(orderId));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorOrderDetail accept(UUID orderId) {
        return apply(orderId, order -> order.accept(clock.instant()));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorOrderDetail reject(UUID orderId, String reason) {
        return apply(orderId, order -> order.reject(clock.instant(), reason));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorOrderDetail startPreparing(UUID orderId) {
        return apply(orderId, order -> order.startPreparing(clock.instant()));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorOrderDetail markReady(UUID orderId) {
        return apply(orderId, order -> order.markReady(clock.instant()));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.ORDER_UPDATE)
    public VendorOrderDetail cancel(UUID orderId, String reason) {
        return apply(orderId, order -> order.cancelByVendor(clock.instant(), reason));
    }

    private Order load(UUID orderId) {
        return repository.findById(orderId).orElseThrow(() -> new ResourceNotFoundException("order not found"));
    }

    private VendorOrderDetail apply(UUID orderId, Consumer<Order> transition) {
        var order = load(orderId);
        var previous = order.status();
        transition.accept(order);
        if (!repository.update(order, previous)) {
            throw new ConflictException("the order changed while it was being updated, please refresh");
        }
        return detailOf(order);
    }

    private VendorOrderDetail detailOf(Order order) {
        var respondBy = order.status() == OrderStatus.PLACED && order.paidAt() != null
            ? order.paidAt().plus(window.duration()) : null;
        return new VendorOrderDetail(order, respondBy);
    }
}
```
If `Page` has no `map(Function)` (it does in this codebase: `Page<T>.map`), use it; otherwise build a new `Page`.

- [ ] **Step 4: Run to verify** — `./mvnw -o test -Dtest=VendorOrderServiceIntegrationTests` (three separate runs for the concurrency tests), then `ModularityTests` — Expected: PASS every time.

- [ ] **Step 5: Commit**
```bash
git add src/main src/test
git commit -m "feat: vendor order service with tenant-scoped, permission-checked, compare-and-set transitions"
```

---

### Task 5: Vendor order endpoints

**Files:**
- Create: `backend/src/main/java/com/amansi/cartordering/interfaces/VendorOrderController.java`, `VendorOrderResponse.java`, `ReasonRequest.java`
- Test: `backend/src/test/java/com/amansi/cartordering/interfaces/VendorOrderControllerIntegrationTests.java`

**Interfaces:**
- Consumes: `VendorOrderService`, `VendorOrderDetail`, `CartResponse.Price` (same package; `Price.from(Money)`), `TenantContext`.
- Produces: the routes below. Response JSON field set (exact): `id, reference, status, statusReason, location{id,name}, lines[{productName, options[{name}], quantity, unitPrice, lineTotal}], subtotal, placedAt, paidAt, acceptedAt, preparingAt, readyAt, rejectedAt, cancelledAt, respondBy`. The list returns `{items, page, size, total}` of those. Counts returns an object with every paid status as a key.

| Call | Behavior |
|---|---|
| `GET /api/v1/vendor/orders?status=&sort=&page=&size=` | `status` comma-separated `OrderStatus` names (unknown name or `PENDING_PAYMENT` is 400), `sort` `newest` (default) or `oldest` (else 400), `page` default 0, `size` default 20 max 50 |
| `GET /api/v1/vendor/orders/counts` | `{ "PLACED": n, "ACCEPTED": n, "PREPARING": n, "READY_FOR_PICKUP": n, "REJECTED": n, "CANCELLED": n }` |
| `GET /api/v1/vendor/orders/{orderId}` | one order |
| `POST /{orderId}/accept`, `/prepare`, `/ready` | 200 with the order |
| `POST /{orderId}/reject`, `/cancel` | body `{ "reason": "..." }`, 200 with the order |

- [ ] **Step 1: Write the failing test**

`VendorOrderControllerIntegrationTests.java` (extends `PostgresRedisIntegrationTest`; `@SpringBootTest @AutoConfigureMockMvc @ActiveProfiles("test")`, the `OrderControllerIntegrationTests` boilerplate for the imports and the fixed-clock `@TestConfiguration`; tokens via `tokenService.issueAccessToken(staffAccountId, ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, Duration.ofMinutes(15))`; seed an ACTIVE business with `seed.business("Chez Awa", "ACTIVE")`, a location, `seed.staffAccount(business, "OWNER")` for the token, and paid orders as in Task 4):
```java
    @Test
    void everyRouteRequiresAVendorToken() throws Exception {
        var id = UUID.randomUUID();
        var customerToken = "Bearer " + tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));
        var reason = "{\"reason\":\"closed\"}";

        mockMvc.perform(get(BASE)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(BASE).header("Authorization", customerToken)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(BASE + "/counts")).andExpect(status().isUnauthorized());
        mockMvc.perform(get(BASE + "/" + id)).andExpect(status().isUnauthorized());
        for (var action : List.of("accept", "prepare", "ready")) {
            mockMvc.perform(post(BASE + "/" + id + "/" + action)).andExpect(status().isUnauthorized());
            mockMvc.perform(post(BASE + "/" + id + "/" + action).header("Authorization", customerToken)).andExpect(status().isUnauthorized());
        }
        for (var action : List.of("reject", "cancel")) {
            mockMvc.perform(post(BASE + "/" + id + "/" + action).contentType(MediaType.APPLICATION_JSON).content(reason)).andExpect(status().isUnauthorized());
        }
    }

    @Test
    void theListShowsOnlyPaidOrdersOfTheBusinessWithTheExactFieldSet() throws Exception {
        var id = paidOrder(businessA, "AMS-AAAAAAAA", "PLACED");
        paidOrder(businessB, "AMS-BBBBBBBB", "PLACED");
        seed.orderWithTotal(UUID.randomUUID(), businessA, locationA, "AMS-CCCCCCCC", "PENDING_PAYMENT", 6890, NOON);

        var body = mockMvc.perform(get(BASE).header("Authorization", tokenA))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items.length()").value(1))
            .andExpect(jsonPath("$.items[0].id").value(id.toString()))
            .andExpect(jsonPath("$.items[0].reference").value("AMS-AAAAAAAA"))
            .andExpect(jsonPath("$.items[0].status").value("PLACED"))
            .andExpect(jsonPath("$.items[0].location.name").value("Awa Hamdallaye"))
            .andExpect(jsonPath("$.items[0].lines[0].productName").value("Riz gras"))
            .andExpect(jsonPath("$.items[0].lines[0].options[0].name").value("Large"))
            .andExpect(jsonPath("$.items[0].subtotal.amountMinorUnits").value(5000))
            .andExpect(jsonPath("$.items[0].respondBy").exists())
            .andReturn().getResponse().getContentAsString();

        var order = new ObjectMapper().readTree(body).get("items").get(0);
        var fields = new TreeSet<String>();
        order.fieldNames().forEachRemaining(fields::add);
        assertThat(fields).containsExactlyInAnyOrder(
            "id", "reference", "status", "statusReason", "location", "lines", "subtotal", "placedAt", "paidAt",
            "acceptedAt", "preparingAt", "readyAt", "rejectedAt", "cancelledAt", "respondBy");
        assertThat(body).doesNotContain("customerId").doesNotContain("delivery").doesNotContain("latitude")
            .doesNotContain("landmark").doesNotContain("commission");
    }
```
(The page wrapper itself has a `total` key; the per-order check is the exact field set asserted above, which contains no `total`, `commission` or `deliveryFee` field.)
Further tests, each written in full in the same style:
- `statusFilterSortAndPagingWork`: `?status=PLACED&sort=oldest&size=1` returns the oldest placed order first, `page=1` the next; `?status=ACCEPTED,PREPARING` returns those only.
- `badFiltersAreBadRequests`: `?status=PENDING_PAYMENT`, `?status=NOPE`, `?sort=sideways`, `?page=-1`, `?size=0` each 400.
- `countsHaveEveryPaidStatusAndNeverUnpaid`: keys exactly the six paid statuses with the right numbers.
- `getReturnsOneOrder`, and foreign, unpaid and missing ids give the identical 404 (`$.code` `RESOURCE_NOT_FOUND`, same `detail`).
- `theActionsMoveTheOrderAndReturnIt`: accept then prepare then ready return 200 with the new `status` and the timestamp fields set; `respondBy` is absent (null) after accept.
- `rejectAndCancelNeedAReason`: missing body, `{}`, blank and 201-character reasons are 400; a valid reason returns 200 with `statusReason` echoed trimmed and `status` `REJECTED` / `CANCELLED`.
- `invalidTransitionsAre409`: `prepare` on `PLACED`, `accept` twice, `cancel` on `PLACED`, each 409 `CONFLICT`.
- `everyRoleCanAct`: an OWNER, a MANAGER and a STAFF account (`seed.staffAccount(business, role)`) can each accept a placed order.
- `theCustomerSeesTheVendorOutcomeButCannotCancelAfterAcceptance` is Task 6.

- [ ] **Step 2: Run to verify failure** — `./mvnw -o test -Dtest=VendorOrderControllerIntegrationTests` — Expected: FAIL (404 or compilation).

- [ ] **Step 3: Implement**

`ReasonRequest.java`:
```java
package com.amansi.cartordering.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ReasonRequest(@NotBlank @Size(max = 200) String reason) {
}
```
`VendorOrderResponse.java`:
```java
package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.VendorOrderDetail;
import com.amansi.cartordering.interfaces.CartResponse.Price;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record VendorOrderResponse(
    UUID id,
    String reference,
    String status,
    @Nullable String statusReason,
    Location location,
    List<Line> lines,
    Price subtotal,
    Instant placedAt,
    @Nullable Instant paidAt,
    @Nullable Instant acceptedAt,
    @Nullable Instant preparingAt,
    @Nullable Instant readyAt,
    @Nullable Instant rejectedAt,
    @Nullable Instant cancelledAt,
    @Nullable Instant respondBy) {

    public record Location(UUID id, String name) {
    }

    public record Option(String name) {
    }

    public record Line(String productName, List<Option> options, int quantity, Price unitPrice, Price lineTotal) {
    }

    static VendorOrderResponse from(VendorOrderDetail detail) {
        var order = detail.order();
        return new VendorOrderResponse(
            order.id(), order.reference(), order.status().name(), order.statusReason(),
            new Location(order.locationId(), order.locationName()),
            order.lines().stream()
                .map(line -> new Line(
                    line.productName(), line.options().stream().map(option -> new Option(option.optionName())).toList(),
                    line.quantity(), Price.from(line.unitPrice()), Price.from(line.lineTotal())))
                .toList(),
            Price.from(order.quote().subtotal()), order.placedAt(), order.paidAt(), order.acceptedAt(),
            order.preparingAt(), order.readyAt(), order.rejectedAt(), order.cancelledAt(), detail.respondBy());
    }
}
```
`VendorOrderController.java`:
```java
package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.VendorOrderService;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.VendorOrderSort;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Arrays;
import java.util.EnumSet;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/orders")
public class VendorOrderController {

    private static final int MAX_PAGE_SIZE = 50;

    private final VendorOrderService service;

    public VendorOrderController(VendorOrderService service) {
        this.service = service;
    }

    @GetMapping
    public Page<VendorOrderResponse> list(
            @RequestParam(required = false) String status,
            @RequestParam(defaultValue = "newest") String sort,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return service.list(statusesOf(status), sortOf(sort), PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(VendorOrderResponse::from);
    }

    @GetMapping("/counts")
    public Map<String, Long> counts() {
        var counts = new LinkedHashMap<String, Long>();
        service.counts().forEach((orderStatus, total) -> counts.put(orderStatus.name(), total));
        return counts;
    }

    @GetMapping("/{orderId}")
    public VendorOrderResponse get(@PathVariable UUID orderId) {
        return VendorOrderResponse.from(service.get(orderId));
    }

    @PostMapping("/{orderId}/accept")
    public VendorOrderResponse accept(@PathVariable UUID orderId) {
        return VendorOrderResponse.from(service.accept(orderId));
    }

    @PostMapping("/{orderId}/reject")
    public VendorOrderResponse reject(@PathVariable UUID orderId, @Valid @RequestBody ReasonRequest request) {
        return VendorOrderResponse.from(service.reject(orderId, request.reason()));
    }

    @PostMapping("/{orderId}/prepare")
    public VendorOrderResponse prepare(@PathVariable UUID orderId) {
        return VendorOrderResponse.from(service.startPreparing(orderId));
    }

    @PostMapping("/{orderId}/ready")
    public VendorOrderResponse ready(@PathVariable UUID orderId) {
        return VendorOrderResponse.from(service.markReady(orderId));
    }

    @PostMapping("/{orderId}/cancel")
    public VendorOrderResponse cancel(@PathVariable UUID orderId, @Valid @RequestBody ReasonRequest request) {
        return VendorOrderResponse.from(service.cancel(orderId, request.reason()));
    }

    private static Set<OrderStatus> statusesOf(String status) {
        if (status == null || status.isBlank()) {
            return EnumSet.noneOf(OrderStatus.class);
        }
        try {
            var statuses = EnumSet.noneOf(OrderStatus.class);
            Arrays.stream(status.split(",")).map(String::trim).map(OrderStatus::valueOf).forEach(statuses::add);
            return statuses;
        } catch (IllegalArgumentException unknown) {
            throw new IllegalArgumentException("unknown order status");
        }
    }

    private static VendorOrderSort sortOf(String sort) {
        return switch (sort) {
            case "newest" -> VendorOrderSort.NEWEST;
            case "oldest" -> VendorOrderSort.OLDEST;
            default -> throw new IllegalArgumentException("sort must be newest or oldest");
        };
    }
}
```
The controller takes no business id from anywhere: `VendorTenantContextFilter` sets the tenant from the token and the service is `@TenantScoped`.

- [ ] **Step 4: Run to verify** — `./mvnw -o test -Dtest='VendorOrderControllerIntegrationTests,VendorOrderServiceIntegrationTests,OrderControllerIntegrationTests,ModularityTests'` (separate calls) — Expected: PASS.

- [ ] **Step 5: Commit**
```bash
git add src/main src/test
git commit -m "feat: vendor order endpoints"
```

---

### Task 6: The customer sees the vendor outcome

**Files:**
- Modify: `backend/src/main/java/com/amansi/cartordering/interfaces/OrderResponse.java`
- Test: extend `backend/src/test/java/com/amansi/cartordering/interfaces/OrderControllerIntegrationTests.java`

**Interfaces:**
- `OrderResponse` (customer) gains `@Nullable String statusReason`, `@Nullable Instant acceptedAt`, `@Nullable Instant preparingAt`, `@Nullable Instant readyAt`, `@Nullable Instant rejectedAt`, placed after `paidAt` (`statusReason` after `cancelledAt`), and `from(Order)` fills them. Nothing else about the customer responses changes.

- [ ] **Step 1: Write the failing tests** (in `OrderControllerIntegrationTests`, using the existing seeded-order helpers and the new `setOrderStatusReason`; the customer id comes from the token's account id as in the existing tests)
```java
    @Test
    void aRejectedOrderShowsItsStatusAndReasonToTheCustomer() throws Exception {
        var id = seedOrderFor(customerId, "REJECTED");
        seed.setOrderStatusReason(id, "closed early");

        mockMvc.perform(get(ORDERS + "/" + id).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("REJECTED"))
            .andExpect(jsonPath("$.statusReason").value("closed early"));
    }

    @Test
    void aVendorCancelledOrderShowsItsReason() throws Exception {
        var id = seedOrderFor(customerId, "CANCELLED");
        seed.setOrderStatusReason(id, "out of rice");

        mockMvc.perform(get(ORDERS + "/" + id).header("Authorization", customerToken))
            .andExpect(jsonPath("$.status").value("CANCELLED"))
            .andExpect(jsonPath("$.statusReason").value("out of rice"));
    }

    @Test
    void theCustomerCannotCancelAfterTheVendorAccepted() throws Exception {
        for (var status : List.of("ACCEPTED", "PREPARING", "READY_FOR_PICKUP", "REJECTED")) {
            var id = seedOrderFor(customerId, status);

            mockMvc.perform(post(ORDERS + "/" + id + "/cancel").header("Authorization", customerToken))
                .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CONFLICT"));
            assertThat(seed.orderStatus(id)).isEqualTo(status);
        }
    }

    @Test
    void thePlacedOrderCanStillBeCancelledByTheCustomer() throws Exception {
        var id = seedOrderFor(customerId, "PLACED");

        mockMvc.perform(post(ORDERS + "/" + id + "/cancel").header("Authorization", customerToken))
            .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("CANCELLED"));
    }

```
(`seedOrderFor(customerId, status)` seeds an order with lines for that customer via `orderWithTotal`, `orderLine` and `markOrderPaid`, and returns the id.)

- [ ] **Step 2: Run to verify failure** — `./mvnw -o test -Dtest=OrderControllerIntegrationTests` — Expected: FAIL (`statusReason` missing).

- [ ] **Step 3: Implement** the five new components in `OrderResponse` and map them in `from(Order)`.

- [ ] **Step 4: Run to verify** — `./mvnw -o test -Dtest='OrderControllerIntegrationTests,OrderServiceIntegrationTests,ModularityTests'` — Expected: PASS.

- [ ] **Step 5: Commit**
```bash
git add src/main src/test
git commit -m "feat: customers see the vendor status and reason on their orders"
```

---

### Task 7: Refunds for rejected, vendor-cancelled and timed-out orders

**Files:**
- Test only: extend `backend/src/test/java/com/amansi/paymentscommission/application/PaymentFlowIntegrationTests.java` (main code was changed in Task 3)

- [ ] **Step 1: Write the tests** (reuse the class's helpers `pendingOrder`, `startAndGetReference`, `webhook`, `reconciler`, `provider`, `system`, `seed`; autowire `VendorResponseTimeoutService` and `VendorOrderService` as needed; set the actor contexts for the vendor call as in Task 4)
```java
    @Test
    void aRejectedPaidOrderIsRefundedOnceInFull() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        asVendor(businessId, () -> vendorOrders.reject(orderId, "closed early"));

        reconciler.runOnce();
        reconciler.runOnce();

        var payment = system.findByProviderReferenceForUpdate(reference).orElseThrow();
        assertThat(seed.orderStatus(orderId)).isEqualTo("REJECTED");
        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(provider.refundKeys()).containsExactly("refund-" + payment.id());
    }

    @Test
    void aVendorCancelledAcceptedOrderIsRefunded() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        asVendor(businessId, () -> vendorOrders.accept(orderId));
        asVendor(businessId, () -> vendorOrders.cancel(orderId, "out of rice"));

        reconciler.runOnce();

        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.REFUNDED);
    }

    @Test
    void anUnansweredPaidOrderIsCancelledByTheTimeoutAndRefunded() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        seed.markOrderPaid(orderId, NOON.minus(Duration.ofMinutes(16)));

        var cancelled = timeout.cancelUnanswered();
        reconciler.runOnce();
        reconciler.runOnce();

        var payment = system.findByProviderReferenceForUpdate(reference).orElseThrow();
        assertThat(cancelled).isEqualTo(1);
        assertThat(seed.orderStatus(orderId)).isEqualTo("CANCELLED");
        assertThat(seed.orderCancelReason(orderId)).isEqualTo("VENDOR_NO_RESPONSE");
        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(provider.refundKeys()).containsExactly("refund-" + payment.id());
    }

    @Test
    void activeVendorStatesAreNeverRefunded() {
        for (var status : List.of("ACCEPTED", "PREPARING", "READY_FOR_PICKUP")) {
            var customer = UUID.randomUUID();
            var orderId = pendingOrder(customer);
            var reference = startAndGetReference(customer, orderId);
            webhook("evt_" + status, PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
            seed.setOrderStatus(orderId, status);

            reconciler.runOnce();

            assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.CAPTURED);
        }
        assertThat(provider.refundKeys()).isEmpty();
    }
```
(`asVendor(businessId, work)` sets `TenantContext` and a `VendorStaffActorContext` for the business the seeded order belongs to; take the business id from the class's seeded restaurant.)

- [ ] **Step 2: Run** — `./mvnw -o test -Dtest=PaymentFlowIntegrationTests` (one call; then two more separate calls for stability) — Expected: PASS (the behavior exists from Tasks 3 and 4; if a test fails, the wiring in Task 3 or 4 is wrong: report and fix there).

- [ ] **Step 3: Commit**
```bash
git add src/test
git commit -m "test: rejected, vendor-cancelled and timed-out orders are refunded once and active ones never are"
```

---

### Task 8: Panel foundations: types, queries, helpers, BFF route, test setup

**Files (all under `web/vendor/`):**
- Create: `lib/orders/types.ts`, `lib/orders/queries.ts`, `lib/orders/actions.ts`, `lib/orders/status.ts`, `lib/orders/countdown.ts`, `app/api/orders/[...path]/route.ts`, `vitest.setup.ts`
- Modify: `vitest.config.ts`
- Test: `lib/orders/status.test.ts`, `lib/orders/countdown.test.ts`, `lib/orders/queries.test.ts`, `app/api/orders/route.test.ts`

**Interfaces (Produces):**
- `lib/orders/types.ts`: `OrderStatus` (`"PLACED" | "ACCEPTED" | "PREPARING" | "READY_FOR_PICKUP" | "REJECTED" | "CANCELLED"`), `OrderLine`, `VendorOrder` (matches the API response: `id, reference, status, statusReason, location{id,name}, lines, subtotal, placedAt, paidAt, acceptedAt, preparingAt, readyAt, rejectedAt, cancelledAt, respondBy`; nullable fields typed `string | null`), `OrderPage`, `OrderCounts` (`Record<OrderStatus, number>`), `OrderAction` (`"accept" | "reject" | "prepare" | "ready" | "cancel"`), `OrderSort` (`"newest" | "oldest"`)
- `lib/orders/status.ts`: `ORDER_STATUS_LABELS`, `orderStatusVariant(status)`, `availableActions(status): OrderAction[]` (`PLACED` gives `accept, reject`; `ACCEPTED` gives `prepare, cancel`; `PREPARING` gives `ready`; the rest none), `actionRequiresReason(action)` (`reject`, `cancel`), `ACTIVE_STATUSES`, `HISTORY_STATUSES`, `NEW_STATUSES`, `PREPARING_STATUSES`, `READY_STATUSES`
- `lib/orders/countdown.ts`: `remainingMs(respondBy, now)` and `formatCountdown(remainingMs)` (`"12:40"`, `"0:05"`, `"0:00"` when expired)
- `lib/orders/queries.ts`: `ORDERS_KEY`, `orderCountsKey`, `buildOrdersPath({ statuses, sort, page, size })`, `fetchOrders`, `fetchOrderCounts`, `fetchOrder`, `ORDERS_REFETCH_INTERVAL_MS = 20000`
- `lib/orders/actions.ts`: `runOrderAction(orderId, action, reason?)`
- BFF `app/api/orders/[...path]/route.ts`: forwards `GET`/`POST` to `/api/v1/vendor/orders/<path>` with the query string, allowing only these shapes: `[]` (list), `["counts"]`, `[<uuid>]`, `[<uuid>, accept|reject|prepare|ready|cancel]`; anything else is 404 without calling the backend

- [ ] **Step 1: Read the framework guide.** Read the relevant pages of `web/vendor/node_modules/next/dist/docs/` for route handlers (dynamic segments, `params` as a promise, request/response helpers) before writing the route, as `web/vendor/AGENTS.md` requires.

- [ ] **Step 2: Write the failing tests** (Vitest, node environment; no comments):

`lib/orders/status.test.ts`:
```ts
import { describe, expect, it } from "vitest";
import {
  ACTIVE_STATUSES,
  HISTORY_STATUSES,
  actionRequiresReason,
  availableActions,
  orderStatusVariant,
} from "./status";

describe("order status helpers", () => {
  it("offers the vendor actions valid for each status", () => {
    expect(availableActions("PLACED")).toEqual(["accept", "reject"]);
    expect(availableActions("ACCEPTED")).toEqual(["prepare", "cancel"]);
    expect(availableActions("PREPARING")).toEqual(["ready"]);
    expect(availableActions("READY_FOR_PICKUP")).toEqual([]);
    expect(availableActions("REJECTED")).toEqual([]);
    expect(availableActions("CANCELLED")).toEqual([]);
  });

  it("requires a reason only to reject or cancel", () => {
    expect(actionRequiresReason("reject")).toBe(true);
    expect(actionRequiresReason("cancel")).toBe(true);
    expect(actionRequiresReason("accept")).toBe(false);
    expect(actionRequiresReason("prepare")).toBe(false);
    expect(actionRequiresReason("ready")).toBe(false);
  });

  it("groups the statuses into active and history without overlap", () => {
    expect(ACTIVE_STATUSES).toEqual(["PLACED", "ACCEPTED", "PREPARING", "READY_FOR_PICKUP"]);
    expect(HISTORY_STATUSES).toEqual(["REJECTED", "CANCELLED"]);
    expect(ACTIVE_STATUSES.filter((status) => HISTORY_STATUSES.includes(status))).toEqual([]);
  });

  it("gives every status a badge variant", () => {
    for (const status of [...ACTIVE_STATUSES, ...HISTORY_STATUSES]) {
      expect(orderStatusVariant(status)).toBeTruthy();
    }
  });
});
```
`lib/orders/countdown.test.ts`:
```ts
import { describe, expect, it } from "vitest";
import { formatCountdown, remainingMs } from "./countdown";

describe("countdown", () => {
  const respondBy = "2026-09-26T12:15:00Z";

  it("computes the remaining time and never goes negative", () => {
    expect(remainingMs(respondBy, new Date("2026-09-26T12:02:20Z").getTime())).toBe(12 * 60_000 + 40_000);
    expect(remainingMs(respondBy, new Date("2026-09-26T12:15:00Z").getTime())).toBe(0);
    expect(remainingMs(respondBy, new Date("2026-09-26T12:20:00Z").getTime())).toBe(0);
  });

  it("formats minutes and seconds", () => {
    expect(formatCountdown(12 * 60_000 + 40_000)).toBe("12:40");
    expect(formatCountdown(5_000)).toBe("0:05");
    expect(formatCountdown(0)).toBe("0:00");
    expect(formatCountdown(61_000)).toBe("1:01");
  });
});
```
`lib/orders/queries.test.ts`:
```ts
import { describe, expect, it } from "vitest";
import { buildOrdersPath } from "./queries";

describe("buildOrdersPath", () => {
  it("builds the list query with statuses, sort, page and size", () => {
    expect(buildOrdersPath({ statuses: ["PLACED", "ACCEPTED"], sort: "oldest", page: 1, size: 20 })).toBe(
      "/api/orders?status=PLACED%2CACCEPTED&sort=oldest&page=1&size=20",
    );
  });

  it("omits the status filter when there are none", () => {
    expect(buildOrdersPath({ statuses: [], sort: "newest", page: 0, size: 20 })).toBe(
      "/api/orders?sort=newest&page=0&size=20",
    );
  });
});
```
`app/api/orders/route.test.ts` (mock `@/lib/api/server`'s `apiFetch` with `vi.mock`; import `GET`/`POST` from `./[...path]/route` and call them with `new Request(...)` and `{ params: Promise.resolve({ path: [...] }) }`):
- forwards `[]` to `/api/v1/vendor/orders` with the incoming query string;
- forwards `["counts"]`, a UUID, and `[uuid, "accept"]` with `POST`, and forwards a JSON body for `reject` and `cancel`;
- returns 404 and never calls `apiFetch` for `["..", "x"]`, `["not-a-uuid"]`, `[uuid, "delete"]`, `[uuid, "accept", "extra"]`, `["counts", "extra"]`;
- maps an `ApiError` from `apiFetch` to its status and normalized body (`{status, detail, code, traceId}`).

- [ ] **Step 3: Run to verify failure** — `pnpm test` (in `web/vendor`) — Expected: FAIL (modules missing).

- [ ] **Step 4: Implement**

`lib/orders/types.ts`:
```ts
import type { Money } from "@/lib/menu/types";

export type OrderStatus = "PLACED" | "ACCEPTED" | "PREPARING" | "READY_FOR_PICKUP" | "REJECTED" | "CANCELLED";

export type OrderAction = "accept" | "reject" | "prepare" | "ready" | "cancel";

export type OrderSort = "newest" | "oldest";

export type OrderLine = {
  productName: string;
  options: { name: string }[];
  quantity: number;
  unitPrice: Money;
  lineTotal: Money;
};

export type VendorOrder = {
  id: string;
  reference: string;
  status: OrderStatus;
  statusReason: string | null;
  location: { id: string; name: string };
  lines: OrderLine[];
  subtotal: Money;
  placedAt: string;
  paidAt: string | null;
  acceptedAt: string | null;
  preparingAt: string | null;
  readyAt: string | null;
  rejectedAt: string | null;
  cancelledAt: string | null;
  respondBy: string | null;
};

export type OrderPage = { items: VendorOrder[]; page: number; size: number; total: number };

export type OrderCounts = Record<OrderStatus, number>;
```
(If `Money` is not exported from `@/lib/menu/types`, import it from wherever `lib/menu/format.ts` gets it.)

`lib/orders/status.ts`:
```ts
import type { OrderAction, OrderStatus } from "./types";

export const ACTIVE_STATUSES: OrderStatus[] = ["PLACED", "ACCEPTED", "PREPARING", "READY_FOR_PICKUP"];
export const HISTORY_STATUSES: OrderStatus[] = ["REJECTED", "CANCELLED"];
export const ALL_STATUSES: OrderStatus[] = [...ACTIVE_STATUSES, ...HISTORY_STATUSES];
export const NEW_STATUSES: OrderStatus[] = ["PLACED"];
export const PREPARING_STATUSES: OrderStatus[] = ["ACCEPTED", "PREPARING"];
export const READY_STATUSES: OrderStatus[] = ["READY_FOR_PICKUP"];

export const ORDER_STATUS_LABELS: Record<OrderStatus, string> = {
  PLACED: "New",
  ACCEPTED: "Accepted",
  PREPARING: "Preparing",
  READY_FOR_PICKUP: "Ready for pickup",
  REJECTED: "Rejected",
  CANCELLED: "Cancelled",
};

export const ORDER_ACTION_LABELS: Record<OrderAction, string> = {
  accept: "Accept",
  reject: "Reject",
  prepare: "Start preparing",
  ready: "Mark ready",
  cancel: "Cancel order",
};

export function orderStatusVariant(status: OrderStatus): "default" | "secondary" | "destructive" | "outline" {
  switch (status) {
    case "PLACED":
      return "default";
    case "ACCEPTED":
    case "PREPARING":
      return "secondary";
    case "READY_FOR_PICKUP":
      return "outline";
    case "REJECTED":
    case "CANCELLED":
      return "destructive";
  }
}

export function availableActions(status: OrderStatus): OrderAction[] {
  switch (status) {
    case "PLACED":
      return ["accept", "reject"];
    case "ACCEPTED":
      return ["prepare", "cancel"];
    case "PREPARING":
      return ["ready"];
    default:
      return [];
  }
}

export function actionRequiresReason(action: OrderAction): boolean {
  return action === "reject" || action === "cancel";
}
```
`lib/orders/countdown.ts`:
```ts
export function remainingMs(respondBy: string, now: number): number {
  return Math.max(0, new Date(respondBy).getTime() - now);
}

export function formatCountdown(remaining: number): string {
  const totalSeconds = Math.floor(remaining / 1000);
  const minutes = Math.floor(totalSeconds / 60);
  const seconds = totalSeconds % 60;
  return `${minutes}:${seconds.toString().padStart(2, "0")}`;
}
```
`lib/orders/queries.ts`:
```ts
import { clientFetch } from "@/lib/api/client";
import type { OrderCounts, OrderPage, OrderSort, OrderStatus, VendorOrder } from "./types";

export const ORDERS_KEY = ["orders"] as const;
export const ORDER_COUNTS_KEY = ["orders", "counts"] as const;
export const ORDERS_REFETCH_INTERVAL_MS = 20_000;

export type OrdersQuery = { statuses: OrderStatus[]; sort: OrderSort; page: number; size: number };

export function buildOrdersPath({ statuses, sort, page, size }: OrdersQuery): string {
  const params = new URLSearchParams();
  if (statuses.length > 0) {
    params.set("status", statuses.join(","));
  }
  params.set("sort", sort);
  params.set("page", String(page));
  params.set("size", String(size));
  return `/api/orders?${params.toString()}`;
}

export const fetchOrders = (query: OrdersQuery) => clientFetch<OrderPage>(buildOrdersPath(query));
export const fetchOrderCounts = () => clientFetch<OrderCounts>("/api/orders/counts");
export const fetchOrder = (orderId: string) => clientFetch<VendorOrder>(`/api/orders/${orderId}`);
```
`lib/orders/actions.ts`:
```ts
import { clientFetch } from "@/lib/api/client";
import { actionRequiresReason } from "./status";
import type { OrderAction, VendorOrder } from "./types";

export function runOrderAction(orderId: string, action: OrderAction, reason?: string): Promise<VendorOrder> {
  return clientFetch<VendorOrder>(`/api/orders/${orderId}/${action}`, {
    method: "POST",
    body: actionRequiresReason(action) ? { reason } : undefined,
  });
}
```
`app/api/orders/[...path]/route.ts`:
```ts
import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";

const UUID_PATTERN = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const ACTIONS = new Set(["accept", "reject", "prepare", "ready", "cancel"]);

type RouteContext = { params: Promise<{ path?: string[] }> };

function isKnownPath(path: string[]): boolean {
  if (path.length === 0) {
    return true;
  }
  if (path.length === 1) {
    return path[0] === "counts" || UUID_PATTERN.test(path[0]);
  }
  return path.length === 2 && UUID_PATTERN.test(path[0]) && ACTIONS.has(path[1]);
}

async function forward(request: Request, { params }: RouteContext) {
  const { path = [] } = await params;
  if (!isKnownPath(path)) {
    return NextResponse.json({ status: 404, detail: "Unknown order resource." }, { status: 404 });
  }

  try {
    const hasBody = request.method === "POST" && path.length === 2;
    const body = hasBody ? await request.json().catch(() => undefined) : undefined;
    const target = path.map(encodeURIComponent).join("/");
    const search = new URL(request.url).search;
    const result = await apiFetch(`/api/v1/vendor/orders${target === "" ? "" : `/${target}`}${search}`, {
      method: request.method,
      body,
    });
    return result === undefined ? new NextResponse(null, { status: 204 }) : NextResponse.json(result);
  } catch (error) {
    return apiErrorResponse(error);
  }
}

export const GET = forward;
export const POST = forward;
```
If the App Router does not match `/api/orders` (no path segments) with a required catch-all `[...path]`, rename the folder segment to the optional catch-all `[[...path]]` (the guide in `node_modules/next/dist/docs/` says which), keep the test path in step, and note it in the report.

`vitest.config.ts`:
```ts
import { fileURLToPath } from "node:url";
import { defineConfig } from "vitest/config";

export default defineConfig({
  resolve: {
    alias: { "@": fileURLToPath(new URL(".", import.meta.url)) },
  },
  esbuild: { jsx: "automatic" },
  test: {
    environment: "node",
    environmentMatchGlobs: [["**/*.test.tsx", "jsdom"]],
    globals: true,
    setupFiles: ["./vitest.setup.ts"],
  },
});
```
`vitest.setup.ts`:
```ts
import "@testing-library/jest-dom/vitest";
```
If this Vitest version rejects `environmentMatchGlobs`, use the equivalent supported mechanism (for example `projects` with a node project and a jsdom project) so `*.test.ts` stays node and `*.test.tsx` runs in jsdom; the existing `lib/config/env.test.ts` and `components/navigation/nav-config.test.ts` must keep passing unchanged.

- [ ] **Step 5: Run to verify** — `pnpm test`, `pnpm typecheck`, `pnpm lint` — Expected: all PASS.

- [ ] **Step 6: Commit**
```bash
git add web/vendor
git commit -m "feat: vendor panel order types, queries, helpers and the orders BFF route"
```
(Stage only `web/vendor` files you created or changed; never `pnpm-lock.yaml` changes you did not make on purpose.)

---

### Task 9: Panel: the orders list pages

**Files (under `web/vendor/`):**
- Create: `components/orders/order-status-badge.tsx`, `components/orders/respond-countdown.tsx`, `components/orders/order-list.tsx`, `components/orders/orders-page.tsx`, `hooks/use-now.ts`
- Modify: `app/(dashboard)/orders/active/page.tsx`, `all/page.tsx`, `history/page.tsx`
- Test: `components/orders/order-list.test.tsx`, `components/orders/orders-page.test.tsx`

**Behavior:**
- `OrdersPage` props: `{ title: string; statuses: OrderStatus[]; tabs?: { label: string; statuses: OrderStatus[]; sort: OrderSort }[]; defaultSort: OrderSort; showStatusFilter?: boolean; emptyTitle: string; emptyDescription: string }`.
- **Active** (`/orders/active`): title "Active Orders", `statuses = ACTIVE_STATUSES`, three tabs: New (`NEW_STATUSES`, `oldest`), Preparing (`PREPARING_STATUSES`, `newest`), Ready (`READY_STATUSES`, `newest`), each label followed by its count badge from `fetchOrderCounts` (the New tab's count is `counts.PLACED`, Preparing is `ACCEPTED + PREPARING`, Ready is `READY_FOR_PICKUP`).
- **History** (`/orders/history`): "Order History", `HISTORY_STATUSES`, `newest`, no tabs.
- **All** (`/orders/all`): "All Orders", every status, `newest`, with a status filter (`Select` with "All statuses" plus each status).
- Data: `useQuery({ queryKey: [...ORDERS_KEY, statuses, sort, page], queryFn: () => fetchOrders(...), refetchInterval: ORDERS_REFETCH_INTERVAL_MS, refetchOnWindowFocus: true })` and the counts query with the same interval; a Refresh button (`RefreshCw` icon) calls `refetch` for both; a paged list (page size 20) with Previous/Next buttons and a "Showing X of Y" line; loading skeletons (`Skeleton`); an `ErrorState` on failure; the existing `EmptyState` when there are no orders ("Your new orders will appear here.").
- `OrderList` renders a `Table` with columns Reference, Location, Items (count and the first product name), Subtotal (`formatMoney`), Status (badge), and for `PLACED` orders a `RespondCountdown`; each row is clickable and calls `onSelect(order)`.
- `RespondCountdown` uses `useNow(1000)` (a hook that returns `Date.now()` refreshed every second, cleaning up its interval) and shows "Respond within 12:40"; when the remaining time is 0 it shows "Waiting for refresh" in a muted style.
- Selecting an order opens the detail sheet (Task 10); in this task pass `onSelect` a callback that stores the selected order id in state and render `<OrderDetailSheet orderId={selectedId} onClose=... />` only after Task 10 exists: for this task render nothing on select (the wiring is added in Task 10).

- [ ] **Step 1: Write the failing tests** (`*.test.tsx`, jsdom, Testing Library; wrap components in a `QueryClientProvider` with `retry: false`; mock `@/lib/orders/queries` with `vi.mock` returning canned data; mock the auth provider hook the way other components read it (`useAuth`) only if a component uses it in this task; use `fireEvent`, not `user-event`, which is not a dependency):
- `order-list.test.tsx`: renders one row per order with reference, location name, subtotal formatted as `5 000 FCFA` style via `formatMoney`, the status label, and the countdown text only for a `PLACED` order; calls `onSelect` with the clicked order; renders nothing but the table header for an empty list.
- `orders-page.test.tsx` (Active variant): shows the three tab buttons with their counts from the mocked counts; the New tab is selected by default and calls `fetchOrders` with `statuses ["PLACED"]` and `sort "oldest"`; clicking Preparing refetches with `["ACCEPTED","PREPARING"]` and `newest`; shows the empty state when the page has no items; shows the error state when `fetchOrders` rejects; the Refresh button triggers another fetch; the History variant queries `["REJECTED","CANCELLED"]`; the All variant shows the status filter and querying with the chosen status.

- [ ] **Step 2: Run to verify failure** — `pnpm test` — Expected: FAIL.

- [ ] **Step 3: Implement** the components following the behavior above and the conventions of `components/menu/products-page.tsx` (client components with `"use client"`, `@tanstack/react-query`, existing `ui/*` components, `EmptyState`, `ErrorState`, `formatMoney`), with no comments. Concretely:

`hooks/use-now.ts`:
```ts
"use client";

import { useEffect, useState } from "react";

export function useNow(intervalMs: number): number {
  const [now, setNow] = useState(() => Date.now());

  useEffect(() => {
    const timer = window.setInterval(() => setNow(Date.now()), intervalMs);
    return () => window.clearInterval(timer);
  }, [intervalMs]);

  return now;
}
```
`components/orders/order-status-badge.tsx`:
```tsx
import { Badge } from "@/components/ui/badge";
import { ORDER_STATUS_LABELS, orderStatusVariant } from "@/lib/orders/status";
import type { OrderStatus } from "@/lib/orders/types";

export function OrderStatusBadge({ status }: { status: OrderStatus }) {
  return <Badge variant={orderStatusVariant(status)}>{ORDER_STATUS_LABELS[status]}</Badge>;
}
```
`components/orders/respond-countdown.tsx`:
```tsx
"use client";

import { useNow } from "@/hooks/use-now";
import { formatCountdown, remainingMs } from "@/lib/orders/countdown";

export function RespondCountdown({ respondBy }: { respondBy: string }) {
  const remaining = remainingMs(respondBy, useNow(1000));

  if (remaining === 0) {
    return <span className="text-xs text-muted-foreground">Waiting for refresh</span>;
  }
  return <span className="text-xs text-muted-foreground">Respond within {formatCountdown(remaining)}</span>;
}
```
`order-list.tsx` and `orders-page.tsx` are written per the behavior section (a `Table` with `TableRow onClick`; the page holds `activeTab`, `statusFilter`, `page` state, resets `page` to 0 when the tab or filter changes, and computes tab counts from the counts query). Keep each file focused (list rendering in `order-list.tsx`, data and state in `orders-page.tsx`).

The three route pages become:
```tsx
import { OrdersPage } from "@/components/orders/orders-page";
import { ACTIVE_STATUSES, NEW_STATUSES, PREPARING_STATUSES, READY_STATUSES } from "@/lib/orders/status";

export default function Page() {
  return (
    <OrdersPage
      title="Active Orders"
      statuses={ACTIVE_STATUSES}
      defaultSort="oldest"
      tabs={[
        { label: "New", statuses: NEW_STATUSES, sort: "oldest" },
        { label: "Preparing", statuses: PREPARING_STATUSES, sort: "newest" },
        { label: "Ready", statuses: READY_STATUSES, sort: "newest" },
      ]}
      emptyTitle="No active orders"
      emptyDescription="Your new orders will appear here."
    />
  );
}
```
(History and All follow the same shape with their own props.)

- [ ] **Step 4: Run to verify** — `pnpm test`, `pnpm typecheck`, `pnpm lint` — Expected: PASS.

- [ ] **Step 5: Commit**
```bash
git add web/vendor
git commit -m "feat: vendor panel order lists with tabs, counts, polling and countdowns"
```

---

### Task 10: Panel: the order detail sheet, actions and the reason dialog

**Files (under `web/vendor/`):**
- Create: `components/orders/order-detail-sheet.tsx`, `components/orders/reason-dialog.tsx`, `components/orders/order-actions.tsx`
- Modify: `components/orders/orders-page.tsx` (wire selection to the sheet)
- Test: `components/orders/reason-dialog.test.tsx`, `components/orders/order-actions.test.tsx`, `components/orders/order-detail-sheet.test.tsx`

**Behavior:**
- `OrderDetailSheet` (`Sheet` like `product-form-sheet.tsx`): props `{ orderId: string | null; onClose: () => void }`. It loads the order with `useQuery` (`fetchOrder`, same refetch interval) and shows: reference and status badge, location name, the timestamps that are set (placed, paid, accepted, preparing, ready, rejected, cancelled), the status reason when present, the items (product, options, quantity, line total), the subtotal, and `OrderActions`.
- `OrderActions` props `{ order: VendorOrder; onDone: () => void }`: one button per `availableActions(order.status)`; hidden entirely when `useAuth().can("ORDER_UPDATE")` is false (show a muted "You can view orders but not change them." text instead); actions without a reason run immediately with a loading state and a success toast; `reject` and `cancel` open the `ReasonDialog`; after success it invalidates `ORDERS_KEY` (list, counts and detail) and calls `onDone`; on an `ApiError` with status 409 it shows the toast "This order was just changed, refreshed." and invalidates `ORDERS_KEY` without treating it as a crash; any other error shows its message in a toast.
- `ReasonDialog` props `{ open, title, confirmLabel, onConfirm(reason): Promise<void> | void, onCancel, pending }`: a `Dialog` with a `Textarea`; the confirm button is disabled while the trimmed reason is empty or over 200 characters or `pending`; a live "n/200" counter; the confirm passes the trimmed reason.
- The shipped list wires `onSelect` to open the sheet: `OrdersPage` keeps `selectedOrderId` state.

- [ ] **Step 1: Write the failing tests** (jsdom; mock `@/lib/orders/actions` (`runOrderAction`), `@/lib/orders/queries` (`fetchOrder`), `sonner` (`toast.success`/`toast.error`), and `@/components/providers/auth-provider` (`useAuth` returning `{ can: (permission) => permissions.has(permission) }` with a mutable set); wrap in `QueryClientProvider`):
- `reason-dialog.test.tsx`: confirm disabled for empty and whitespace-only text and for 201 characters, enabled for 1 and 200; the counter shows the length; confirm passes the trimmed text; cancel calls `onCancel`.
- `order-actions.test.tsx`: a `PLACED` order shows Accept and Reject; `ACCEPTED` shows Start preparing and Cancel order; `PREPARING` shows Mark ready; `READY_FOR_PICKUP`, `REJECTED`, `CANCELLED` show no buttons; without `ORDER_UPDATE` no buttons and the read-only note; clicking Accept calls `runOrderAction(id, "accept", undefined)` and shows the success toast; clicking Reject opens the dialog and only after a valid reason calls `runOrderAction(id, "reject", "closed early")`; a rejected promise with `new ApiError({ status: 409, detail: "..." })` shows "This order was just changed, refreshed." and does not throw; another `ApiError` shows its message.
- `order-detail-sheet.test.tsx`: given `fetchOrder` returning an order, shows the reference, each item with options and quantity, the subtotal, the reason for a rejected order, and never renders any customer or delivery field (assert the text content contains no `customerId`, and no phone or address labels); shows a loading skeleton first and an error state when the fetch rejects; renders nothing when `orderId` is null.

- [ ] **Step 2: Run to verify failure** — `pnpm test` — Expected: FAIL.

- [ ] **Step 3: Implement** the three components and the wiring per the behavior above, following `components/menu/product-form-sheet.tsx` for the sheet layout and `components/menu/products-page.tsx` for the mutation, toast and invalidation style. Reasons are validated in the dialog exactly as the backend does (1 to 200 characters after trimming). No comments.

- [ ] **Step 4: Run to verify** — `pnpm test`, `pnpm typecheck`, `pnpm lint`, then `pnpm build` — Expected: PASS. If `pnpm build` needs environment variables that are not available, report exactly which and run it with placeholders that do not touch any real service.

- [ ] **Step 5: Commit**
```bash
git add web/vendor
git commit -m "feat: vendor panel order detail with accept, reject, prepare, ready and cancel actions"
```

---

### Task 11: Documentation and full verification

**Files:**
- Modify: `docs/DOMAIN_MODEL.md` (§9), `docs/MULTI_TENANCY.md` (§7), `docs/PRODUCT_REQUIREMENTS.md` (§7 and §8), `docs/VendorDashboard.md` (Orders section)

- [ ] **Step 1: `DOMAIN_MODEL.md` §9.** Update the order state machine block to the diagram in the spec (`PENDING_PAYMENT`, `PLACED`, `ACCEPTED`, `REJECTED`, `PREPARING`, `READY_FOR_PICKUP`, `CANCELLED` with who performs each move, including `VENDOR_NO_RESPONSE` 15 minutes after payment) and add: "The vendor performs accept, reject (reason required), prepare, ready and, before preparation starts, cancel (reason required). A paid order the vendor has not answered within 15 minutes of payment (configurable) is cancelled by the system with the reason `VENDOR_NO_RESPONSE` and refunded in full. A rejected or cancelled paid order is refunded in full by the payment reconciler. The vendor sees no personal customer data: only the order reference, the items with options and quantities, the subtotal, statuses, reasons and timestamps. Vendor reads and changes cover paid statuses only; `PENDING_PAYMENT` orders are excluded in the queries because row-level security alone does not hide them. `READY_FOR_PICKUP` is the hand-off to Delivery & Dispatch." Keep the existing wording about the customer cancelling only before acceptance, and open each doc first to place the text next to the current paragraphs (the payments slice already edited this area).
- [ ] **Step 2: `MULTI_TENANCY.md` §7.** Extend the Order row: vendor tenants read and change their own business's orders through `@TenantScoped` and the tenant policy; visible rows are limited to paid statuses in the vendor queries and the vendor response type omits customer, delivery, fee, commission and total data; status changes are compare-and-set.
- [ ] **Step 3: `PRODUCT_REQUIREMENTS.md`.** After the Payments row in §7 add a row "Vendor order handling (confirmed 2026-09-26)" stating the flow, the reasons, the 15-minute response timeout and refund, the unpaid-order window, that the vendor sees nothing personal, business-level access, polling instead of notifications, and the implemented routes (`/api/v1/vendor/orders...`, panel pages `/orders/active`, `/orders/all`, `/orders/history`). In §8 add the open question: an accepted order that is never prepared or marked ready has no timer yet (needs dispatch), and staff scoped to specific Locations are not modelled for orders.
- [ ] **Step 4: `VendorDashboard.md`.** In the Orders section add a pointer: "Implemented as described in `docs/superpowers/specs/2026-09-26-vendor-order-handling-design.md`" without rewriting the section.
- [ ] **Step 5: Full verification.** From `backend/`: `./mvnw -o verify` (a few minutes with the shared containers); total the surefire reports:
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
From `web/vendor/`: `pnpm lint`, `pnpm typecheck`, `pnpm test`, `pnpm build`. Expected: everything green; report the totals of both.
- [ ] **Step 6: Commit**
```bash
git add docs
git commit -m "docs: record vendor order handling, the response timeout and the vendor privacy rule"
```

---

## Self-Review

**Spec coverage**

| Spec requirement | Task |
|---|---|
| State machine, reasons, timestamps, `VENDOR_NO_RESPONSE`, `VENDOR_CANCELLED` | 1 |
| Migration V42, indexes, persistence of new fields | 2 |
| Vendor repository: tenant path, paid-only, CAS | 2 |
| 15-minute response timeout job, config validation, strict cutoff | 3 |
| Refund of rejected and timed-out orders (widened query, rename) | 3, 7 |
| `VendorOrderService`: permissions, tenant scope, 404 for foreign/unpaid, 409 races, `respondBy` | 4 |
| Vendor endpoints, exact response fields (no personal data), filters, sort, paging, counts | 5 |
| Customer sees new status and reason; cannot cancel after acceptance | 6 |
| Panel BFF route, types, queries, helpers | 8 |
| Panel lists: tabs, counts, polling, countdown, empty/error states | 9 |
| Panel detail, actions, reason dialog, permission gating, 409 handling | 10 |
| Docs | 11 |

**Deviations from the spec** are listed at the top (permission tests by annotation coverage, single service class, `VendorResponseWindow`, `OrderRows` extraction, renamed query, button-based tabs, jsdom setup).

**Placeholder scan:** none. Task 5 says "each written in full in the same style" for the remaining controller tests, each with its exact assertions listed in the bullet; Task 8 and Task 9 describe the route test cases and component test cases with exact expectations; the implementer writes them following the shown examples. Where the App Router or Vitest version may differ, the plan states the fallback explicitly.

**Type consistency:** `VendorOrderRepository`, `VendorOrderSort`, `VendorOrderDetail`, `VendorOrderService` (method names `list`, `counts`, `get`, `accept`, `reject`, `startPreparing`, `markReady`, `cancel`), `VendorResponseWindow`, `VendorResponseTimeoutService.cancelUnanswered`, `closedWithoutFulfilmentAmong`, `expireUnansweredPaid`, and the TypeScript names (`OrderStatus`, `VendorOrder`, `OrderAction`, `availableActions`, `runOrderAction`, `fetchOrders`, `buildOrdersPath`) are used identically across tasks. The controller action paths (`accept`, `reject`, `prepare`, `ready`, `cancel`) match the BFF whitelist and `OrderAction`.

**Review Focus coverage:** 1 (Tasks 2, 4, 5), 2 (Tasks 2, 4, 5), 3 (Tasks 3, 4), 4 (Tasks 3, 7), 5 (Task 3), 6 (Task 6), 7 (Tasks 9, 10), 8 (Task 8).
