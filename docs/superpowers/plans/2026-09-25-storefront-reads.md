# Storefront Reads Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A signed-in customer can list restaurants near them and read a restaurant's menu, with the backend deciding, in one place, whether each location can currently take an order.

**Architecture:** A new read-only `storefront` module composes two published query services, one in `vendormanagement` (locations) and one in `catalog` (menus). Cross-vendor public reads are enforced in the database with additive read-only row-level-security policies keyed on a transaction-local `app.storefront` setting, applied by a new `@StorefrontRead` aspect. Opening hours and ordering eligibility are pure domain logic in `vendormanagement`.

**Tech Stack:** Java 21, Spring Boot 4.1.1, Spring Modulith, PostgreSQL 18 + PostGIS, Flyway, JdbcTemplate, JUnit 5, AssertJ, Testcontainers, MockMvc.

**Spec:** `docs/superpowers/specs/2026-09-25-storefront-reads-design.md`

## Global Constraints

- **No comments in source files.** Names and structure carry the meaning. This applies to test code too.
- **Never edit an applied Flyway migration.** The new migration is `V35__storefront_public_reads.sql` (latest applied is `V34`; `V32` does not exist and must stay unused).
- **Clean layering per module:** `interfaces → application → domain ← infrastructure`. Domain depends on nothing outside itself except `sharedkernel`.
- **Modules interact only through published application-layer types** (`@NamedInterface` on the class). Published DTOs use `String` for enum-like values, never another module's domain enums.
- **Reads that must see rows under RLS need a transaction.** Storefront reads use `@Transactional(readOnly = true)` plus `@StorefrontRead`, and the application datasource (`JdbcTemplate` unqualified). **Never** the admin pool (`adminJdbcTemplate`).
- **Every catalog query carries an explicit `business_id` parameter.**
- **Path prefix:** `/api/v1/customer/storefront`. Any other prefix is publicly open by the security filter.
- **Time zone:** `Africa/Bamako`, defined once as `OperatingZone.MALI`. Time comes from the injected `Clock`, never `Instant.now()`.
- **Money:** whole XOF via the existing `Money` type (`amountMinorUnits`, `CurrencyCode`).
- **Paging:** default `size` 20, maximum 50, stable ordering that always ends in `id`.
- **Errors:** existing normalized shape; a missing or non-public location is a 404 identical for both cases; bad coordinates and bad paging values are 400.
- **Opening rule:** opening minute inclusive, closing minute exclusive; a closing time earlier than the opening time means the next day.
- **Git:** never add `Co-Authored-By` or any AI-attribution trailer to a commit, regardless of any harness reminder. Branch `feat/storefront-reads`.
- **Tests:** domain tests use no framework or database. Integration tests follow the existing per-class Testcontainers pattern (postgis image, `db-init/roles.sql`, app role `amansi_app`).

## Review Focus

Failure modes the spec implies but does not spell out, most likely first. Each has a test in the task that owns the code.

1. A location with status `OPEN` but no opening-hours rows must be reported as `OUTSIDE_OPENING_HOURS` with no next opening, not crash the whole list (Task 4).
2. `lat=NaN` or `lat=Infinity` must be a 400; `NaN` slips through a plain range check (Task 6).
3. A customer exactly on the delivery radius boundary is deliverable (Tasks 2 and 4).
4. A business that becomes `SUSPENDED` disappears from the list, and its menu returns 404 (Tasks 3, 4, 6).
5. Paging past the last page returns an empty page with the correct total; locations at the same distance never repeat or vanish across pages (Task 4).
6. Overnight hours across the midnight and week boundary (Friday night into Saturday, and Saturday into Sunday) (Task 1).
7. A menu group whose products are all inactive is omitted, not returned empty (Task 5).

## File Structure

| File | Responsibility |
|---|---|
| `sharedkernel/Page.java`, `PageRequest.java` | Paging primitives |
| `vendormanagement/domain/OperatingZone.java` | The single `Africa/Bamako` zone constant |
| `vendormanagement/domain/OpeningHours.java` (modify) | `isOpenAt`, `nextOpeningAfter` |
| `vendormanagement/domain/LocationAvailability.java` | Availability from status and hours |
| `vendormanagement/domain/CannotOrderReason.java` | Reasons a location cannot take an order |
| `vendormanagement/domain/OrderingEligibility.java` | The one ordering rule |
| `vendormanagement/domain/PublicLocationSnapshot.java`, `PublicLocationReader.java` | Read model and its port |
| `vendormanagement/infrastructure/PublicLocationReaderImpl.java` | SQL under RLS, PostGIS distance |
| `vendormanagement/application/StorefrontLocationQueryService.java` | Published location query + DTO |
| `catalog/domain/PublicMenuSnapshot.java`, `PublicMenuReader.java` | Menu read model and port |
| `catalog/infrastructure/PublicMenuReaderImpl.java` | Menu SQL under RLS |
| `catalog/application/StorefrontMenuQueryService.java` | Published menu query + DTO |
| `platformadmin/application/CategoryService.java` (modify) | `refsOf(ids)` |
| `platform/tenancy/StorefrontRead.java`, `StorefrontReadTransactionAspect.java` | Sets `app.storefront` for a transaction |
| `db/migration/V35__storefront_public_reads.sql` | Geo column, index, additive policies |
| `storefront/application/StorefrontService.java` | Composition |
| `storefront/interfaces/StorefrontController.java` + response records | HTTP API |
| `test/.../testsupport/StorefrontSeed.java` | Superuser SQL seeding for tests |

Working directory for every command: `backend/` unless stated. Tests run with `./mvnw -o test -Dtest=<Class>`.

---

### Task 0: Branch

- [ ] **Step 1: Create the branch from the current HEAD**

```bash
git checkout -b feat/storefront-reads
git branch --show-current
```
Expected: `feat/storefront-reads`.

---

### Task 1: Opening hours evaluation

**Files:**
- Create: `backend/src/main/java/com/amansi/vendormanagement/domain/OperatingZone.java`
- Modify: `backend/src/main/java/com/amansi/vendormanagement/domain/OpeningHours.java`
- Test: `backend/src/test/java/com/amansi/vendormanagement/domain/OpeningHoursEvaluationTests.java`

**Interfaces:**
- Produces: `OperatingZone.MALI` (`ZoneId`); `OpeningHours.isOpenAt(Instant, ZoneId): boolean`; `OpeningHours.nextOpeningAfter(Instant, ZoneId): Instant` (strictly after the given instant).

- [ ] **Step 1: Write the failing test**

```java
package com.amansi.vendormanagement.domain;

import org.junit.jupiter.api.Test;

import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

class OpeningHoursEvaluationTests {

    private static final ZoneId MALI = OperatingZone.MALI;

    private static Instant at(String isoUtc) {
        return Instant.parse(isoUtc);
    }

    private static OpeningHours fridayOnly(String opens, String closes) {
        return new OpeningHours(List.of(new DaySchedule(DayOfWeek.FRIDAY, LocalTime.parse(opens), LocalTime.parse(closes))));
    }

    @Test
    void operatingZoneIsUtcAllYear() {
        assertThat(OperatingZone.MALI.getRules().getOffset(at("2026-09-25T12:00:00Z"))).isEqualTo(ZoneOffset.UTC);
        assertThat(OperatingZone.MALI.getRules().getOffset(at("2026-01-15T12:00:00Z"))).isEqualTo(ZoneOffset.UTC);
    }

    @Test
    void openingMinuteIsInclusiveAndClosingMinuteIsExclusive() {
        var hours = OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0));

        assertThat(hours.isOpenAt(at("2026-09-25T07:59:00Z"), MALI)).isFalse();
        assertThat(hours.isOpenAt(at("2026-09-25T08:00:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-25T21:59:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-25T22:00:00Z"), MALI)).isFalse();
    }

    @Test
    void overnightScheduleIsOpenAfterOpeningAndAfterMidnightUntilClosing() {
        var hours = OpeningHours.everyDay(LocalTime.of(18, 0), LocalTime.of(2, 0));

        assertThat(hours.isOpenAt(at("2026-09-25T17:59:00Z"), MALI)).isFalse();
        assertThat(hours.isOpenAt(at("2026-09-25T18:00:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-25T23:59:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-26T00:00:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-26T01:59:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-26T02:00:00Z"), MALI)).isFalse();
    }

    @Test
    void overnightScheduleOnASingleDayCarriesIntoTheNextDayOnly() {
        var hours = fridayOnly("22:00", "03:00");

        assertThat(hours.isOpenAt(at("2026-09-25T22:30:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-26T01:00:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-26T22:30:00Z"), MALI)).isFalse();
        assertThat(hours.isOpenAt(at("2026-09-27T01:00:00Z"), MALI)).isFalse();
    }

    @Test
    void daysWithoutAScheduleAreClosed() {
        var hours = fridayOnly("09:00", "17:00");

        assertThat(hours.isOpenAt(at("2026-09-25T10:00:00Z"), MALI)).isTrue();
        assertThat(hours.isOpenAt(at("2026-09-26T10:00:00Z"), MALI)).isFalse();
    }

    @Test
    void evaluationUsesTheGivenZoneNotUtc() {
        var hours = OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0));
        var instant = at("2026-09-25T23:30:00Z");

        assertThat(hours.isOpenAt(instant, MALI)).isFalse();
        assertThat(hours.isOpenAt(instant, ZoneId.of("Asia/Tokyo"))).isTrue();
    }

    @Test
    void nextOpeningIsLaterTodayWhenNotYetOpen() {
        var hours = OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0));

        assertThat(hours.nextOpeningAfter(at("2026-09-25T07:00:00Z"), MALI)).isEqualTo(at("2026-09-25T08:00:00Z"));
    }

    @Test
    void nextOpeningIsStrictlyAfterTheGivenInstant() {
        var hours = OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0));

        assertThat(hours.nextOpeningAfter(at("2026-09-25T08:00:00Z"), MALI)).isEqualTo(at("2026-09-26T08:00:00Z"));
    }

    @Test
    void nextOpeningIsTomorrowAfterClosing() {
        var hours = OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0));

        assertThat(hours.nextOpeningAfter(at("2026-09-25T23:00:00Z"), MALI)).isEqualTo(at("2026-09-26T08:00:00Z"));
    }

    @Test
    void nextOpeningWrapsAroundTheWeek() {
        var hours = fridayOnly("09:00", "17:00");

        assertThat(hours.nextOpeningAfter(at("2026-09-25T18:00:00Z"), MALI)).isEqualTo(at("2026-10-02T09:00:00Z"));
        assertThat(hours.nextOpeningAfter(at("2026-09-25T08:00:00Z"), MALI)).isEqualTo(at("2026-09-25T09:00:00Z"));
    }
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `./mvnw -o test -Dtest=OpeningHoursEvaluationTests`
Expected: compilation FAIL, `OperatingZone` and `isOpenAt` do not exist.

- [ ] **Step 3: Write the minimal implementation**

`OperatingZone.java`:
```java
package com.amansi.vendormanagement.domain;

import java.time.ZoneId;

public final class OperatingZone {

    public static final ZoneId MALI = ZoneId.of("Africa/Bamako");

    private OperatingZone() {
    }
}
```

Replace the whole of `OpeningHours.java` with:
```java
package com.amansi.vendormanagement.domain;

import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.stream.IntStream;

public record OpeningHours(List<DaySchedule> days) {

    public OpeningHours {
        if (days.isEmpty()) {
            throw new IllegalArgumentException("a location must be open at least one day a week");
        }
        var seen = new HashSet<DayOfWeek>();
        for (DaySchedule schedule : days) {
            if (!seen.add(schedule.day())) {
                throw new IllegalArgumentException("duplicate opening hours for " + schedule.day());
            }
        }
        days = List.copyOf(days);
    }

    public static OpeningHours everyDay(LocalTime opensAt, LocalTime closesAt) {
        return new OpeningHours(Arrays.stream(DayOfWeek.values())
            .map(day -> new DaySchedule(day, opensAt, closesAt))
            .toList());
    }

    public boolean isOpenAt(Instant instant, ZoneId zone) {
        var now = instant.atZone(zone);
        var time = now.toLocalTime();
        var today = scheduleFor(now.getDayOfWeek());
        if (today.isPresent() && isWithinToday(today.get(), time)) {
            return true;
        }
        var yesterday = scheduleFor(now.getDayOfWeek().minus(1));
        return yesterday.isPresent() && yesterday.get().closesNextDay() && time.isBefore(yesterday.get().closesAt());
    }

    public Instant nextOpeningAfter(Instant instant, ZoneId zone) {
        var today = instant.atZone(zone).toLocalDate();
        return IntStream.rangeClosed(0, 7)
            .mapToObj(today::plusDays)
            .flatMap(date -> scheduleFor(date.getDayOfWeek()).stream()
                .map(schedule -> date.atTime(schedule.opensAt()).atZone(zone).toInstant()))
            .filter(opening -> opening.isAfter(instant))
            .findFirst()
            .orElseThrow();
    }

    private Optional<DaySchedule> scheduleFor(DayOfWeek day) {
        return days.stream().filter(schedule -> schedule.day() == day).findFirst();
    }

    private static boolean isWithinToday(DaySchedule schedule, LocalTime time) {
        if (time.isBefore(schedule.opensAt())) {
            return false;
        }
        return schedule.closesNextDay() || time.isBefore(schedule.closesAt());
    }
}
```

- [ ] **Step 4: Run the tests to verify they pass, including the existing hours tests**

Run: `./mvnw -o test -Dtest='OpeningHoursEvaluationTests,OpeningHoursTests'`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add src/main/java/com/amansi/vendormanagement/domain src/test/java/com/amansi/vendormanagement/domain
git commit -m "feat: evaluate opening hours at an instant in Mali time"
```

---

### Task 2: Availability and ordering eligibility

**Files:**
- Create: `backend/src/main/java/com/amansi/vendormanagement/domain/LocationAvailability.java`
- Create: `backend/src/main/java/com/amansi/vendormanagement/domain/CannotOrderReason.java`
- Create: `backend/src/main/java/com/amansi/vendormanagement/domain/OrderingEligibility.java`
- Test: `backend/src/test/java/com/amansi/vendormanagement/domain/OrderingEligibilityTests.java`

**Interfaces:**
- Consumes: `OpeningHours.isOpenAt`, `LocationStatus`, `BusinessStatus`.
- Produces:
  - `LocationAvailability.of(LocationStatus, @Nullable OpeningHours, Instant, ZoneId): LocationAvailability` with values `OPEN`, `CLOSED`, `TEMPORARILY_UNAVAILABLE`, `OUTSIDE_OPENING_HOURS`.
  - `CannotOrderReason` values `BUSINESS_NOT_ACTIVE`, `LOCATION_CLOSED`, `LOCATION_TEMPORARILY_UNAVAILABLE`, `OUTSIDE_OPENING_HOURS`, `OUTSIDE_DELIVERY_AREA`.
  - `OrderingEligibility.blockedBy(BusinessStatus, LocationAvailability, int deliveryRadiusMeters, @Nullable Double distanceMeters): @Nullable CannotOrderReason` (null means the location can take the order).

- [ ] **Step 1: Write the failing test**

```java
package com.amansi.vendormanagement.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.time.LocalTime;

import static org.assertj.core.api.Assertions.assertThat;

class OrderingEligibilityTests {

    private static final Instant NOON = Instant.parse("2026-09-25T12:00:00Z");
    private static final OpeningHours EIGHT_TO_TEN = OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0));

    private static LocationAvailability availability(LocationStatus status, OpeningHours hours) {
        return LocationAvailability.of(status, hours, NOON, OperatingZone.MALI);
    }

    @Test
    void openStatusInsideHoursIsOpen() {
        assertThat(availability(LocationStatus.OPEN, EIGHT_TO_TEN)).isEqualTo(LocationAvailability.OPEN);
    }

    @Test
    void openStatusOutsideHoursIsOutsideOpeningHours() {
        var lateShift = OpeningHours.everyDay(LocalTime.of(13, 0), LocalTime.of(22, 0));

        assertThat(availability(LocationStatus.OPEN, lateShift)).isEqualTo(LocationAvailability.OUTSIDE_OPENING_HOURS);
    }

    @Test
    void openStatusWithNoHoursOnRecordIsOutsideOpeningHours() {
        assertThat(availability(LocationStatus.OPEN, null)).isEqualTo(LocationAvailability.OUTSIDE_OPENING_HOURS);
    }

    @Test
    void closedStatusWinsEvenInsideHours() {
        assertThat(availability(LocationStatus.CLOSED, EIGHT_TO_TEN)).isEqualTo(LocationAvailability.CLOSED);
    }

    @Test
    void temporarilyUnavailableStatusWinsEvenInsideHours() {
        assertThat(availability(LocationStatus.TEMPORARILY_UNAVAILABLE, EIGHT_TO_TEN))
            .isEqualTo(LocationAvailability.TEMPORARILY_UNAVAILABLE);
    }

    @Test
    void openAndDeliverableCanOrder() {
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.ACTIVE, LocationAvailability.OPEN, 5000, 1200.0)).isNull();
    }

    @Test
    void openWithoutAPinCanOrder() {
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.ACTIVE, LocationAvailability.OPEN, 5000, null)).isNull();
    }

    @Test
    void customerExactlyOnTheRadiusCanOrder() {
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.ACTIVE, LocationAvailability.OPEN, 5000, 5000.0)).isNull();
    }

    @Test
    void customerBeyondTheRadiusCannotOrder() {
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.ACTIVE, LocationAvailability.OPEN, 5000, 5000.1))
            .isEqualTo(CannotOrderReason.OUTSIDE_DELIVERY_AREA);
    }

    @Test
    void inactiveBusinessBlocksBeforeAnythingElse() {
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.SUSPENDED, LocationAvailability.CLOSED, 5000, 9999.0))
            .isEqualTo(CannotOrderReason.BUSINESS_NOT_ACTIVE);
    }

    @Test
    void availabilityBlocksBeforeDeliveryArea() {
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.ACTIVE, LocationAvailability.CLOSED, 5000, 9999.0))
            .isEqualTo(CannotOrderReason.LOCATION_CLOSED);
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.ACTIVE, LocationAvailability.TEMPORARILY_UNAVAILABLE, 5000, 9999.0))
            .isEqualTo(CannotOrderReason.LOCATION_TEMPORARILY_UNAVAILABLE);
        assertThat(OrderingEligibility.blockedBy(BusinessStatus.ACTIVE, LocationAvailability.OUTSIDE_OPENING_HOURS, 5000, 9999.0))
            .isEqualTo(CannotOrderReason.OUTSIDE_OPENING_HOURS);
    }
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `./mvnw -o test -Dtest=OrderingEligibilityTests`
Expected: compilation FAIL, the three types do not exist.

- [ ] **Step 3: Write the minimal implementation**

`LocationAvailability.java`:
```java
package com.amansi.vendormanagement.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.time.ZoneId;

public enum LocationAvailability {
    OPEN,
    CLOSED,
    TEMPORARILY_UNAVAILABLE,
    OUTSIDE_OPENING_HOURS;

    public static LocationAvailability of(LocationStatus status, @Nullable OpeningHours hours, Instant now, ZoneId zone) {
        return switch (status) {
            case CLOSED -> CLOSED;
            case TEMPORARILY_UNAVAILABLE -> TEMPORARILY_UNAVAILABLE;
            case OPEN -> hours != null && hours.isOpenAt(now, zone) ? OPEN : OUTSIDE_OPENING_HOURS;
        };
    }
}
```

`CannotOrderReason.java`:
```java
package com.amansi.vendormanagement.domain;

public enum CannotOrderReason {
    BUSINESS_NOT_ACTIVE,
    LOCATION_CLOSED,
    LOCATION_TEMPORARILY_UNAVAILABLE,
    OUTSIDE_OPENING_HOURS,
    OUTSIDE_DELIVERY_AREA
}
```

`OrderingEligibility.java`:
```java
package com.amansi.vendormanagement.domain;

import org.jspecify.annotations.Nullable;

public final class OrderingEligibility {

    private OrderingEligibility() {
    }

    public static @Nullable CannotOrderReason blockedBy(
            BusinessStatus businessStatus, LocationAvailability availability, int deliveryRadiusMeters,
            @Nullable Double distanceMeters) {
        if (businessStatus != BusinessStatus.ACTIVE) {
            return CannotOrderReason.BUSINESS_NOT_ACTIVE;
        }
        return switch (availability) {
            case CLOSED -> CannotOrderReason.LOCATION_CLOSED;
            case TEMPORARILY_UNAVAILABLE -> CannotOrderReason.LOCATION_TEMPORARILY_UNAVAILABLE;
            case OUTSIDE_OPENING_HOURS -> CannotOrderReason.OUTSIDE_OPENING_HOURS;
            case OPEN -> distanceMeters != null && distanceMeters > deliveryRadiusMeters
                ? CannotOrderReason.OUTSIDE_DELIVERY_AREA
                : null;
        };
    }
}
```

- [ ] **Step 4: Run the test to verify it passes**

Run: `./mvnw -o test -Dtest=OrderingEligibilityTests`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add src/main/java/com/amansi/vendormanagement/domain src/test/java/com/amansi/vendormanagement/domain
git commit -m "feat: compute location availability and the single ordering eligibility rule"
```

---

### Task 3: Storefront row-level security, the aspect, and isolation tests

This is the highest-rigor task: tenant isolation. The isolation tests are written first.

**Files:**
- Create: `backend/src/main/resources/db/migration/V35__storefront_public_reads.sql`
- Create: `backend/src/main/java/com/amansi/platform/tenancy/StorefrontRead.java`
- Create: `backend/src/main/java/com/amansi/platform/tenancy/StorefrontReadTransactionAspect.java`
- Create: `backend/src/test/java/com/amansi/testsupport/StorefrontSeed.java`
- Test: `backend/src/test/java/com/amansi/platform/tenancy/StorefrontVisibilityIntegrationTests.java`

**Interfaces:**
- Produces: `@StorefrontRead` (method annotation); `StorefrontReadTransactionAspect.applyStorefrontVisibility()`; the database setting `app.storefront = 'on'`; `vendormanagement.location.geo_point geography(Point, 4326)`; `StorefrontSeed` (test support, see below).

- [ ] **Step 1: Write the seeding helper**

`StorefrontSeed.java`:
```java
package com.amansi.testsupport;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;

import java.time.DayOfWeek;
import java.time.LocalTime;
import java.util.UUID;

public class StorefrontSeed {

    private final JdbcTemplate jdbc;

    public StorefrontSeed(String jdbcUrl) {
        this.jdbc = new JdbcTemplate(new DriverManagerDataSource(jdbcUrl, "postgres", "postgres"));
    }

    public void reset() {
        jdbc.execute("""
            truncate vendormanagement.location_opening_hours, vendormanagement.location,
                vendormanagement.vendor_staff_account, vendormanagement.business,
                catalog.option, catalog.option_group, catalog.product_image,
                catalog.menu_group_product, catalog.menu_group, catalog.product
            """);
    }

    public UUID business(String displayName, String status) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into vendormanagement.business
                (id, legal_name, display_name, status, business_type, created_at, updated_at,
                 business_phone_number, business_email, logo_url)
            values (?, ?, ?, ?, 'RESTAURANT', now(), now(), '+22370000000', 'seed@amansi.test',
                    'https://img.test/logo.png')
            """, id, displayName + " Ltd", displayName, status);
        return id;
    }

    public UUID location(UUID businessId, String name, double latitude, double longitude, String status, int radiusMeters) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into vendormanagement.location
                (id, business_id, name, latitude, longitude, status, delivery_radius_meters, created_at,
                 city, province, address)
            values (?, ?, ?, ?, ?, ?, ?, now(), 'Bamako', 'Bamako', 'Rue 1')
            """, id, businessId, name, latitude, longitude, status, radiusMeters);
        return id;
    }

    public void hours(UUID locationId, UUID businessId, DayOfWeek day, String opens, String closes) {
        jdbc.update("""
            insert into vendormanagement.location_opening_hours
                (location_id, business_id, day_of_week, opens_at, closes_at)
            values (?, ?, ?, ?, ?)
            """, locationId, businessId, day.name(), LocalTime.parse(opens), LocalTime.parse(closes));
    }

    public void hoursEveryDay(UUID locationId, UUID businessId, String opens, String closes) {
        for (DayOfWeek day : DayOfWeek.values()) {
            hours(locationId, businessId, day, opens, closes);
        }
    }

    public UUID staffAccount(UUID businessId) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into vendormanagement.vendor_staff_account
                (id, business_id, phone_number, role, location_scope_type, created_at, active,
                 must_change_password, removed)
            values (?, ?, ?, 'OWNER', 'ALL', now(), true, false, false)
            """, id, businessId, "+2237" + Math.abs(id.getMostSignificantBits() % 10_000_000));
        return id;
    }

    public UUID category(String name, String status) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into platformadmin.category (id, kind, name, display_order, status, created_at)
            values (?, 'MENU', ?, 1, ?, now())
            """, id, name + "-" + id, status);
        return id;
    }

    public UUID product(UUID businessId, UUID categoryId, String name, long priceXof, String status) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into catalog.product
                (id, business_id, category_id, name, description, base_price_minor_units,
                 base_price_currency, status, created_at)
            values (?, ?, ?, ?, ?, ?, 'XOF', ?, now())
            """, id, businessId, categoryId, name, name + " description", priceXof, status);
        return id;
    }

    public UUID optionGroup(UUID businessId, UUID productId, String name, boolean required, int min, int max, int order) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into catalog.option_group
                (id, business_id, product_id, name, required, min_selections, max_selections, display_order)
            values (?, ?, ?, ?, ?, ?, ?, ?)
            """, id, businessId, productId, name, required, min, max, order);
        return id;
    }

    public UUID option(UUID businessId, UUID optionGroupId, String name, long deltaXof, int order) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into catalog.option
                (id, business_id, option_group_id, name, price_delta_minor_units, price_delta_currency, display_order)
            values (?, ?, ?, ?, ?, 'XOF', ?)
            """, id, businessId, optionGroupId, name, deltaXof, order);
        return id;
    }

    public void image(UUID businessId, UUID productId, String url, int position) {
        jdbc.update("""
            insert into catalog.product_image (id, business_id, product_id, url, position)
            values (?, ?, ?, ?, ?)
            """, UUID.randomUUID(), businessId, productId, url, position);
    }

    public UUID menuGroup(UUID businessId, String name, int order) {
        var id = UUID.randomUUID();
        jdbc.update("""
            insert into catalog.menu_group (id, business_id, name, display_order, created_at)
            values (?, ?, ?, ?, now())
            """, id, businessId, name, order);
        return id;
    }

    public void menuGroupProduct(UUID businessId, UUID menuGroupId, UUID productId) {
        jdbc.update("""
            insert into catalog.menu_group_product (id, business_id, menu_group_id, product_id)
            values (?, ?, ?, ?)
            """, UUID.randomUUID(), businessId, menuGroupId, productId);
    }
}
```

- [ ] **Step 2: Write the failing isolation tests**

`StorefrontVisibilityIntegrationTests.java`:
```java
package com.amansi.platform.tenancy;

import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.util.List;
import java.util.UUID;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class StorefrontVisibilityIntegrationTests {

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

    @Autowired
    JdbcTemplate jdbcTemplate;

    @Autowired
    PlatformTransactionManager transactionManager;

    @Autowired
    StorefrontReadTransactionAspect storefrontAspect;

    @Autowired
    TenantScopedTransactionAspect tenantAspect;

    StorefrontSeed seed;
    TransactionTemplate transaction;

    UUID active;
    UUID suspended;
    UUID pending;
    UUID rejected;
    UUID deactivated;
    UUID deleted;
    UUID activeLocation;
    UUID suspendedLocation;
    UUID activeProduct;
    UUID inactiveProduct;
    UUID suspendedProduct;
    UUID activeOptionGroup;
    UUID suspendedOptionGroup;
    UUID activeMenuGroup;
    UUID suspendedMenuGroup;

    @BeforeEach
    void seedData() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        transaction = new TransactionTemplate(transactionManager);

        active = seed.business("Active", "ACTIVE");
        suspended = seed.business("Suspended", "SUSPENDED");
        pending = seed.business("Pending", "PENDING_REVIEW");
        rejected = seed.business("Rejected", "REJECTED");
        deactivated = seed.business("Deactivated", "DEACTIVATED");
        deleted = seed.business("Deleted", "DELETED");

        activeLocation = seed.location(active, "Active loc", 12.64, -8.0, "OPEN", 5000);
        suspendedLocation = seed.location(suspended, "Suspended loc", 12.64, -8.0, "OPEN", 5000);
        seed.location(pending, "Pending loc", 12.64, -8.0, "OPEN", 5000);
        seed.location(rejected, "Rejected loc", 12.64, -8.0, "OPEN", 5000);
        seed.location(deactivated, "Deactivated loc", 12.64, -8.0, "OPEN", 5000);
        seed.location(deleted, "Deleted loc", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(activeLocation, active, "08:00", "22:00");
        seed.hoursEveryDay(suspendedLocation, suspended, "08:00", "22:00");

        var category = seed.category("Mains", "ACTIVE");
        activeProduct = seed.product(active, category, "Active product", 2500, "ACTIVE");
        inactiveProduct = seed.product(active, category, "Inactive product", 2500, "INACTIVE");
        suspendedProduct = seed.product(suspended, category, "Suspended product", 2500, "ACTIVE");
        activeOptionGroup = seed.optionGroup(active, activeProduct, "Size", true, 1, 1, 1);
        suspendedOptionGroup = seed.optionGroup(suspended, suspendedProduct, "Size", true, 1, 1, 1);
        seed.option(active, activeOptionGroup, "Large", 500, 1);
        seed.option(suspended, suspendedOptionGroup, "Large", 500, 1);
        seed.image(active, activeProduct, "https://img.test/a.png", 0);
        seed.image(suspended, suspendedProduct, "https://img.test/s.png", 0);
        activeMenuGroup = seed.menuGroup(active, "Mains", 1);
        suspendedMenuGroup = seed.menuGroup(suspended, "Mains", 1);
        seed.menuGroupProduct(active, activeMenuGroup, activeProduct);
        seed.menuGroupProduct(suspended, suspendedMenuGroup, suspendedProduct);
        seed.staffAccount(active);
        seed.staffAccount(suspended);
    }

    @AfterEach
    void clearTenant() {
        TenantContext.clear();
    }

    private <T> T inTransaction(boolean storefront, Supplier<T> query) {
        return transaction.execute(status -> {
            if (storefront) {
                storefrontAspect.applyStorefrontVisibility();
            }
            return query.get();
        });
    }

    private List<UUID> ids(String table) {
        return jdbcTemplate.queryForList("select id from " + table, UUID.class);
    }

    private long count(String table) {
        return jdbcTemplate.queryForObject("select count(*) from " + table, Long.class);
    }

    @Test
    void nothingIsVisibleWithoutAnyContext() {
        assertThat(inTransaction(false, () -> count("vendormanagement.business"))).isZero();
        assertThat(inTransaction(false, () -> count("vendormanagement.location"))).isZero();
        assertThat(inTransaction(false, () -> count("catalog.product"))).isZero();
        assertThat(inTransaction(false, () -> count("catalog.menu_group"))).isZero();
    }

    @Test
    void storefrontSeesOnlyActiveBusinesses() {
        var visible = inTransaction(true, () -> ids("vendormanagement.business"));

        assertThat(visible).containsExactly(active);
    }

    @Test
    void storefrontSeesLocationsAndHoursOfActiveBusinessesOnly() {
        var locations = inTransaction(true, () -> ids("vendormanagement.location"));
        var hoursRows = inTransaction(true, () -> count("vendormanagement.location_opening_hours"));

        assertThat(locations).containsExactly(activeLocation);
        assertThat(hoursRows).isEqualTo(7);
    }

    @Test
    void storefrontSeesOnlyActiveProductsOfActiveBusinesses() {
        var products = inTransaction(true, () -> ids("catalog.product"));

        assertThat(products).containsExactly(activeProduct);
        assertThat(products).doesNotContain(inactiveProduct, suspendedProduct);
    }

    @Test
    void optionGroupsOptionsAndImagesFollowProductVisibility() {
        assertThat(inTransaction(true, () -> ids("catalog.option_group"))).containsExactly(activeOptionGroup);
        assertThat(inTransaction(true, () -> count("catalog.option"))).isEqualTo(1);
        assertThat(inTransaction(true, () -> count("catalog.product_image"))).isEqualTo(1);
    }

    @Test
    void menuGroupsAndTheirProductLinksFollowBusinessVisibility() {
        assertThat(inTransaction(true, () -> ids("catalog.menu_group"))).containsExactly(activeMenuGroup);
        assertThat(inTransaction(true, () -> count("catalog.menu_group_product"))).isEqualTo(1);
    }

    @Test
    void storefrontNeverExposesStaffAccounts() {
        assertThat(inTransaction(true, () -> count("vendormanagement.vendor_staff_account"))).isZero();
    }

    @Test
    void storefrontSettingDoesNotLeakIntoTheNextTransaction() {
        assertThat(inTransaction(true, () -> count("vendormanagement.location"))).isEqualTo(1);

        assertThat(inTransaction(false, () -> count("vendormanagement.location"))).isZero();
    }

    @Test
    void storefrontAccessIsReadOnly() {
        var updated = inTransaction(true, () -> jdbcTemplate.update(
            "update vendormanagement.location set name = 'hijacked' where id = ?", activeLocation));
        var deletedRows = inTransaction(true, () -> jdbcTemplate.update(
            "delete from catalog.product where id = ?", activeProduct));

        assertThat(updated).isZero();
        assertThat(deletedRows).isZero();
    }

    @Test
    void vendorTenantScopeIsUnchangedAndSeesItsOwnNonPublicRows() {
        TenantContext.set(TenantId.of(suspended));

        var businesses = transaction.execute(status -> {
            tenantAspect.applyTenantContext();
            return ids("vendormanagement.business");
        });
        var products = transaction.execute(status -> {
            tenantAspect.applyTenantContext();
            return ids("catalog.product");
        });

        assertThat(businesses).containsExactly(suspended);
        assertThat(products).containsExactly(suspendedProduct);
    }

    @Test
    void locationsHaveAGeographyPointMatchingTheirCoordinates() {
        var distance = inTransaction(true, () -> jdbcTemplate.queryForObject(
            "select st_distance(geo_point, cast(st_setsrid(st_makepoint(-8.0, 12.64), 4326) as geography)) "
                + "from vendormanagement.location where id = ?", Double.class, activeLocation));

        assertThat(distance).isLessThan(1.0);
    }
}
```

- [ ] **Step 3: Run the test to verify it fails**

Run: `./mvnw -o test -Dtest=StorefrontVisibilityIntegrationTests`
Expected: compilation FAIL, `StorefrontReadTransactionAspect` does not exist.

- [ ] **Step 4: Write the migration**

`V35__storefront_public_reads.sql`:
```sql
alter table vendormanagement.location
    add column geo_point geography(Point, 4326)
    generated always as (st_setsrid(st_makepoint(longitude, latitude), 4326)::geography) stored;

create index location_geo_point_idx on vendormanagement.location using gist (geo_point);

create policy business_storefront_read on vendormanagement.business
    for select
    using (current_setting('app.storefront', true) = 'on' and status = 'ACTIVE');

create policy location_storefront_read on vendormanagement.location
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from vendormanagement.business b
            where b.id = location.business_id and b.status = 'ACTIVE')
    );

create policy location_opening_hours_storefront_read on vendormanagement.location_opening_hours
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from vendormanagement.business b
            where b.id = location_opening_hours.business_id and b.status = 'ACTIVE')
    );

create policy product_storefront_read on catalog.product
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and status = 'ACTIVE'
        and exists (
            select 1 from vendormanagement.business b
            where b.id = product.business_id and b.status = 'ACTIVE')
    );

create policy option_group_storefront_read on catalog.option_group
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (select 1 from catalog.product p where p.id = option_group.product_id)
    );

create policy option_storefront_read on catalog.option
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (select 1 from catalog.option_group g where g.id = option.option_group_id)
    );

create policy product_image_storefront_read on catalog.product_image
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (select 1 from catalog.product p where p.id = product_image.product_id)
    );

create policy menu_group_storefront_read on catalog.menu_group
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from vendormanagement.business b
            where b.id = menu_group.business_id and b.status = 'ACTIVE')
    );

create policy menu_group_product_storefront_read on catalog.menu_group_product
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (select 1 from catalog.menu_group m where m.id = menu_group_product.menu_group_id)
    );
```

- [ ] **Step 5: Write the annotation and the aspect**

`StorefrontRead.java`:
```java
package com.amansi.platform.tenancy;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.METHOD)
public @interface StorefrontRead {
}
```

`StorefrontReadTransactionAspect.java`:
```java
package com.amansi.platform.tenancy;

import jakarta.persistence.EntityManager;
import org.aspectj.lang.annotation.Aspect;
import org.aspectj.lang.annotation.Before;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

@Aspect
@Component
@Order(Ordered.HIGHEST_PRECEDENCE + 100)
public class StorefrontReadTransactionAspect {

    private final EntityManager entityManager;

    public StorefrontReadTransactionAspect(EntityManager entityManager) {
        this.entityManager = entityManager;
    }

    @Before("@annotation(com.amansi.platform.tenancy.StorefrontRead)")
    public void applyStorefrontVisibility() {
        entityManager
            .createNativeQuery("select set_config('app.storefront', 'on', true)")
            .getSingleResult();
    }
}
```

- [ ] **Step 6: Run the tests to verify they pass**

Run: `./mvnw -o test -Dtest='StorefrontVisibilityIntegrationTests,TenantIsolationIntegrationTests,VendorStaffAccountRowLevelSecurityIntegrationTests,ModuleSchemaMigrationTests,CatalogIntegrationTests,VendorManagementIntegrationTests'`
Expected: PASS. The last four prove existing vendor and catalog behavior is unchanged by the new policies.

- [ ] **Step 7: Commit**

```bash
git add src/main/resources/db/migration/V35__storefront_public_reads.sql src/main/java/com/amansi/platform/tenancy src/test/java/com/amansi/testsupport src/test/java/com/amansi/platform/tenancy
git commit -m "feat: additive read-only storefront row-level-security policies and geography index"
```

---

### Task 4: Storefront location query (published by vendormanagement)

**Files:**
- Create: `backend/src/main/java/com/amansi/sharedkernel/Page.java`
- Create: `backend/src/main/java/com/amansi/sharedkernel/PageRequest.java`
- Create: `backend/src/main/java/com/amansi/vendormanagement/domain/PublicLocationSnapshot.java`
- Create: `backend/src/main/java/com/amansi/vendormanagement/domain/PublicLocationReader.java`
- Create: `backend/src/main/java/com/amansi/vendormanagement/infrastructure/PublicLocationReaderImpl.java`
- Create: `backend/src/main/java/com/amansi/vendormanagement/application/StorefrontLocationQueryService.java`
- Test: `backend/src/test/java/com/amansi/sharedkernel/PageRequestTests.java`
- Test: `backend/src/test/java/com/amansi/vendormanagement/application/StorefrontLocationQueryIntegrationTests.java`

**Interfaces:**
- Consumes: `OpeningHours`, `LocationAvailability`, `OrderingEligibility`, `OperatingZone`, `@StorefrontRead`, `StorefrontSeed`.
- Produces:
  - `PageRequest(int page, int size)` with `of(int page, int size, int maxSize)` and `offset(): long`; `Page<T>(List<T> items, int page, int size, long totalItems)` with `map(Function)`.
  - `StorefrontLocationQueryService.list(@Nullable GeoPoint pin, PageRequest): Page<PublicLocation>` and `find(UUID locationId, @Nullable GeoPoint pin): Optional<PublicLocation>`.
  - `StorefrontLocationQueryService.PublicLocation(UUID id, UUID businessId, String name, String address, String city, String province, String businessDisplayName, @Nullable String businessLogoUrl, BusinessType businessType, String availability, @Nullable Instant nextOpensAt, @Nullable Double distanceMeters, @Nullable Boolean deliverable, boolean canOrder, @Nullable String cannotOrderReason)`.

- [ ] **Step 1: Write the failing paging tests**

`PageRequestTests.java`:
```java
package com.amansi.sharedkernel;

import org.junit.jupiter.api.Test;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PageRequestTests {

    @Test
    void sizeIsClampedToTheMaximum() {
        assertThat(PageRequest.of(0, 1000, 50).size()).isEqualTo(50);
    }

    @Test
    void offsetIsPageTimesSize() {
        assertThat(new PageRequest(3, 20).offset()).isEqualTo(60L);
    }

    @Test
    void negativePageIsRejected() {
        assertThatThrownBy(() -> PageRequest.of(-1, 20, 50)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void sizeBelowOneIsRejected() {
        assertThatThrownBy(() -> PageRequest.of(0, 0, 50)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void mapKeepsPagingMetadata() {
        var page = new Page<>(List.of(1, 2), 1, 2, 5).map(n -> "n" + n);

        assertThat(page.items()).containsExactly("n1", "n2");
        assertThat(page.page()).isEqualTo(1);
        assertThat(page.size()).isEqualTo(2);
        assertThat(page.totalItems()).isEqualTo(5);
    }
}
```

- [ ] **Step 2: Run to verify it fails, then implement paging**

Run: `./mvnw -o test -Dtest=PageRequestTests`
Expected: compilation FAIL.

`PageRequest.java`:
```java
package com.amansi.sharedkernel;

public record PageRequest(int page, int size) {

    public PageRequest {
        if (page < 0) {
            throw new IllegalArgumentException("page must not be negative");
        }
        if (size < 1) {
            throw new IllegalArgumentException("size must be at least 1");
        }
    }

    public static PageRequest of(int page, int size, int maxSize) {
        return new PageRequest(page, Math.min(size, maxSize));
    }

    public long offset() {
        return (long) page * size;
    }
}
```

`Page.java`:
```java
package com.amansi.sharedkernel;

import java.util.List;
import java.util.function.Function;

public record Page<T>(List<T> items, int page, int size, long totalItems) {

    public Page {
        items = List.copyOf(items);
    }

    public <R> Page<R> map(Function<T, R> mapper) {
        return new Page<>(items.stream().map(mapper).toList(), page, size, totalItems);
    }
}
```

Run: `./mvnw -o test -Dtest=PageRequestTests` → PASS.

- [ ] **Step 3: Write the failing integration test**

`StorefrontLocationQueryIntegrationTests.java`:
```java
package com.amansi.vendormanagement.application;

import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.testsupport.StorefrontSeed;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService.PublicLocation;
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
import java.util.HashSet;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.within;

@Testcontainers
@SpringBootTest
class StorefrontLocationQueryIntegrationTests {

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

    private static final GeoPoint PIN = GeoPoint.of(12.6392, -8.0029);
    private static final PageRequest FIRST_PAGE = PageRequest.of(0, 50, 50);

    @Autowired
    StorefrontLocationQueryService service;

    StorefrontSeed seed;

    @BeforeEach
    void reset() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
    }

    private UUID openLocation(UUID business, String name, double latitude, double longitude, int radius) {
        var location = seed.location(business, name, latitude, longitude, "OPEN", radius);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        return location;
    }

    private PublicLocation byName(List<PublicLocation> locations, String name) {
        return locations.stream().filter(location -> location.name().equals(name)).findFirst().orElseThrow();
    }

    @Test
    void listsEveryLocationOfActiveBusinessesAndNoOthers() {
        var active = seed.business("Chez Awa", "ACTIVE");
        var suspended = seed.business("Chez Bakary", "SUSPENDED");
        var pending = seed.business("Chez Coumba", "PENDING_REVIEW");
        openLocation(active, "Awa Hamdallaye", 12.64, -8.0, 5000);
        openLocation(suspended, "Bakary ACI", 12.64, -8.0, 5000);
        openLocation(pending, "Coumba Badalabougou", 12.64, -8.0, 5000);

        var page = service.list(null, FIRST_PAGE);

        assertThat(page.items()).extracting(PublicLocation::name).containsExactly("Awa Hamdallaye");
        assertThat(page.totalItems()).isEqualTo(1);
        assertThat(page.items().get(0).businessDisplayName()).isEqualTo("Chez Awa");
    }

    @Test
    void withoutAPinTheListIsAlphabeticalWithNoDistanceOrDeliverability() {
        var business = seed.business("Chez Awa", "ACTIVE");
        openLocation(business, "Zebra", 12.64, -8.0, 5000);
        openLocation(business, "Alpha", 12.64, -8.0, 5000);

        var items = service.list(null, FIRST_PAGE).items();

        assertThat(items).extracting(PublicLocation::name).containsExactly("Alpha", "Zebra");
        assertThat(items).allSatisfy(location -> {
            assertThat(location.distanceMeters()).isNull();
            assertThat(location.deliverable()).isNull();
        });
    }

    @Test
    void withAPinTheListIsNearestFirstWithDistances() {
        var business = seed.business("Chez Awa", "ACTIVE");
        openLocation(business, "Far", PIN.latitude() + 0.09, PIN.longitude(), 20000);
        openLocation(business, "Here", PIN.latitude(), PIN.longitude(), 5000);
        openLocation(business, "Near", PIN.latitude() + 0.009, PIN.longitude(), 5000);

        var items = service.list(PIN, FIRST_PAGE).items();

        assertThat(items).extracting(PublicLocation::name).containsExactly("Here", "Near", "Far");
        assertThat(items.get(0).distanceMeters()).isCloseTo(0.0, within(1.0));
        assertThat(items.get(1).distanceMeters()).isCloseTo(1000.0, within(15.0));
        assertThat(items.get(2).distanceMeters()).isCloseTo(10000.0, within(150.0));
    }

    @Test
    void locationsBeyondTheirDeliveryRadiusAreNotDeliverableAndCannotOrder() {
        var business = seed.business("Chez Awa", "ACTIVE");
        openLocation(business, "Reaches", PIN.latitude() + 0.009, PIN.longitude(), 5000);
        openLocation(business, "Too short", PIN.latitude() + 0.009, PIN.longitude(), 500);

        var items = service.list(PIN, FIRST_PAGE).items();

        var reaches = byName(items, "Reaches");
        assertThat(reaches.deliverable()).isTrue();
        assertThat(reaches.canOrder()).isTrue();
        assertThat(reaches.cannotOrderReason()).isNull();
        var tooShort = byName(items, "Too short");
        assertThat(tooShort.deliverable()).isFalse();
        assertThat(tooShort.canOrder()).isFalse();
        assertThat(tooShort.cannotOrderReason()).isEqualTo("OUTSIDE_DELIVERY_AREA");
    }

    @Test
    void reportsOutsideOpeningHoursWithTheNextOpening() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = seed.location(business, "Late shift", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "13:00", "22:00");

        var view = service.list(null, FIRST_PAGE).items().get(0);

        assertThat(view.availability()).isEqualTo("OUTSIDE_OPENING_HOURS");
        assertThat(view.nextOpensAt()).isEqualTo(Instant.parse("2026-09-25T13:00:00Z"));
        assertThat(view.canOrder()).isFalse();
        assertThat(view.cannotOrderReason()).isEqualTo("OUTSIDE_OPENING_HOURS");
    }

    @Test
    void manuallyClosedLocationCannotOrderEvenInsideItsHours() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = seed.location(business, "Closed", 12.64, -8.0, "CLOSED", 5000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");

        var view = service.list(null, FIRST_PAGE).items().get(0);

        assertThat(view.availability()).isEqualTo("CLOSED");
        assertThat(view.canOrder()).isFalse();
        assertThat(view.cannotOrderReason()).isEqualTo("LOCATION_CLOSED");
        assertThat(view.nextOpensAt()).isEqualTo(Instant.parse("2026-09-26T08:00:00Z"));
    }

    @Test
    void openLocationInsideItsHoursCanOrder() {
        var business = seed.business("Chez Awa", "ACTIVE");
        openLocation(business, "Open", 12.64, -8.0, 5000);

        var view = service.list(null, FIRST_PAGE).items().get(0);

        assertThat(view.availability()).isEqualTo("OPEN");
        assertThat(view.nextOpensAt()).isNull();
        assertThat(view.canOrder()).isTrue();
    }

    @Test
    void locationWithNoOpeningHoursOnRecordIsListedAsOutsideOpeningHours() {
        var business = seed.business("Chez Awa", "ACTIVE");
        seed.location(business, "No hours", 12.64, -8.0, "OPEN", 5000);

        var view = service.list(null, FIRST_PAGE).items().get(0);

        assertThat(view.availability()).isEqualTo("OUTSIDE_OPENING_HOURS");
        assertThat(view.nextOpensAt()).isNull();
        assertThat(view.canOrder()).isFalse();
    }

    @Test
    void pagingIsStableAcrossLocationsAtTheSameDistanceAndReportsTotals() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var expected = new HashSet<UUID>();
        for (int i = 0; i < 5; i++) {
            expected.add(openLocation(business, "Twin " + i, 12.64, -8.0, 5000));
        }

        var seen = new HashSet<UUID>();
        for (int page = 0; page < 3; page++) {
            var result = service.list(PIN, PageRequest.of(page, 2, 50));
            assertThat(result.totalItems()).isEqualTo(5);
            result.items().forEach(location -> assertThat(seen.add(location.id())).isTrue());
        }

        assertThat(seen).isEqualTo(expected);
    }

    @Test
    void aPagePastTheEndIsEmptyWithTheCorrectTotal() {
        var business = seed.business("Chez Awa", "ACTIVE");
        openLocation(business, "Only", 12.64, -8.0, 5000);

        var result = service.list(null, PageRequest.of(4, 20, 50));

        assertThat(result.items()).isEmpty();
        assertThat(result.totalItems()).isEqualTo(1);
    }

    @Test
    void findReturnsAPublicLocationAndNothingForAHiddenOne() {
        var active = seed.business("Chez Awa", "ACTIVE");
        var suspended = seed.business("Chez Bakary", "SUSPENDED");
        var visible = openLocation(active, "Visible", 12.64, -8.0, 5000);
        var hidden = openLocation(suspended, "Hidden", 12.64, -8.0, 5000);

        assertThat(service.find(visible, null)).isPresent();
        assertThat(service.find(hidden, null)).isEmpty();
        assertThat(service.find(UUID.randomUUID(), null)).isEmpty();
    }

    @Test
    void findAppliesThePinToDistanceAndDeliverability() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = openLocation(business, "Near", PIN.latitude() + 0.009, PIN.longitude(), 5000);

        var view = service.find(location, PIN).orElseThrow();

        assertThat(view.distanceMeters()).isCloseTo(1000.0, within(15.0));
        assertThat(view.deliverable()).isTrue();
    }
}
```

- [ ] **Step 4: Run to verify it fails**

Run: `./mvnw -o test -Dtest=StorefrontLocationQueryIntegrationTests`
Expected: compilation FAIL, `StorefrontLocationQueryService` does not exist.

- [ ] **Step 5: Write the read model and port**

`PublicLocationSnapshot.java`:
```java
package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.BusinessType;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record PublicLocationSnapshot(
    UUID id,
    UUID businessId,
    String name,
    String address,
    String city,
    String province,
    LocationStatus status,
    int deliveryRadiusMeters,
    @Nullable OpeningHours openingHours,
    String businessDisplayName,
    @Nullable String businessLogoUrl,
    BusinessType businessType,
    BusinessStatus businessStatus,
    @Nullable Double distanceMeters) {
}
```

`PublicLocationReader.java`:
```java
package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.util.Optional;
import java.util.UUID;

public interface PublicLocationReader {

    Page<PublicLocationSnapshot> findPage(@Nullable GeoPoint pin, PageRequest pageRequest);

    Optional<PublicLocationSnapshot> findById(UUID locationId, @Nullable GeoPoint pin);
}
```

- [ ] **Step 6: Write the infrastructure reader**

`PublicLocationReaderImpl.java`:
```java
package com.amansi.vendormanagement.infrastructure;

import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.DaySchedule;
import com.amansi.vendormanagement.domain.LocationStatus;
import com.amansi.vendormanagement.domain.OpeningHours;
import com.amansi.vendormanagement.domain.PublicLocationReader;
import com.amansi.vendormanagement.domain.PublicLocationSnapshot;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.DayOfWeek;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

@Repository
class PublicLocationReaderImpl implements PublicLocationReader {

    private static final String DISTANCE_FROM_PIN =
        "st_distance(l.geo_point, cast(st_setsrid(st_makepoint(:lng, :lat), 4326) as geography))";

    private static final String NO_DISTANCE = "cast(null as double precision)";

    private static final String SELECT = """
        select l.id, l.business_id, l.name, l.address, l.city, l.province, l.status,
               l.delivery_radius_meters, b.display_name, b.logo_url, b.business_type,
               b.status as business_status, %s as distance_meters
        from vendormanagement.location l
        join vendormanagement.business b on b.id = l.business_id
        """;

    private static final String COUNT = """
        select count(*)
        from vendormanagement.location l
        join vendormanagement.business b on b.id = l.business_id
        """;

    private static final String HOURS = """
        select location_id, day_of_week, opens_at, closes_at
        from vendormanagement.location_opening_hours
        where location_id in (:ids)
        """;

    private record LocationRow(
        UUID id, UUID businessId, String name, String address, String city, String province,
        LocationStatus status, int deliveryRadiusMeters, String businessDisplayName,
        @Nullable String businessLogoUrl, BusinessType businessType, BusinessStatus businessStatus,
        @Nullable Double distanceMeters) {
    }

    private final NamedParameterJdbcTemplate jdbc;

    PublicLocationReaderImpl(JdbcTemplate jdbcTemplate) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbcTemplate);
    }

    @Override
    public Page<PublicLocationSnapshot> findPage(@Nullable GeoPoint pin, PageRequest pageRequest) {
        var params = parametersFor(pin)
            .addValue("limit", pageRequest.size())
            .addValue("offset", pageRequest.offset());
        var order = pin == null ? "l.name, l.id" : "distance_meters, l.id";
        var rows = jdbc.query(selectFor(pin) + " order by " + order + " limit :limit offset :offset", params,
            PublicLocationReaderImpl::mapRow);
        var total = jdbc.queryForObject(COUNT, Map.of(), Long.class);
        return new Page<>(snapshotsOf(rows), pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public Optional<PublicLocationSnapshot> findById(UUID locationId, @Nullable GeoPoint pin) {
        var params = parametersFor(pin).addValue("id", locationId);
        var rows = jdbc.query(selectFor(pin) + " where l.id = :id", params, PublicLocationReaderImpl::mapRow);
        return snapshotsOf(rows).stream().findFirst();
    }

    private static String selectFor(@Nullable GeoPoint pin) {
        return SELECT.formatted(pin == null ? NO_DISTANCE : DISTANCE_FROM_PIN);
    }

    private static MapSqlParameterSource parametersFor(@Nullable GeoPoint pin) {
        var params = new MapSqlParameterSource();
        if (pin != null) {
            params.addValue("lat", pin.latitude()).addValue("lng", pin.longitude());
        }
        return params;
    }

    private static LocationRow mapRow(ResultSet rs, int rowNum) throws SQLException {
        var rawDistance = rs.getDouble("distance_meters");
        Double distance = rs.wasNull() ? null : rawDistance;
        return new LocationRow(
            (UUID) rs.getObject("id"),
            (UUID) rs.getObject("business_id"),
            rs.getString("name"),
            rs.getString("address"),
            rs.getString("city"),
            rs.getString("province"),
            LocationStatus.valueOf(rs.getString("status")),
            rs.getInt("delivery_radius_meters"),
            rs.getString("display_name"),
            rs.getString("logo_url"),
            BusinessType.valueOf(rs.getString("business_type")),
            BusinessStatus.valueOf(rs.getString("business_status")),
            distance);
    }

    private List<PublicLocationSnapshot> snapshotsOf(List<LocationRow> rows) {
        var hours = hoursOf(rows.stream().map(LocationRow::id).toList());
        return rows.stream()
            .map(row -> new PublicLocationSnapshot(
                row.id(), row.businessId(), row.name(), row.address(), row.city(), row.province(),
                row.status(), row.deliveryRadiusMeters(), hours.get(row.id()), row.businessDisplayName(),
                row.businessLogoUrl(), row.businessType(), row.businessStatus(), row.distanceMeters()))
            .toList();
    }

    private Map<UUID, OpeningHours> hoursOf(Collection<UUID> locationIds) {
        if (locationIds.isEmpty()) {
            return Map.of();
        }
        var schedules = new HashMap<UUID, List<DaySchedule>>();
        jdbc.query(HOURS, Map.of("ids", locationIds), (RowCallbackHandler) rs ->
            schedules.computeIfAbsent((UUID) rs.getObject("location_id"), id -> new ArrayList<>())
                .add(new DaySchedule(
                    DayOfWeek.valueOf(rs.getString("day_of_week")),
                    rs.getObject("opens_at", LocalTime.class),
                    rs.getObject("closes_at", LocalTime.class))));
        return schedules.entrySet().stream()
            .collect(Collectors.toMap(Map.Entry::getKey, entry -> new OpeningHours(entry.getValue())));
    }
}
```

- [ ] **Step 7: Write the published query service**

`StorefrontLocationQueryService.java`:
```java
package com.amansi.vendormanagement.application;

import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.domain.LocationAvailability;
import com.amansi.vendormanagement.domain.OperatingZone;
import com.amansi.vendormanagement.domain.OrderingEligibility;
import com.amansi.vendormanagement.domain.PublicLocationReader;
import com.amansi.vendormanagement.domain.PublicLocationSnapshot;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class StorefrontLocationQueryService {

    private final PublicLocationReader reader;
    private final Clock clock;

    public StorefrontLocationQueryService(PublicLocationReader reader, Clock clock) {
        this.reader = reader;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public Page<PublicLocation> list(@Nullable GeoPoint pin, PageRequest pageRequest) {
        return reader.findPage(pin, pageRequest).map(this::viewOf);
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public Optional<PublicLocation> find(UUID locationId, @Nullable GeoPoint pin) {
        return reader.findById(locationId, pin).map(this::viewOf);
    }

    private PublicLocation viewOf(PublicLocationSnapshot snapshot) {
        var now = clock.instant();
        var hours = snapshot.openingHours();
        var availability = LocationAvailability.of(snapshot.status(), hours, now, OperatingZone.MALI);
        var blockedBy = OrderingEligibility.blockedBy(
            snapshot.businessStatus(), availability, snapshot.deliveryRadiusMeters(), snapshot.distanceMeters());
        var nextOpensAt = availability == LocationAvailability.OPEN || hours == null
            ? null
            : hours.nextOpeningAfter(now, OperatingZone.MALI);
        var distance = snapshot.distanceMeters();
        return new PublicLocation(
            snapshot.id(), snapshot.businessId(), snapshot.name(), snapshot.address(), snapshot.city(),
            snapshot.province(), snapshot.businessDisplayName(), snapshot.businessLogoUrl(),
            snapshot.businessType(), availability.name(), nextOpensAt, distance,
            distance == null ? null : distance <= snapshot.deliveryRadiusMeters(),
            blockedBy == null, blockedBy == null ? null : blockedBy.name());
    }

    public record PublicLocation(
        UUID id,
        UUID businessId,
        String name,
        String address,
        String city,
        String province,
        String businessDisplayName,
        @Nullable String businessLogoUrl,
        BusinessType businessType,
        String availability,
        @Nullable Instant nextOpensAt,
        @Nullable Double distanceMeters,
        @Nullable Boolean deliverable,
        boolean canOrder,
        @Nullable String cannotOrderReason) {
    }
}
```

- [ ] **Step 8: Run the tests to verify they pass**

Run: `./mvnw -o test -Dtest='StorefrontLocationQueryIntegrationTests,PageRequestTests'`
Expected: PASS.

- [ ] **Step 9: Commit**

```bash
git add src/main/java src/test/java
git commit -m "feat: storefront location query with distance, availability and ordering eligibility"
```

---

### Task 5: Storefront menu query (published by catalog)

**Files:**
- Modify: `backend/src/main/java/com/amansi/platformadmin/application/CategoryService.java` (add `refsOf`)
- Create: `backend/src/main/java/com/amansi/catalog/domain/PublicMenuSnapshot.java`
- Create: `backend/src/main/java/com/amansi/catalog/domain/PublicMenuReader.java`
- Create: `backend/src/main/java/com/amansi/catalog/infrastructure/PublicMenuReaderImpl.java`
- Create: `backend/src/main/java/com/amansi/catalog/application/StorefrontMenuQueryService.java`
- Test: `backend/src/test/java/com/amansi/catalog/application/StorefrontMenuQueryIntegrationTests.java`

**Interfaces:**
- Consumes: `@StorefrontRead`, `StorefrontSeed`, `CategoryService.refsOf`, `TenantId`, `Money`, `CurrencyCode`.
- Produces:
  - `CategoryService.refsOf(Collection<UUID> categoryIds): List<CategoryRef>` (any category status, missing ids skipped).
  - `StorefrontMenuQueryService.menuOf(UUID businessId): PublicMenu`.
  - Nested public records: `PublicMenu(List<PublicMenuGroup> menuGroups, List<PublicProduct> uncategorized)`, `PublicMenuGroup(UUID id, String name, List<PublicProduct> products)`, `PublicProduct(UUID id, String name, @Nullable String description, Money price, UUID categoryId, String categoryName, List<String> imageUrls, List<PublicOptionGroup> optionGroups)`, `PublicOptionGroup(UUID id, String name, boolean required, int minSelections, int maxSelections, List<PublicOption> options)`, `PublicOption(UUID id, String name, Money priceDelta)`.

- [ ] **Step 1: Write the failing test**

`StorefrontMenuQueryIntegrationTests.java`:
```java
package com.amansi.catalog.application;

import com.amansi.catalog.application.StorefrontMenuQueryService.PublicProduct;
import com.amansi.platformadmin.application.CategoryService;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class StorefrontMenuQueryIntegrationTests {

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
    StorefrontMenuQueryService service;

    @Autowired
    CategoryService categoryService;

    StorefrontSeed seed;

    @BeforeEach
    void reset() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
    }

    private static List<String> names(List<PublicProduct> products) {
        return products.stream().map(PublicProduct::name).toList();
    }

    @Test
    void groupsProductsByTheVendorsMenuGroupsInTheirDisplayOrder() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var category = seed.category("Mains", "ACTIVE");
        var drinks = seed.menuGroup(business, "Drinks", 2);
        var mains = seed.menuGroup(business, "Mains", 1);
        var riz = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        var jus = seed.product(business, category, "Jus de bissap", 500, "ACTIVE");
        var attieke = seed.product(business, category, "Attieke", 1500, "ACTIVE");
        seed.menuGroupProduct(business, mains, riz);
        seed.menuGroupProduct(business, mains, attieke);
        seed.menuGroupProduct(business, drinks, jus);

        var menu = service.menuOf(business);

        assertThat(menu.menuGroups()).extracting(StorefrontMenuQueryService.PublicMenuGroup::name)
            .containsExactly("Mains", "Drinks");
        assertThat(names(menu.menuGroups().get(0).products())).containsExactly("Attieke", "Riz gras");
        assertThat(names(menu.menuGroups().get(1).products())).containsExactly("Jus de bissap");
        assertThat(menu.uncategorized()).isEmpty();
    }

    @Test
    void productsInNoMenuGroupAreReportedSeparately() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var category = seed.category("Mains", "ACTIVE");
        seed.product(business, category, "Loose product", 1000, "ACTIVE");

        var menu = service.menuOf(business);

        assertThat(menu.menuGroups()).isEmpty();
        assertThat(names(menu.uncategorized())).containsExactly("Loose product");
    }

    @Test
    void inactiveProductsAreHiddenAndAnEmptiedGroupIsOmitted() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var category = seed.category("Mains", "ACTIVE");
        var group = seed.menuGroup(business, "Specials", 1);
        var inactive = seed.product(business, category, "Sold out", 1000, "INACTIVE");
        seed.menuGroupProduct(business, group, inactive);
        seed.product(business, category, "Hidden loose", 1000, "INACTIVE");

        var menu = service.menuOf(business);

        assertThat(menu.menuGroups()).isEmpty();
        assertThat(menu.uncategorized()).isEmpty();
    }

    @Test
    void productCarriesPriceCategoryImagesAndOptionsInOrder() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var category = seed.category("Mains", "ACTIVE");
        var product = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        seed.image(business, product, "https://img.test/second.png", 1);
        seed.image(business, product, "https://img.test/first.png", 0);
        var size = seed.optionGroup(business, product, "Size", true, 1, 1, 2);
        var spice = seed.optionGroup(business, product, "Spice", false, 0, 2, 1);
        seed.option(business, size, "Large", 500, 2);
        seed.option(business, size, "Regular", 0, 1);
        seed.option(business, spice, "Extra hot", 0, 1);

        var loaded = service.menuOf(business).uncategorized().get(0);

        assertThat(loaded.price()).isEqualTo(Money.of(2500, CurrencyCode.XOF));
        assertThat(loaded.categoryId()).isEqualTo(category);
        assertThat(loaded.categoryName()).startsWith("Mains");
        assertThat(loaded.imageUrls()).containsExactly("https://img.test/first.png", "https://img.test/second.png");
        assertThat(loaded.optionGroups()).extracting(StorefrontMenuQueryService.PublicOptionGroup::name)
            .containsExactly("Spice", "Size");
        var sizeGroup = loaded.optionGroups().get(1);
        assertThat(sizeGroup.required()).isTrue();
        assertThat(sizeGroup.minSelections()).isEqualTo(1);
        assertThat(sizeGroup.maxSelections()).isEqualTo(1);
        assertThat(sizeGroup.options()).extracting(StorefrontMenuQueryService.PublicOption::name)
            .containsExactly("Regular", "Large");
        assertThat(sizeGroup.options().get(1).priceDelta()).isEqualTo(Money.of(500, CurrencyCode.XOF));
    }

    @Test
    void aDeprecatedCategoryStillNamesItsProducts() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var deprecated = seed.category("Old", "DEPRECATED");
        seed.product(business, deprecated, "Legacy dish", 1000, "ACTIVE");

        var product = service.menuOf(business).uncategorized().get(0);

        assertThat(product.categoryName()).startsWith("Old");
    }

    @Test
    void aSuspendedBusinessHasNoMenu() {
        var business = seed.business("Chez Awa", "SUSPENDED");
        var category = seed.category("Mains", "ACTIVE");
        var group = seed.menuGroup(business, "Mains", 1);
        seed.menuGroupProduct(business, group, seed.product(business, category, "Hidden", 1000, "ACTIVE"));

        var menu = service.menuOf(business);

        assertThat(menu.menuGroups()).isEmpty();
        assertThat(menu.uncategorized()).isEmpty();
    }

    @Test
    void oneBusinessNeverSeesAnotherBusinessesProducts() {
        var awa = seed.business("Chez Awa", "ACTIVE");
        var bakary = seed.business("Chez Bakary", "ACTIVE");
        var category = seed.category("Mains", "ACTIVE");
        seed.product(awa, category, "Awa dish", 1000, "ACTIVE");
        seed.product(bakary, category, "Bakary dish", 1000, "ACTIVE");

        assertThat(names(service.menuOf(awa).uncategorized())).containsExactly("Awa dish");
        assertThat(names(service.menuOf(bakary).uncategorized())).containsExactly("Bakary dish");
    }

    @Test
    void refsOfReturnsKnownCategoriesOfAnyStatusAndSkipsUnknownIds() {
        var active = seed.category("Active", "ACTIVE");
        var deprecated = seed.category("Deprecated", "DEPRECATED");

        var refs = categoryService.refsOf(List.of(active, deprecated, UUID.randomUUID()));

        assertThat(refs).extracting(CategoryService.CategoryRef::id).containsExactlyInAnyOrder(active, deprecated);
    }
}
```

- [ ] **Step 2: Run to verify it fails**

Run: `./mvnw -o test -Dtest=StorefrontMenuQueryIntegrationTests`
Expected: compilation FAIL, `StorefrontMenuQueryService` and `refsOf` do not exist.

- [ ] **Step 3: Add `refsOf` to `CategoryService`**

In `CategoryService.java`, directly after the existing `namesOf` method, add:
```java
    public List<CategoryRef> refsOf(java.util.Collection<UUID> categoryIds) {
        return categoryIds.stream()
            .map(repository::findById)
            .flatMap(Optional::stream)
            .map(category -> new CategoryRef(category.id(), category.name()))
            .toList();
    }
```

- [ ] **Step 4: Write the read model and port**

`PublicMenuSnapshot.java`:
```java
package com.amansi.catalog.domain;

import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record PublicMenuSnapshot(List<PublicMenuGroupSnapshot> menuGroups, List<PublicProductSnapshot> uncategorized) {

    public record PublicMenuGroupSnapshot(UUID id, String name, List<PublicProductSnapshot> products) {
    }

    public record PublicProductSnapshot(
        UUID id, String name, @Nullable String description, Money price, UUID categoryId,
        List<String> imageUrls, List<PublicOptionGroupSnapshot> optionGroups) {
    }

    public record PublicOptionGroupSnapshot(
        UUID id, String name, boolean required, int minSelections, int maxSelections,
        List<PublicOptionSnapshot> options) {
    }

    public record PublicOptionSnapshot(UUID id, String name, Money priceDelta) {
    }
}
```

`PublicMenuReader.java`:
```java
package com.amansi.catalog.domain;

import com.amansi.sharedkernel.TenantId;

public interface PublicMenuReader {

    PublicMenuSnapshot readMenu(TenantId businessId);
}
```

- [ ] **Step 5: Write the infrastructure reader**

`PublicMenuReaderImpl.java`:
```java
package com.amansi.catalog.infrastructure;

import com.amansi.catalog.domain.PublicMenuReader;
import com.amansi.catalog.domain.PublicMenuSnapshot;
import com.amansi.catalog.domain.PublicMenuSnapshot.PublicMenuGroupSnapshot;
import com.amansi.catalog.domain.PublicMenuSnapshot.PublicOptionGroupSnapshot;
import com.amansi.catalog.domain.PublicMenuSnapshot.PublicOptionSnapshot;
import com.amansi.catalog.domain.PublicMenuSnapshot.PublicProductSnapshot;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.TenantId;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Repository
class PublicMenuReaderImpl implements PublicMenuReader {

    private static final String PRODUCTS = """
        select id, name, description, base_price_minor_units, base_price_currency, category_id
        from catalog.product
        where business_id = :businessId and status = 'ACTIVE'
        order by name, id
        """;

    private static final String IMAGES = """
        select product_id, url
        from catalog.product_image
        where business_id = :businessId
        order by position, id
        """;

    private static final String OPTION_GROUPS = """
        select id, product_id, name, required, min_selections, max_selections
        from catalog.option_group
        where business_id = :businessId
        order by display_order, id
        """;

    private static final String OPTIONS = """
        select id, option_group_id, name, price_delta_minor_units, price_delta_currency
        from catalog.option
        where business_id = :businessId
        order by display_order, id
        """;

    private static final String MENU_GROUPS = """
        select id, name
        from catalog.menu_group
        where business_id = :businessId
        order by display_order, id
        """;

    private static final String MENU_GROUP_PRODUCTS = """
        select menu_group_id, product_id
        from catalog.menu_group_product
        where business_id = :businessId
        """;

    private final NamedParameterJdbcTemplate jdbc;

    PublicMenuReaderImpl(JdbcTemplate jdbcTemplate) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbcTemplate);
    }

    @Override
    public PublicMenuSnapshot readMenu(TenantId businessId) {
        var params = Map.of("businessId", businessId.value());
        var products = productsOf(params);
        var groupLinks = jdbc.query(MENU_GROUP_PRODUCTS, params, (rs, rowNum) ->
            Map.entry((UUID) rs.getObject("menu_group_id"), (UUID) rs.getObject("product_id")));

        var groups = new ArrayList<PublicMenuGroupSnapshot>();
        var placedProductIds = new HashSet<UUID>();
        jdbc.query(MENU_GROUPS, params, (rs, rowNum) -> Map.entry((UUID) rs.getObject("id"), rs.getString("name")))
            .forEach(group -> {
                var members = groupLinks.stream()
                    .filter(link -> link.getKey().equals(group.getKey()))
                    .map(link -> products.get(link.getValue()))
                    .filter(product -> product != null)
                    .sorted(Comparator.comparing(PublicProductSnapshot::name).thenComparing(PublicProductSnapshot::id))
                    .toList();
                if (!members.isEmpty()) {
                    groups.add(new PublicMenuGroupSnapshot(group.getKey(), group.getValue(), members));
                    members.forEach(member -> placedProductIds.add(member.id()));
                }
            });

        var uncategorized = products.values().stream()
            .filter(product -> !placedProductIds.contains(product.id()))
            .toList();
        return new PublicMenuSnapshot(groups, uncategorized);
    }

    private Map<UUID, PublicProductSnapshot> productsOf(Map<String, UUID> params) {
        var imagesByProduct = new LinkedHashMap<UUID, List<String>>();
        jdbc.query(IMAGES, params, (rs, rowNum) -> Map.entry((UUID) rs.getObject("product_id"), rs.getString("url")))
            .forEach(image -> imagesByProduct.computeIfAbsent(image.getKey(), id -> new ArrayList<>()).add(image.getValue()));

        var optionsByGroup = new LinkedHashMap<UUID, List<PublicOptionSnapshot>>();
        jdbc.query(OPTIONS, params, (rs, rowNum) -> Map.entry(
                (UUID) rs.getObject("option_group_id"),
                new PublicOptionSnapshot(
                    (UUID) rs.getObject("id"),
                    rs.getString("name"),
                    Money.of(rs.getLong("price_delta_minor_units"), CurrencyCode.valueOf(rs.getString("price_delta_currency"))))))
            .forEach(option -> optionsByGroup.computeIfAbsent(option.getKey(), id -> new ArrayList<>()).add(option.getValue()));

        var groupsByProduct = new LinkedHashMap<UUID, List<PublicOptionGroupSnapshot>>();
        jdbc.query(OPTION_GROUPS, params, (rs, rowNum) -> Map.entry(
                (UUID) rs.getObject("product_id"),
                new PublicOptionGroupSnapshot(
                    (UUID) rs.getObject("id"),
                    rs.getString("name"),
                    rs.getBoolean("required"),
                    rs.getInt("min_selections"),
                    rs.getInt("max_selections"),
                    optionsByGroup.getOrDefault((UUID) rs.getObject("id"), List.of()))))
            .forEach(group -> groupsByProduct.computeIfAbsent(group.getKey(), id -> new ArrayList<>()).add(group.getValue()));

        var products = new LinkedHashMap<UUID, PublicProductSnapshot>();
        jdbc.query(PRODUCTS, params, (rs, rowNum) -> new PublicProductSnapshot(
                (UUID) rs.getObject("id"),
                rs.getString("name"),
                rs.getString("description"),
                Money.of(rs.getLong("base_price_minor_units"), CurrencyCode.valueOf(rs.getString("base_price_currency"))),
                (UUID) rs.getObject("category_id"),
                imagesByProduct.getOrDefault((UUID) rs.getObject("id"), List.of()),
                groupsByProduct.getOrDefault((UUID) rs.getObject("id"), List.of())))
            .forEach(product -> products.put(product.id(), product));
        return products;
    }
}
```
- [ ] **Step 6: Write the published query service**

`StorefrontMenuQueryService.java`:
```java
package com.amansi.catalog.application;

import com.amansi.catalog.domain.PublicMenuReader;
import com.amansi.catalog.domain.PublicMenuSnapshot;
import com.amansi.catalog.domain.PublicMenuSnapshot.PublicProductSnapshot;
import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.platformadmin.application.CategoryService;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.TenantId;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@NamedInterface
@Service
public class StorefrontMenuQueryService {

    private final PublicMenuReader reader;
    private final CategoryService categoryService;

    public StorefrontMenuQueryService(PublicMenuReader reader, CategoryService categoryService) {
        this.reader = reader;
        this.categoryService = categoryService;
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public PublicMenu menuOf(UUID businessId) {
        var snapshot = reader.readMenu(TenantId.of(businessId));
        var categoryNames = categoryNamesOf(snapshot);
        return new PublicMenu(
            snapshot.menuGroups().stream()
                .map(group -> new PublicMenuGroup(
                    group.id(), group.name(),
                    group.products().stream().map(product -> productOf(product, categoryNames)).toList()))
                .toList(),
            snapshot.uncategorized().stream().map(product -> productOf(product, categoryNames)).toList());
    }

    private Map<UUID, String> categoryNamesOf(PublicMenuSnapshot snapshot) {
        var categoryIds = Stream.concat(
                snapshot.menuGroups().stream().flatMap(group -> group.products().stream()),
                snapshot.uncategorized().stream())
            .map(PublicProductSnapshot::categoryId)
            .collect(Collectors.toSet());
        return categoryService.refsOf(categoryIds).stream()
            .collect(Collectors.toMap(CategoryService.CategoryRef::id, CategoryService.CategoryRef::name));
    }

    private static PublicProduct productOf(PublicProductSnapshot product, Map<UUID, String> categoryNames) {
        var categoryName = Objects.requireNonNull(
            categoryNames.get(product.categoryId()), () -> "missing category " + product.categoryId());
        return new PublicProduct(
            product.id(), product.name(), product.description(), product.price(), product.categoryId(),
            categoryName, product.imageUrls(),
            product.optionGroups().stream()
                .map(group -> new PublicOptionGroup(
                    group.id(), group.name(), group.required(), group.minSelections(), group.maxSelections(),
                    group.options().stream()
                        .map(option -> new PublicOption(option.id(), option.name(), option.priceDelta()))
                        .toList()))
                .toList());
    }

    public record PublicMenu(List<PublicMenuGroup> menuGroups, List<PublicProduct> uncategorized) {
    }

    public record PublicMenuGroup(UUID id, String name, List<PublicProduct> products) {
    }

    public record PublicProduct(
        UUID id, String name, @Nullable String description, Money price, UUID categoryId, String categoryName,
        List<String> imageUrls, List<PublicOptionGroup> optionGroups) {
    }

    public record PublicOptionGroup(
        UUID id, String name, boolean required, int minSelections, int maxSelections, List<PublicOption> options) {
    }

    public record PublicOption(UUID id, String name, Money priceDelta) {
    }
}
```

- [ ] **Step 7: Run the tests to verify they pass**

Run: `./mvnw -o test -Dtest='StorefrontMenuQueryIntegrationTests,CatalogIntegrationTests,CategoryTaxonomyIntegrationTests'`
Expected: PASS.

- [ ] **Step 8: Commit**

```bash
git add src/main/java src/test/java
git commit -m "feat: storefront menu query grouped by the vendor's menu groups"
```

---

### Task 6: The `storefront` module and HTTP API

**Files:**
- Create: `backend/src/main/java/com/amansi/storefront/package-info.java`
- Create: `backend/src/main/java/com/amansi/storefront/application/package-info.java`
- Create: `backend/src/main/java/com/amansi/storefront/application/StorefrontService.java`
- Create: `backend/src/main/java/com/amansi/storefront/interfaces/package-info.java`
- Create: `backend/src/main/java/com/amansi/storefront/interfaces/StorefrontController.java`
- Create: `backend/src/main/java/com/amansi/storefront/interfaces/StorefrontLocationResponse.java`
- Create: `backend/src/main/java/com/amansi/storefront/interfaces/StorefrontMenuResponse.java`
- Modify: `backend/src/test/java/com/amansi/ModularityTests.java` (add `"storefront"`)
- Test: `backend/src/test/java/com/amansi/storefront/interfaces/StorefrontControllerIntegrationTests.java`

**Interfaces:**
- Consumes: `StorefrontLocationQueryService`, `StorefrontMenuQueryService`, `PageRequest`, `GeoPoint`, `ResourceNotFoundException`.
- Produces: `GET /api/v1/customer/storefront/locations`, `GET /api/v1/customer/storefront/locations/{locationId}/menu`.

- [ ] **Step 1: Write the failing test and update the module list**

In `ModularityTests.java`, add `"storefront"` to the `expected` list, after `"wishlist"`:
```java
            "notifications", "chat", "addressesgeo", "wishlist", "storefront"
```

`StorefrontControllerIntegrationTests.java`:
```java
package com.amansi.storefront.interfaces;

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
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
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

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@Testcontainers
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class StorefrontControllerIntegrationTests {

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
            return Clock.fixed(Instant.parse("2026-09-25T12:00:00Z"), ZoneOffset.UTC);
        }
    }

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    StorefrontSeed seed;
    String customerToken;
    UUID business;
    UUID location;

    @BeforeEach
    void seedData() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        customerToken = "Bearer " + tokenService.issueAccessToken(
            UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        var category = seed.category("Mains", "ACTIVE");
        var group = seed.menuGroup(business, "Mains", 1);
        var product = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        seed.menuGroupProduct(business, group, product);
        seed.optionGroup(business, product, "Size", true, 1, 1, 1);
    }

    @Test
    void listRequiresAToken() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void listRefusesANonCustomerToken() throws Exception {
        var vendorToken = tokenService.issueAccessToken(
            UUID.randomUUID(), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(get("/api/v1/customer/storefront/locations").header("Authorization", "Bearer " + vendorToken))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void listReturnsLocationsWithAvailabilityAndOrderingFlags() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations")
                .param("lat", "12.6392").param("lng", "-8.0029")
                .header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.totalItems").value(1))
            .andExpect(jsonPath("$.items[0].name").value("Awa Hamdallaye"))
            .andExpect(jsonPath("$.items[0].business.displayName").value("Chez Awa"))
            .andExpect(jsonPath("$.items[0].availability").value("OPEN"))
            .andExpect(jsonPath("$.items[0].deliverable").value(true))
            .andExpect(jsonPath("$.items[0].canOrder").value(true));
    }

    @Test
    void listWithoutAPinStillWorks() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.items[0].distanceMeters").doesNotExist())
            .andExpect(jsonPath("$.items[0].canOrder").value(true));
    }

    @Test
    void listClampsAnOversizedPageSize() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("size", "1000")
                .header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.size").value(50));
    }

    @Test
    void listRejectsBadPagingValues() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("page", "-1")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("size", "0")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
    }

    @Test
    void listRejectsAPinWithOnlyOneCoordinate() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("lat", "12.6")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("lng", "-8.0")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
    }

    @Test
    void listRejectsOutOfRangeAndNonFiniteCoordinates() throws Exception {
        for (var bad : new String[][] {{"91", "0"}, {"0", "181"}, {"NaN", "0"}, {"0", "Infinity"}}) {
            mockMvc.perform(get("/api/v1/customer/storefront/locations")
                    .param("lat", bad[0]).param("lng", bad[1])
                    .header("Authorization", customerToken))
                .andExpect(status().isBadRequest());
        }
    }

    @Test
    void menuReturnsTheLocationAndItsGroupedProducts() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", location)
                .header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.location.canOrder").value(true))
            .andExpect(jsonPath("$.menuGroups[0].name").value("Mains"))
            .andExpect(jsonPath("$.menuGroups[0].products[0].name").value("Riz gras"))
            .andExpect(jsonPath("$.menuGroups[0].products[0].price.amount").value(2500))
            .andExpect(jsonPath("$.menuGroups[0].products[0].price.currency").value("XOF"))
            .andExpect(jsonPath("$.menuGroups[0].products[0].optionGroups[0].name").value("Size"));
    }

    @Test
    void menuOfAnUnknownLocationIsNotFound() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", UUID.randomUUID())
                .header("Authorization", customerToken))
            .andExpect(status().isNotFound());
    }

    @Test
    void menuOfASuspendedBusinessLooksIdenticalToAnUnknownLocation() throws Exception {
        var suspended = seed.business("Chez Bakary", "SUSPENDED");
        var hidden = seed.location(suspended, "Hidden", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(hidden, suspended, "08:00", "22:00");

        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", hidden)
                .header("Authorization", customerToken))
            .andExpect(status().isNotFound());
    }

    @Test
    void menuRequiresACustomerToken() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", location))
            .andExpect(status().isUnauthorized());
    }
}
```

- [ ] **Step 2: Run to verify it fails**

Run: `./mvnw -o test -Dtest='StorefrontControllerIntegrationTests,ModularityTests'`
Expected: FAIL. `ModularityTests.expectedModulesAreDetected` reports `storefront` missing, and the controller tests get 404 or 401 for the unknown route.

- [ ] **Step 3: Write the module and composition service**

`storefront/package-info.java`:
```java
@org.jspecify.annotations.NullMarked
package com.amansi.storefront;
```

`storefront/application/package-info.java`:
```java
@org.jspecify.annotations.NullMarked
package com.amansi.storefront.application;
```

`storefront/interfaces/package-info.java`:
```java
@org.jspecify.annotations.NullMarked
package com.amansi.storefront.interfaces;
```

`StorefrontService.java`:
```java
package com.amansi.storefront.application;

import com.amansi.catalog.application.StorefrontMenuQueryService;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicMenu;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService.PublicLocation;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
public class StorefrontService {

    private final StorefrontLocationQueryService locations;
    private final StorefrontMenuQueryService menus;

    public StorefrontService(StorefrontLocationQueryService locations, StorefrontMenuQueryService menus) {
        this.locations = locations;
        this.menus = menus;
    }

    public Page<PublicLocation> listLocations(@Nullable GeoPoint pin, PageRequest pageRequest) {
        return locations.list(pin, pageRequest);
    }

    public StorefrontMenu menuOf(UUID locationId, @Nullable GeoPoint pin) {
        var location = locations.find(locationId, pin)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
        return new StorefrontMenu(location, menus.menuOf(location.businessId()));
    }

    public record StorefrontMenu(PublicLocation location, PublicMenu menu) {
    }
}
```

- [ ] **Step 4: Write the response records**

`StorefrontLocationResponse.java`:
```java
package com.amansi.storefront.interfaces;

import com.amansi.vendormanagement.application.StorefrontLocationQueryService.PublicLocation;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record StorefrontLocationResponse(
    UUID id,
    String name,
    String address,
    String city,
    String province,
    Business business,
    String availability,
    @Nullable Instant nextOpensAt,
    @Nullable Double distanceMeters,
    @Nullable Boolean deliverable,
    boolean canOrder,
    @Nullable String cannotOrderReason) {

    public record Business(UUID id, String displayName, @Nullable String logoUrl, String type) {
    }

    public static StorefrontLocationResponse from(PublicLocation location) {
        return new StorefrontLocationResponse(
            location.id(), location.name(), location.address(), location.city(), location.province(),
            new Business(location.businessId(), location.businessDisplayName(), location.businessLogoUrl(),
                location.businessType().name()),
            location.availability(), location.nextOpensAt(), location.distanceMeters(), location.deliverable(),
            location.canOrder(), location.cannotOrderReason());
    }
}
```

`StorefrontMenuResponse.java`:
```java
package com.amansi.storefront.interfaces;

import com.amansi.catalog.application.StorefrontMenuQueryService.PublicMenuGroup;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicOption;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicOptionGroup;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicProduct;
import com.amansi.sharedkernel.Money;
import com.amansi.storefront.application.StorefrontService.StorefrontMenu;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record StorefrontMenuResponse(
    StorefrontLocationResponse location, List<MenuGroup> menuGroups, List<Product> uncategorized) {

    public record MenuGroup(UUID id, String name, List<Product> products) {
    }

    public record Product(
        UUID id, String name, @Nullable String description, Price price, Category category,
        List<String> images, List<OptionGroup> optionGroups) {
    }

    public record Category(UUID id, String name) {
    }

    public record OptionGroup(
        UUID id, String name, boolean required, int minSelections, int maxSelections, List<Option> options) {
    }

    public record Option(UUID id, String name, Price priceDelta) {
    }

    public record Price(long amount, String currency) {

        static Price from(Money money) {
            return new Price(money.amountMinorUnits(), money.currency().name());
        }
    }

    public static StorefrontMenuResponse from(StorefrontMenu storefrontMenu) {
        var menu = storefrontMenu.menu();
        return new StorefrontMenuResponse(
            StorefrontLocationResponse.from(storefrontMenu.location()),
            menu.menuGroups().stream().map(StorefrontMenuResponse::groupOf).toList(),
            menu.uncategorized().stream().map(StorefrontMenuResponse::productOf).toList());
    }

    private static MenuGroup groupOf(PublicMenuGroup group) {
        return new MenuGroup(group.id(), group.name(), group.products().stream().map(StorefrontMenuResponse::productOf).toList());
    }

    private static Product productOf(PublicProduct product) {
        return new Product(
            product.id(), product.name(), product.description(), Price.from(product.price()),
            new Category(product.categoryId(), product.categoryName()), product.imageUrls(),
            product.optionGroups().stream().map(StorefrontMenuResponse::optionGroupOf).toList());
    }

    private static OptionGroup optionGroupOf(PublicOptionGroup group) {
        return new OptionGroup(
            group.id(), group.name(), group.required(), group.minSelections(), group.maxSelections(),
            group.options().stream().map(StorefrontMenuResponse::optionOf).toList());
    }

    private static Option optionOf(PublicOption option) {
        return new Option(option.id(), option.name(), Price.from(option.priceDelta()));
    }
}
```

- [ ] **Step 5: Write the controller**

`StorefrontController.java`:
```java
package com.amansi.storefront.interfaces;

import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.storefront.application.StorefrontService;
import org.jspecify.annotations.Nullable;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/storefront")
public class StorefrontController {

    private static final int MAX_PAGE_SIZE = 50;

    private final StorefrontService storefrontService;

    public StorefrontController(StorefrontService storefrontService) {
        this.storefrontService = storefrontService;
    }

    @GetMapping("/locations")
    public Page<StorefrontLocationResponse> locations(
            @RequestParam(required = false) @Nullable Double lat,
            @RequestParam(required = false) @Nullable Double lng,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return storefrontService
            .listLocations(pinOf(lat, lng), PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(StorefrontLocationResponse::from);
    }

    @GetMapping("/locations/{locationId}/menu")
    public StorefrontMenuResponse menu(
            @PathVariable UUID locationId,
            @RequestParam(required = false) @Nullable Double lat,
            @RequestParam(required = false) @Nullable Double lng) {
        return StorefrontMenuResponse.from(storefrontService.menuOf(locationId, pinOf(lat, lng)));
    }

    private static @Nullable GeoPoint pinOf(@Nullable Double lat, @Nullable Double lng) {
        if (lat == null && lng == null) {
            return null;
        }
        if (lat == null || lng == null) {
            throw new IllegalArgumentException("lat and lng must be provided together");
        }
        if (!Double.isFinite(lat) || !Double.isFinite(lng)) {
            throw new IllegalArgumentException("lat and lng must be finite numbers");
        }
        return GeoPoint.of(lat, lng);
    }
}
```

- [ ] **Step 6: Run the tests to verify they pass**

Run: `./mvnw -o test -Dtest='StorefrontControllerIntegrationTests,ModularityTests'`
Expected: PASS. If `ModularityTests.modulesAreVerified` reports a boundary violation naming a type in another module's non-published package, do not add `@NamedInterface` to domain types. Change the consumer to use only the published service class and its nested records.

- [ ] **Step 7: Commit**

```bash
git add src/main/java src/test/java
git commit -m "feat: storefront module with customer location list and menu endpoints"
```

---

### Task 7: Documentation and full verification

**Files:**
- Modify: `docs/MULTI_TENANCY.md` (§7)
- Modify: `docs/ARCHITECTURE.md` (§3 module map)
- Modify: `docs/PRODUCT_REQUIREMENTS.md` (§7)

- [ ] **Step 1: Update `MULTI_TENANCY.md` §7**

In the table, after the `Review` row, add:
```
| Public storefront reads (restaurant list, menus) | Platform-global, read-only. A customer session sees only rows meant to be public (`ACTIVE` businesses, their locations, active products with options and images, menu groups), enforced by additive `for select` row-level-security policies keyed on the transaction-local setting `app.storefront`, never by the admin pool |
```
After the paragraph that starts "An Order/Payment/Cart is tenant-scoped through its Location", add:
```
Public storefront reads are a third scope, distinct from tenant-scoped access and from the audited
Platform Admin path. They exist so a customer can browse across vendors. The policies are
read-only and additive: they never widen what a vendor or admin session can see or write, and the
`app.storefront` setting is set only by `@StorefrontRead` on storefront query methods, inside a
read-only transaction.
```

- [ ] **Step 2: Update `ARCHITECTURE.md` §3**

In the module-map block, after the `wishlist` line, add:
```
storefront               (read-only customer browsing: composes vendor-management and catalog queries; no aggregates or tables)
```

- [ ] **Step 3: Update `PRODUCT_REQUIREMENTS.md` §7**

Add a row to the confirmed-decisions table:
```
| Storefront reads (confirmed 2026-09-25) | Public cross-vendor reads use database-enforced public visibility, not the admin pool. The customer list shows all locations of `ACTIVE` businesses with availability and next opening time. A location can take an order only when its business is `ACTIVE`, its status is `OPEN`, and the current time (Mali time) is inside its opening hours. The client may send the customer's pin, which sorts nearest first and marks locations whose delivery radius does not reach the customer. Implemented: `GET /api/v1/customer/storefront/locations` and `/locations/{id}/menu`. |
```

- [ ] **Step 4: Run the complete backend suite**

Run: `./mvnw -o verify`
Then confirm the totals from the reports:
```bash
python3 - <<'E'
import glob,re
t=f=e=s=0
for p in glob.glob('target/surefire-reports/TEST-*.xml'):
    m=re.search(r'tests="(\d+)" errors="(\d+)" skipped="(\d+)" failures="(\d+)"',open(p).read(2000))
    if m:
        a,b,c,d=map(int,m.groups());t+=a;e+=b;s+=c;f+=d
print(t,"tests",f,"failures",e,"errors",s,"skipped")
E
```
Expected: `BUILD SUCCESS`, 0 failures, 0 errors. The Surefire "kill self fork JVM" message during shutdown is the existing container teardown noise, not a failure.

- [ ] **Step 5: Confirm the migration applies to a database that already has data**

The dev database already has businesses and locations. Validate `V35` against it without keeping any change:
```bash
{ echo "begin;"; cat src/main/resources/db/migration/V35__storefront_public_reads.sql; \
  echo "select count(*) as locations_without_geo_point from vendormanagement.location where geo_point is null;"; \
  echo "rollback;"; } | docker exec -i amansi-postgres psql -U postgres -d amansi -v ON_ERROR_STOP=1
```
Expected: no error, and `locations_without_geo_point` is `0`. The `rollback` leaves the dev database untouched; Flyway applies `V35` for real the next time the backend starts.

- [ ] **Step 6: Commit**

```bash
git add docs
git commit -m "docs: record public storefront reads in the tenancy, architecture and requirements docs"
```

---

## Self-Review

**Spec coverage**

| Spec requirement | Task |
|---|---|
| New `storefront` module, no tables | 6 |
| Published query interfaces in `vendormanagement` and `catalog` | 4, 5 |
| `@StorefrontRead` aspect and `app.storefront` setting | 3 |
| `V35` additive `for select` policies for all listed tables | 3 |
| Generated `geography` column and GiST index | 3 |
| `OpeningHours.isOpenAt` / `nextOpeningAfter`, overnight, Mali zone | 1 |
| Ordering eligibility and reason codes, precedence | 2 |
| `GET /locations` fields, sort, paging, pin optional | 4, 6 |
| `GET /locations/{id}/menu` grouping, uncategorized, active only | 5, 6 |
| 404 identical for missing and hidden; 400 for bad coordinates | 4, 6 |
| Customer-only access | 6 (path prefix) |
| Isolation tests, domain tests, integration tests, Modulith verification | 3, 1-2, 4-6, 6 |
| Docs updates | 7 |

**Placeholder scan:** none. One instruction in Task 5 Step 5 tells the implementer to delete an unused import; it is stated explicitly.

**Type consistency:** `PublicLocation`, `PublicMenu`, `PublicProduct`, `PublicOptionGroup`, `PublicOption`, `Page`, `PageRequest`, `StorefrontSeed` method names, `CannotOrderReason`, `LocationAvailability` are used with the same names and signatures in every task that references them.

**Review Focus coverage:** 1 (Task 4 `locationWithNoOpeningHoursOnRecordIsListedAsOutsideOpeningHours`), 2 (Task 6 non-finite coordinates), 3 (Task 2 `customerExactlyOnTheRadiusCanOrder`), 4 (Tasks 3, 4, 6), 5 (Task 4 paging tests), 6 (Task 1 overnight tests), 7 (Task 5 `inactiveProductsAreHiddenAndAnEmptiedGroupIsOmitted`).
