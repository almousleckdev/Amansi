# Saved Addresses Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A signed-in customer can add, list, edit, delete and choose a default from their saved delivery addresses (GPS pin, label, landmark, optional note), with at most one default and at most 10 addresses even under concurrent requests.

**Architecture:** One aggregate, `Address`, in the `addressesgeo` module, persisted with plain JDBC on the application datasource into `addressesgeo.customer_address`. Ownership is enforced by putting the customer id in every repository signature and taking the caller only from the token. Create, edit, set-default and delete run in a transaction that first takes a per-customer advisory lock; a partial unique index is the database-level backstop for the single-default rule.

**Tech Stack:** Java 21, Spring Boot 4.1.1, Spring Modulith, PostgreSQL 18, Flyway, JdbcTemplate, JUnit 5, AssertJ, Testcontainers, MockMvc.

**Spec:** `docs/superpowers/specs/2026-09-25-addresses-design.md`

## Global Constraints

- **No comments in source files** (SQL and tests included). Names and structure carry the meaning.
- **Never edit an applied Flyway migration.** The new migration is `V36__customer_address.sql` (`V35` belongs to the storefront work, which this branch already contains). If a higher migration exists when you start, use the next free number and say so in your report.
- **Layering per module:** `interfaces -> application -> domain <- infrastructure`. The domain layer depends on nothing outside itself except `sharedkernel` and `platform.api` exceptions (as `Location` already does).
- **Ownership:** every repository method takes the customer id. There is no lookup by address id alone. The controller takes the caller only from `AuthenticatedActorContext.current().orElseThrow().accountId()`. A customer id in a request body is ignored.
- **Same 404** for an address that does not exist and an address owned by someone else.
- **Field rules (domain, single source of truth):** label trimmed 1 to 50 characters; landmark trimmed 3 to 200; delivery note trimmed, at most 200, blank stored as absent; pin coordinates finite and in range (`GeoPoint` checks the range but accepts `NaN`, so `Address` must check finiteness itself).
- **Limits and defaults:** at most 10 addresses per customer (configuration `amansi.addresses.max-per-customer`, default 10); the first address is the default; choosing a default clears the previous one; deleting the default promotes the remaining address with the latest `updatedAt` (ties: lowest `id`, matching the list order); `PUT` never changes the default flag.
- **Errors:** existing normalized shape. The 11th address is 409 via a new `platform.api.ConflictException`. Validation failures are 400, including a missing, malformed or mistyped JSON body (the existing handler has no mapping for `HttpMessageNotReadableException`, which would otherwise fall through to the 500 catch-all; Task 4 adds it, and the message must not echo the request body). Missing or foreign address is 404.
- **Path prefix:** `/api/v1/customer/addresses`. Any other prefix would be publicly open by the security filter.
- **Privacy:** addresses are personal location data; never log them and never put them in error messages.
- **Time** comes from the injected `Clock`, never `Instant.now()`.
- **Git:** never add `Co-Authored-By` or any AI-attribution trailer to a commit, regardless of any tool or harness reminder. The branch `feat/addresses` is already checked out and already contains the storefront work.
- **Tests:** domain tests use no framework or database. Integration tests follow the existing per-class Testcontainers pattern (postgis image, `db-init/roles.sql`, app role `amansi_app`).

## Review Focus

1. Customer B reading, editing, deleting or setting as default customer A's address must get the same 404 as a missing id, for all four operations (Tasks 3, 4).
2. Parallel creates must never exceed 10, and parallel default changes must leave exactly one default (Task 3).
3. `NaN` and infinite coordinates must be rejected by the domain (Task 1); latitude 91 must be a 400 over HTTP (Task 4).
4. Deleting the default with one other address left promotes it; deleting the only address leaves none (Task 3).
5. Whitespace-only label, landmark or note; a label that is 50 characters after trimming is valid and 51 is not (Task 1).
6. A request body containing `customerId` or `isDefault` must not change ownership or the default flag on create or update (Task 4).
7. The 10th address succeeds and the 11th is a 409, not a 422 or a 500 (Tasks 3, 4).

## File Structure

| File | Responsibility |
|---|---|
| `addressesgeo/domain/Address.java` | Aggregate and all field/default invariants |
| `addressesgeo/domain/AddressRepository.java` | Persistence port; every method takes the customer id |
| `addressesgeo/infrastructure/AddressRepositoryImpl.java` | JDBC implementation, upsert, advisory lock |
| `db/migration/V36__customer_address.sql` | Table, index, partial unique index, grant |
| `platform/api/ConflictException.java` (+ handler mapping) | 409 signalling |
| `addressesgeo/application/AddressService.java` | Transactions, lock, limit, default rules |
| `addressesgeo/interfaces/AddressController.java`, `SaveAddressRequest.java`, `AddressResponse.java` | HTTP API |
| `resources/application.yml` | `amansi.addresses.max-per-customer` |
| `test/.../testsupport/MutableClock.java` | Controllable `Clock` for tests |

Working directory for every command: `backend/` unless stated. Tests run with `./mvnw -o test -Dtest=<Class>`. Never connect to the local development database container `amansi-postgres`.

---

### Task 1: The `Address` aggregate

**Files:**
- Create: `backend/src/main/java/com/amansi/addressesgeo/domain/Address.java`
- Test: `backend/src/test/java/com/amansi/addressesgeo/domain/AddressTests.java`

**Interfaces:**
- Produces:
  - `Address.create(UUID customerId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote, boolean isDefault, Instant now): Address`
  - `Address.reconstitute(UUID id, UUID customerId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote, boolean isDefault, Instant createdAt, Instant updatedAt): Address`
  - `edit(String label, GeoPoint pin, String landmark, @Nullable String deliveryNote, Instant now)`, `markDefault(Instant now)`, `clearDefault()`
  - accessors `id()`, `customerId()`, `label()`, `pin()`, `landmark()`, `deliveryNote()` (nullable), `isDefault()`, `createdAt()`, `updatedAt()`
  - constants `MAX_LABEL_LENGTH = 50`, `MIN_LANDMARK_LENGTH = 3`, `MAX_LANDMARK_LENGTH = 200`, `MAX_DELIVERY_NOTE_LENGTH = 200`

- [ ] **Step 1: Write the failing test**

```java
package com.amansi.addressesgeo.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class AddressTests {

    private static final Instant NOW = Instant.parse("2026-09-25T12:00:00Z");
    private static final GeoPoint PIN = GeoPoint.of(12.6392, -8.0029);
    private static final UUID CUSTOMER = UUID.randomUUID();

    private static Address address(String label, String landmark, String note) {
        return Address.create(CUSTOMER, label, PIN, landmark, note, false, NOW);
    }

    @Test
    void createTrimsTextAndRecordsOwnerPinAndTimestamps() {
        var created = Address.create(CUSTOMER, "  Home  ", PIN, "  blue gate near Total station  ", "  call on arrival  ", true, NOW);

        assertThat(created.customerId()).isEqualTo(CUSTOMER);
        assertThat(created.label()).isEqualTo("Home");
        assertThat(created.landmark()).isEqualTo("blue gate near Total station");
        assertThat(created.deliveryNote()).isEqualTo("call on arrival");
        assertThat(created.pin()).isEqualTo(PIN);
        assertThat(created.isDefault()).isTrue();
        assertThat(created.createdAt()).isEqualTo(NOW);
        assertThat(created.updatedAt()).isEqualTo(NOW);
        assertThat(created.id()).isNotNull();
    }

    @Test
    void blankDeliveryNoteIsStoredAsAbsent() {
        assertThat(address("Home", "blue gate", "   ").deliveryNote()).isNull();
        assertThat(address("Home", "blue gate", null).deliveryNote()).isNull();
        assertThat(address("Home", "blue gate", "").deliveryNote()).isNull();
    }

    @Test
    void labelMustBeBetweenOneAndFiftyCharactersAfterTrimming() {
        assertThat(address("H", "blue gate", null).label()).isEqualTo("H");
        assertThat(address("x".repeat(50), "blue gate", null).label()).hasSize(50);
        assertThat(address("  " + "x".repeat(50) + "  ", "blue gate", null).label()).hasSize(50);
        assertThatThrownBy(() -> address("x".repeat(51), "blue gate", null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> address("", "blue gate", null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> address("   ", "blue gate", null)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void landmarkMustBeBetweenThreeAndTwoHundredCharactersAfterTrimming() {
        assertThat(address("Home", "abc", null).landmark()).isEqualTo("abc");
        assertThat(address("Home", "x".repeat(200), null).landmark()).hasSize(200);
        assertThatThrownBy(() -> address("Home", "ab", null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> address("Home", "  ab  ", null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> address("Home", "   ", null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> address("Home", "x".repeat(201), null)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void deliveryNoteMayBeAtMostTwoHundredCharacters() {
        assertThat(address("Home", "blue gate", "x".repeat(200)).deliveryNote()).hasSize(200);
        assertThatThrownBy(() -> address("Home", "blue gate", "x".repeat(201))).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void nonFiniteCoordinatesAreRejected() {
        assertThatThrownBy(() -> Address.create(CUSTOMER, "Home", GeoPoint.of(Double.NaN, -8.0), "blue gate", null, false, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> Address.create(CUSTOMER, "Home", GeoPoint.of(12.0, Double.NaN), "blue gate", null, false, NOW))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void editReplacesTheDetailsKeepsOwnerAndDefaultAndBumpsUpdatedAt() {
        var created = Address.create(CUSTOMER, "Home", PIN, "blue gate", "note", true, NOW);
        var later = NOW.plus(Duration.ofHours(1));

        created.edit("Work", GeoPoint.of(12.65, -8.01), "green door", null, later);

        assertThat(created.label()).isEqualTo("Work");
        assertThat(created.pin()).isEqualTo(GeoPoint.of(12.65, -8.01));
        assertThat(created.landmark()).isEqualTo("green door");
        assertThat(created.deliveryNote()).isNull();
        assertThat(created.customerId()).isEqualTo(CUSTOMER);
        assertThat(created.isDefault()).isTrue();
        assertThat(created.createdAt()).isEqualTo(NOW);
        assertThat(created.updatedAt()).isEqualTo(later);
    }

    @Test
    void editAppliesTheSameFieldRules() {
        var created = address("Home", "blue gate", null);

        assertThatThrownBy(() -> created.edit("", PIN, "blue gate", null, NOW)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> created.edit("Home", PIN, "ab", null, NOW)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> created.edit("Home", GeoPoint.of(Double.POSITIVE_INFINITY, 0), "blue gate", null, NOW))
            .isInstanceOf(IllegalArgumentException.class);
        assertThat(created.label()).isEqualTo("Home");
    }

    @Test
    void markDefaultSetsTheFlagAndBumpsUpdatedAtAndClearDefaultOnlyClearsTheFlag() {
        var created = address("Home", "blue gate", null);
        var later = NOW.plus(Duration.ofMinutes(5));

        created.markDefault(later);
        assertThat(created.isDefault()).isTrue();
        assertThat(created.updatedAt()).isEqualTo(later);

        created.clearDefault();
        assertThat(created.isDefault()).isFalse();
        assertThat(created.updatedAt()).isEqualTo(later);
    }

    @Test
    void reconstituteRestoresEveryFieldWithoutValidatingAgainstNow() {
        var id = UUID.randomUUID();
        var restored = Address.reconstitute(id, CUSTOMER, "Home", PIN, "blue gate", "note", true, NOW, NOW.plusSeconds(60));

        assertThat(restored.id()).isEqualTo(id);
        assertThat(restored.isDefault()).isTrue();
        assertThat(restored.createdAt()).isEqualTo(NOW);
        assertThat(restored.updatedAt()).isEqualTo(NOW.plusSeconds(60));
    }
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `./mvnw -o test -Dtest=AddressTests`
Expected: compilation FAIL, `Address` does not exist.

- [ ] **Step 3: Write the minimal implementation**

```java
package com.amansi.addressesgeo.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public class Address {

    public static final int MAX_LABEL_LENGTH = 50;
    public static final int MIN_LANDMARK_LENGTH = 3;
    public static final int MAX_LANDMARK_LENGTH = 200;
    public static final int MAX_DELIVERY_NOTE_LENGTH = 200;

    private final UUID id;
    private final UUID customerId;
    private String label;
    private GeoPoint pin;
    private String landmark;
    private @Nullable String deliveryNote;
    private boolean isDefault;
    private final Instant createdAt;
    private Instant updatedAt;

    private Address(
            UUID id, UUID customerId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote,
            boolean isDefault, Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.customerId = customerId;
        this.label = label;
        this.pin = pin;
        this.landmark = landmark;
        this.deliveryNote = deliveryNote;
        this.isDefault = isDefault;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static Address create(
            UUID customerId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote,
            boolean isDefault, Instant now) {
        return new Address(
            UUID.randomUUID(), customerId, requireLabel(label), requireFinite(pin), requireLandmark(landmark),
            normalizeNote(deliveryNote), isDefault, now, now);
    }

    public static Address reconstitute(
            UUID id, UUID customerId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote,
            boolean isDefault, Instant createdAt, Instant updatedAt) {
        return new Address(id, customerId, label, pin, landmark, deliveryNote, isDefault, createdAt, updatedAt);
    }

    public void edit(String label, GeoPoint pin, String landmark, @Nullable String deliveryNote, Instant now) {
        var checkedLabel = requireLabel(label);
        var checkedPin = requireFinite(pin);
        var checkedLandmark = requireLandmark(landmark);
        var checkedNote = normalizeNote(deliveryNote);
        this.label = checkedLabel;
        this.pin = checkedPin;
        this.landmark = checkedLandmark;
        this.deliveryNote = checkedNote;
        this.updatedAt = now;
    }

    public void markDefault(Instant now) {
        this.isDefault = true;
        this.updatedAt = now;
    }

    public void clearDefault() {
        this.isDefault = false;
    }

    public UUID id() {
        return id;
    }

    public UUID customerId() {
        return customerId;
    }

    public String label() {
        return label;
    }

    public GeoPoint pin() {
        return pin;
    }

    public String landmark() {
        return landmark;
    }

    public @Nullable String deliveryNote() {
        return deliveryNote;
    }

    public boolean isDefault() {
        return isDefault;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public Instant updatedAt() {
        return updatedAt;
    }

    private static String requireLabel(String label) {
        var trimmed = label.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_LABEL_LENGTH) {
            throw new IllegalArgumentException("label must be 1 to " + MAX_LABEL_LENGTH + " characters");
        }
        return trimmed;
    }

    private static GeoPoint requireFinite(GeoPoint pin) {
        if (!Double.isFinite(pin.latitude()) || !Double.isFinite(pin.longitude())) {
            throw new IllegalArgumentException("pin coordinates must be finite numbers");
        }
        return pin;
    }

    private static String requireLandmark(String landmark) {
        var trimmed = landmark.trim();
        if (trimmed.length() < MIN_LANDMARK_LENGTH || trimmed.length() > MAX_LANDMARK_LENGTH) {
            throw new IllegalArgumentException(
                "landmark must be " + MIN_LANDMARK_LENGTH + " to " + MAX_LANDMARK_LENGTH + " characters");
        }
        return trimmed;
    }

    private static @Nullable String normalizeNote(@Nullable String deliveryNote) {
        if (deliveryNote == null) {
            return null;
        }
        var trimmed = deliveryNote.trim();
        if (trimmed.isEmpty()) {
            return null;
        }
        if (trimmed.length() > MAX_DELIVERY_NOTE_LENGTH) {
            throw new IllegalArgumentException("delivery note must be at most " + MAX_DELIVERY_NOTE_LENGTH + " characters");
        }
        return trimmed;
    }
}
```

- [ ] **Step 4: Run the test to verify it passes**

Run: `./mvnw -o test -Dtest=AddressTests`
Expected: PASS (10 tests).

- [ ] **Step 5: Commit**

```bash
git add src/main/java/com/amansi/addressesgeo src/test/java/com/amansi/addressesgeo
git commit -m "feat: address aggregate with label, pin, landmark and note rules"
```

---

### Task 2: Migration, repository port and JDBC implementation

**Files:**
- Create: `backend/src/main/resources/db/migration/V36__customer_address.sql`
- Create: `backend/src/main/java/com/amansi/addressesgeo/domain/AddressRepository.java`
- Create: `backend/src/main/java/com/amansi/addressesgeo/infrastructure/AddressRepositoryImpl.java`
- Test: `backend/src/test/java/com/amansi/addressesgeo/infrastructure/AddressRepositoryIntegrationTests.java`

**Interfaces:**
- Consumes: `Address` from Task 1.
- Produces `AddressRepository`:
  - `Optional<Address> findByIdAndCustomerId(UUID addressId, UUID customerId)`
  - `List<Address> findByCustomerId(UUID customerId)` ordered default first, then `updatedAt` descending, then `id` ascending
  - `int countByCustomerId(UUID customerId)`
  - `void save(Address address)` (insert, or update of the mutable fields when the id exists; never changes `customer_id`)
  - `void delete(UUID addressId, UUID customerId)`
  - `void lockAddressesOf(UUID customerId)` (transaction-scoped advisory lock; must be called inside a transaction)

- [ ] **Step 1: Write the failing test**

```java
package com.amansi.addressesgeo.infrastructure;

import com.amansi.addressesgeo.domain.Address;
import com.amansi.addressesgeo.domain.AddressRepository;
import com.amansi.sharedkernel.GeoPoint;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class AddressRepositoryIntegrationTests {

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

    private static final GeoPoint PIN = GeoPoint.of(12.6392, -8.0029);
    private static final Instant NOON = Instant.parse("2026-09-25T12:00:00Z");

    @Autowired
    AddressRepository repository;

    private Address address(UUID customer, String label, boolean isDefault, Instant at) {
        return Address.create(customer, label, PIN, "blue gate near Total station", "call on arrival", isDefault, at);
    }

    @Test
    void savedAddressRoundTripsEveryField() {
        var customer = UUID.randomUUID();
        var saved = address(customer, "Home", true, NOON);
        repository.save(saved);

        var loaded = repository.findByIdAndCustomerId(saved.id(), customer).orElseThrow();

        assertThat(loaded.id()).isEqualTo(saved.id());
        assertThat(loaded.customerId()).isEqualTo(customer);
        assertThat(loaded.label()).isEqualTo("Home");
        assertThat(loaded.pin()).isEqualTo(PIN);
        assertThat(loaded.landmark()).isEqualTo("blue gate near Total station");
        assertThat(loaded.deliveryNote()).isEqualTo("call on arrival");
        assertThat(loaded.isDefault()).isTrue();
        assertThat(loaded.createdAt()).isEqualTo(NOON);
        assertThat(loaded.updatedAt()).isEqualTo(NOON);
    }

    @Test
    void anAbsentDeliveryNoteRoundTripsAsNull() {
        var customer = UUID.randomUUID();
        var saved = Address.create(customer, "Home", PIN, "blue gate", null, false, NOON);
        repository.save(saved);

        assertThat(repository.findByIdAndCustomerId(saved.id(), customer).orElseThrow().deliveryNote()).isNull();
    }

    @Test
    void savingAgainUpdatesTheMutableFieldsOnly() {
        var customer = UUID.randomUUID();
        var saved = address(customer, "Home", true, NOON);
        repository.save(saved);

        saved.edit("Work", GeoPoint.of(12.7, -8.1), "green door", null, NOON.plusSeconds(60));
        repository.save(saved);

        var loaded = repository.findByIdAndCustomerId(saved.id(), customer).orElseThrow();
        assertThat(loaded.label()).isEqualTo("Work");
        assertThat(loaded.pin()).isEqualTo(GeoPoint.of(12.7, -8.1));
        assertThat(loaded.landmark()).isEqualTo("green door");
        assertThat(loaded.deliveryNote()).isNull();
        assertThat(loaded.isDefault()).isTrue();
        assertThat(loaded.createdAt()).isEqualTo(NOON);
        assertThat(loaded.updatedAt()).isEqualTo(NOON.plusSeconds(60));
        assertThat(repository.countByCustomerId(customer)).isEqualTo(1);
    }

    @Test
    void anotherCustomerCannotFindDeleteOrCountTheAddress() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var saved = address(owner, "Home", true, NOON);
        repository.save(saved);

        assertThat(repository.findByIdAndCustomerId(saved.id(), stranger)).isEmpty();
        assertThat(repository.findByCustomerId(stranger)).isEmpty();
        assertThat(repository.countByCustomerId(stranger)).isZero();

        repository.delete(saved.id(), stranger);

        assertThat(repository.findByIdAndCustomerId(saved.id(), owner)).isPresent();
    }

    @Test
    void listIsDefaultFirstThenMostRecentlyUpdatedThenId() {
        var customer = UUID.randomUUID();
        var oldest = address(customer, "Oldest", false, NOON);
        var newest = address(customer, "Newest", false, NOON.plusSeconds(120));
        var middle = address(customer, "Middle", false, NOON.plusSeconds(60));
        var home = address(customer, "Home", true, NOON.minusSeconds(600));
        repository.save(oldest);
        repository.save(newest);
        repository.save(middle);
        repository.save(home);

        var labels = repository.findByCustomerId(customer).stream().map(Address::label).toList();

        assertThat(labels).containsExactly("Home", "Newest", "Middle", "Oldest");
    }

    @Test
    void deleteRemovesTheAddress() {
        var customer = UUID.randomUUID();
        var saved = address(customer, "Home", true, NOON);
        repository.save(saved);

        repository.delete(saved.id(), customer);

        assertThat(repository.findByIdAndCustomerId(saved.id(), customer)).isEmpty();
        assertThat(repository.countByCustomerId(customer)).isZero();
    }

    @Test
    void theDatabaseRejectsASecondDefaultForTheSameCustomer() {
        var customer = UUID.randomUUID();
        repository.save(address(customer, "Home", true, NOON));

        assertThatThrownBy(() -> repository.save(address(customer, "Work", true, NOON)))
            .isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    void twoCustomersMayEachHaveADefault() {
        repository.save(address(UUID.randomUUID(), "Home", true, NOON));
        repository.save(address(UUID.randomUUID(), "Home", true, NOON));
    }
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `./mvnw -o test -Dtest=AddressRepositoryIntegrationTests`
Expected: compilation FAIL, `AddressRepository` does not exist.

- [ ] **Step 3: Write the migration**

`V36__customer_address.sql`:
```sql
create table addressesgeo.customer_address (
    id uuid primary key,
    customer_id uuid not null,
    label text not null,
    latitude double precision not null,
    longitude double precision not null,
    landmark text not null,
    delivery_note text,
    is_default boolean not null,
    created_at timestamptz not null,
    updated_at timestamptz not null
);

create index customer_address_customer_id_idx on addressesgeo.customer_address (customer_id);

create unique index customer_address_one_default_idx
    on addressesgeo.customer_address (customer_id)
    where is_default;

grant select, insert, update, delete on addressesgeo.customer_address to amansi_app;
```

- [ ] **Step 4: Write the port and the JDBC implementation**

`AddressRepository.java`:
```java
package com.amansi.addressesgeo.domain;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface AddressRepository {

    Optional<Address> findByIdAndCustomerId(UUID addressId, UUID customerId);

    List<Address> findByCustomerId(UUID customerId);

    int countByCustomerId(UUID customerId);

    void save(Address address);

    void delete(UUID addressId, UUID customerId);

    void lockAddressesOf(UUID customerId);
}
```

`AddressRepositoryImpl.java`:
```java
package com.amansi.addressesgeo.infrastructure;

import com.amansi.addressesgeo.domain.Address;
import com.amansi.addressesgeo.domain.AddressRepository;
import com.amansi.sharedkernel.GeoPoint;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class AddressRepositoryImpl implements AddressRepository {

    private static final String COLUMNS = """
        id, customer_id, label, latitude, longitude, landmark, delivery_note, is_default, created_at, updated_at
        """;

    private static final RowMapper<Address> ROW_MAPPER = (rs, rowNum) -> Address.reconstitute(
        (UUID) rs.getObject("id"),
        (UUID) rs.getObject("customer_id"),
        rs.getString("label"),
        GeoPoint.of(rs.getDouble("latitude"), rs.getDouble("longitude")),
        rs.getString("landmark"),
        rs.getString("delivery_note"),
        rs.getBoolean("is_default"),
        rs.getTimestamp("created_at").toInstant(),
        rs.getTimestamp("updated_at").toInstant());

    private final JdbcTemplate jdbc;

    AddressRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Optional<Address> findByIdAndCustomerId(UUID addressId, UUID customerId) {
        return jdbc.query(
                "select " + COLUMNS + " from addressesgeo.customer_address where id = ? and customer_id = ?",
                ROW_MAPPER, addressId, customerId)
            .stream().findFirst();
    }

    @Override
    public List<Address> findByCustomerId(UUID customerId) {
        return jdbc.query(
            "select " + COLUMNS + " from addressesgeo.customer_address where customer_id = ? "
                + "order by is_default desc, updated_at desc, id",
            ROW_MAPPER, customerId);
    }

    @Override
    public int countByCustomerId(UUID customerId) {
        var count = jdbc.queryForObject(
            "select count(*) from addressesgeo.customer_address where customer_id = ?", Integer.class, customerId);
        return count == null ? 0 : count;
    }

    @Override
    public void save(Address address) {
        jdbc.update("""
            insert into addressesgeo.customer_address
                (id, customer_id, label, latitude, longitude, landmark, delivery_note, is_default, created_at, updated_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict (id) do update set
                label = excluded.label,
                latitude = excluded.latitude,
                longitude = excluded.longitude,
                landmark = excluded.landmark,
                delivery_note = excluded.delivery_note,
                is_default = excluded.is_default,
                updated_at = excluded.updated_at
            """,
            address.id(), address.customerId(), address.label(), address.pin().latitude(), address.pin().longitude(),
            address.landmark(), address.deliveryNote(), address.isDefault(),
            Timestamp.from(address.createdAt()), Timestamp.from(address.updatedAt()));
    }

    @Override
    public void delete(UUID addressId, UUID customerId) {
        jdbc.update("delete from addressesgeo.customer_address where id = ? and customer_id = ?", addressId, customerId);
    }

    @Override
    public void lockAddressesOf(UUID customerId) {
        jdbc.query(
            "select pg_advisory_xact_lock(hashtextextended(?, 0))",
            (RowCallbackHandler) rs -> { },
            customerId.toString());
    }
}
```

- [ ] **Step 5: Run the tests to verify they pass, and confirm existing migration tests still pass**

Run: `./mvnw -o test -Dtest='AddressRepositoryIntegrationTests,ModuleSchemaMigrationTests,ModularityTests'`
Expected: PASS.

- [ ] **Step 6: Commit**

```bash
git add src/main/resources/db/migration/V36__customer_address.sql src/main/java/com/amansi/addressesgeo src/test/java/com/amansi/addressesgeo
git commit -m "feat: customer address table with a single-default guarantee and JDBC repository"
```

---

### Task 3: `AddressService`, `ConflictException` and concurrency

**Files:**
- Create: `backend/src/main/java/com/amansi/platform/api/ConflictException.java`
- Create: `backend/src/main/java/com/amansi/addressesgeo/application/AddressService.java`
- Modify: `backend/src/main/resources/application.yml` (add `amansi.addresses.max-per-customer`)
- Create: `backend/src/test/java/com/amansi/testsupport/MutableClock.java`
- Test: `backend/src/test/java/com/amansi/addressesgeo/application/AddressServiceIntegrationTests.java`

**Interfaces:**
- Consumes: `Address`, `AddressRepository` from Tasks 1 and 2; `ResourceNotFoundException` (existing).
- Produces:
  - `AddressService.create(UUID customerId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote): Address` (throws `ConflictException` at the limit)
  - `AddressService.list(UUID customerId): List<Address>`
  - `AddressService.get(UUID customerId, UUID addressId): Address` (throws `ResourceNotFoundException`)
  - `AddressService.update(UUID customerId, UUID addressId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote): Address`
  - `AddressService.makeDefault(UUID customerId, UUID addressId): Address`
  - `AddressService.delete(UUID customerId, UUID addressId): void`
  - `ConflictException(String message)` in `com.amansi.platform.api`
  - `MutableClock(Instant start)` with `advance(Duration)` (test support)

- [ ] **Step 1: Write the test clock and the failing service test**

`MutableClock.java`:
```java
package com.amansi.testsupport;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZoneOffset;

public class MutableClock extends Clock {

    private volatile Instant now;

    public MutableClock(Instant start) {
        this.now = start;
    }

    public void advance(Duration duration) {
        this.now = now.plus(duration);
    }

    @Override
    public ZoneId getZone() {
        return ZoneOffset.UTC;
    }

    @Override
    public Clock withZone(ZoneId zone) {
        return this;
    }

    @Override
    public Instant instant() {
        return now;
    }
}
```

`AddressServiceIntegrationTests.java`:
```java
package com.amansi.addressesgeo.application;

import com.amansi.addressesgeo.domain.Address;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.testsupport.MutableClock;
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

import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class AddressServiceIntegrationTests {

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
    static class ControllableClock {

        @Bean
        @Primary
        MutableClock mutableClock() {
            return new MutableClock(Instant.parse("2026-09-25T12:00:00Z"));
        }
    }

    private static final GeoPoint PIN = GeoPoint.of(12.6392, -8.0029);
    private static final String LANDMARK = "blue gate near Total station";

    @Autowired
    AddressService service;

    @Autowired
    MutableClock clock;

    private Address add(UUID customer, String label) {
        clock.advance(Duration.ofSeconds(1));
        return service.create(customer, label, PIN, LANDMARK, null);
    }

    private static List<String> labels(List<Address> addresses) {
        return addresses.stream().map(Address::label).toList();
    }

    @Test
    void theFirstAddressIsTheDefaultAndLaterOnesAreNot() {
        var customer = UUID.randomUUID();

        var first = add(customer, "Home");
        var second = add(customer, "Work");

        assertThat(first.isDefault()).isTrue();
        assertThat(second.isDefault()).isFalse();
    }

    @Test
    void makingAnAddressTheDefaultClearsThePreviousDefault() {
        var customer = UUID.randomUUID();
        var home = add(customer, "Home");
        var work = add(customer, "Work");

        var result = service.makeDefault(customer, work.id());

        assertThat(result.isDefault()).isTrue();
        var stored = service.list(customer);
        assertThat(stored).filteredOn(Address::isDefault).extracting(Address::id).containsExactly(work.id());
        assertThat(service.get(customer, home.id()).isDefault()).isFalse();
    }

    @Test
    void listIsDefaultFirstThenMostRecentlyUpdated() {
        var customer = UUID.randomUUID();
        add(customer, "Home");
        add(customer, "Work");
        add(customer, "Gym");

        assertThat(labels(service.list(customer))).containsExactly("Home", "Gym", "Work");
    }

    @Test
    void updateReplacesTheDetailsAndNeverChangesTheDefaultFlag() {
        var customer = UUID.randomUUID();
        var home = add(customer, "Home");
        var work = add(customer, "Work");
        clock.advance(Duration.ofMinutes(1));

        var edited = service.update(customer, work.id(), "Office", GeoPoint.of(12.7, -8.1), "green door", "ring twice");

        assertThat(edited.label()).isEqualTo("Office");
        assertThat(edited.pin()).isEqualTo(GeoPoint.of(12.7, -8.1));
        assertThat(edited.landmark()).isEqualTo("green door");
        assertThat(edited.deliveryNote()).isEqualTo("ring twice");
        assertThat(edited.isDefault()).isFalse();
        assertThat(service.get(customer, home.id()).isDefault()).isTrue();
    }

    @Test
    void updateRejectsInvalidFieldsAndLeavesTheAddressUnchanged() {
        var customer = UUID.randomUUID();
        var home = add(customer, "Home");

        assertThatThrownBy(() -> service.update(customer, home.id(), "", PIN, LANDMARK, null))
            .isInstanceOf(IllegalArgumentException.class);

        assertThat(service.get(customer, home.id()).label()).isEqualTo("Home");
    }

    @Test
    void deletingTheDefaultPromotesTheMostRecentlyUpdatedRemainingAddress() {
        var customer = UUID.randomUUID();
        var home = add(customer, "Home");
        var work = add(customer, "Work");
        var gym = add(customer, "Gym");

        service.delete(customer, home.id());

        assertThat(service.get(customer, gym.id()).isDefault()).isTrue();
        assertThat(service.get(customer, work.id()).isDefault()).isFalse();
        assertThat(service.list(customer)).filteredOn(Address::isDefault).hasSize(1);
    }

    @Test
    void deletingAnAddressThatIsNotTheDefaultKeepsTheDefault() {
        var customer = UUID.randomUUID();
        var home = add(customer, "Home");
        var work = add(customer, "Work");

        service.delete(customer, work.id());

        assertThat(service.get(customer, home.id()).isDefault()).isTrue();
        assertThat(service.list(customer)).hasSize(1);
    }

    @Test
    void deletingTheOnlyAddressLeavesNoDefault() {
        var customer = UUID.randomUUID();
        var home = add(customer, "Home");

        service.delete(customer, home.id());

        assertThat(service.list(customer)).isEmpty();
    }

    @Test
    void afterDeletingEveryAddressTheNextOneBecomesTheDefault() {
        var customer = UUID.randomUUID();
        var home = add(customer, "Home");
        service.delete(customer, home.id());

        var fresh = add(customer, "Work");

        assertThat(fresh.isDefault()).isTrue();
    }

    @Test
    void theTenthAddressSucceedsAndTheEleventhIsAConflict() {
        var customer = UUID.randomUUID();
        for (int i = 1; i <= 10; i++) {
            add(customer, "Place " + i);
        }

        assertThatThrownBy(() -> add(customer, "Place 11")).isInstanceOf(ConflictException.class);
        assertThat(service.list(customer)).hasSize(10);
    }

    @Test
    void deletingAnAddressFreesASlotUnderTheLimit() {
        var customer = UUID.randomUUID();
        var first = add(customer, "Place 1");
        for (int i = 2; i <= 10; i++) {
            add(customer, "Place " + i);
        }

        service.delete(customer, first.id());

        add(customer, "Place 11");
        assertThat(service.list(customer)).hasSize(10);
    }

    @Test
    void anotherCustomerCannotGetUpdateMakeDefaultOrDeleteAnAddress() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var home = add(owner, "Home");
        var work = add(owner, "Work");

        assertThatThrownBy(() -> service.get(stranger, home.id())).isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> service.update(stranger, home.id(), "Mine", PIN, LANDMARK, null))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> service.makeDefault(stranger, work.id())).isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> service.delete(stranger, home.id())).isInstanceOf(ResourceNotFoundException.class);

        assertThat(service.list(stranger)).isEmpty();
        assertThat(labels(service.list(owner))).containsExactly("Home", "Work");
        assertThat(service.get(owner, home.id()).label()).isEqualTo("Home");
        assertThat(service.get(owner, home.id()).isDefault()).isTrue();
    }

    @Test
    void aMissingAddressIsTheSameNotFoundAsAForeignOne() {
        var customer = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var foreign = add(stranger, "Elsewhere");

        Throwable missing = catchThrowableOf(() -> service.get(customer, UUID.randomUUID()));
        Throwable notMine = catchThrowableOf(() -> service.get(customer, foreign.id()));

        assertThat(missing).isInstanceOf(ResourceNotFoundException.class);
        assertThat(notMine).isInstanceOf(ResourceNotFoundException.class);
        assertThat(notMine.getMessage()).isEqualTo(missing.getMessage());
    }

    private static Throwable catchThrowableOf(Runnable action) {
        try {
            action.run();
        } catch (RuntimeException e) {
            return e;
        }
        throw new AssertionError("expected an exception");
    }

    @Test
    void parallelCreatesNeverExceedTheLimitAndLeaveExactlyOneDefault() throws Exception {
        var customer = UUID.randomUUID();
        var pool = Executors.newFixedThreadPool(12);
        var start = new CountDownLatch(1);
        var futures = new ArrayList<Future<Boolean>>();
        for (int i = 0; i < 12; i++) {
            var label = "Place " + i;
            futures.add(pool.submit(() -> {
                start.await();
                try {
                    service.create(customer, label, PIN, LANDMARK, null);
                    return true;
                } catch (ConflictException e) {
                    return false;
                }
            }));
        }
        start.countDown();

        long created = 0;
        for (var future : futures) {
            if (future.get(60, TimeUnit.SECONDS)) {
                created++;
            }
        }
        pool.shutdown();

        assertThat(created).isEqualTo(10);
        var stored = service.list(customer);
        assertThat(stored).hasSize(10);
        assertThat(stored).filteredOn(Address::isDefault).hasSize(1);
    }

    @Test
    void parallelDefaultChangesLeaveExactlyOneDefault() throws Exception {
        var customer = UUID.randomUUID();
        var ids = new ArrayList<UUID>();
        for (int i = 0; i < 6; i++) {
            ids.add(add(customer, "Place " + i).id());
        }
        var pool = Executors.newFixedThreadPool(6);
        var start = new CountDownLatch(1);
        var futures = new ArrayList<Future<?>>();
        for (var id : ids) {
            futures.add(pool.submit(() -> {
                start.await();
                service.makeDefault(customer, id);
                return null;
            }));
        }
        start.countDown();
        for (var future : futures) {
            future.get(60, TimeUnit.SECONDS);
        }
        pool.shutdown();

        assertThat(service.list(customer)).filteredOn(Address::isDefault).hasSize(1);
    }
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `./mvnw -o test -Dtest=AddressServiceIntegrationTests`
Expected: compilation FAIL, `AddressService` and `ConflictException` do not exist.

- [ ] **Step 3: Write `ConflictException`, the config value and the service**

`ConflictException.java`:
```java
package com.amansi.platform.api;

public class ConflictException extends RuntimeException {

    public ConflictException(String message) {
        super(message);
    }
}
```

In `backend/src/main/resources/application.yml`, inside the top-level `amansi:` block, after the `cloudinary:` entry, add:
```yaml
  addresses:
    max-per-customer: 10
```

`AddressService.java`:
```java
package com.amansi.addressesgeo.application;

import com.amansi.addressesgeo.domain.Address;
import com.amansi.addressesgeo.domain.AddressRepository;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;

@Service
public class AddressService {

    private final AddressRepository repository;
    private final Clock clock;
    private final int maxPerCustomer;

    public AddressService(
            AddressRepository repository, Clock clock,
            @Value("${amansi.addresses.max-per-customer:10}") int maxPerCustomer) {
        this.repository = repository;
        this.clock = clock;
        this.maxPerCustomer = maxPerCustomer;
    }

    @Transactional
    public Address create(UUID customerId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote) {
        repository.lockAddressesOf(customerId);
        var existing = repository.countByCustomerId(customerId);
        if (existing >= maxPerCustomer) {
            throw new ConflictException("a customer may save at most " + maxPerCustomer + " addresses");
        }
        var address = Address.create(customerId, label, pin, landmark, deliveryNote, existing == 0, clock.instant());
        repository.save(address);
        return address;
    }

    @Transactional(readOnly = true)
    public List<Address> list(UUID customerId) {
        return repository.findByCustomerId(customerId);
    }

    @Transactional(readOnly = true)
    public Address get(UUID customerId, UUID addressId) {
        return repository.findByIdAndCustomerId(addressId, customerId).orElseThrow(AddressService::notFound);
    }

    @Transactional
    public Address update(
            UUID customerId, UUID addressId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote) {
        repository.lockAddressesOf(customerId);
        var address = repository.findByIdAndCustomerId(addressId, customerId).orElseThrow(AddressService::notFound);
        address.edit(label, pin, landmark, deliveryNote, clock.instant());
        repository.save(address);
        return address;
    }

    @Transactional
    public Address makeDefault(UUID customerId, UUID addressId) {
        repository.lockAddressesOf(customerId);
        var addresses = repository.findByCustomerId(customerId);
        var target = addresses.stream()
            .filter(address -> address.id().equals(addressId))
            .findFirst()
            .orElseThrow(AddressService::notFound);
        addresses.stream()
            .filter(address -> address.isDefault() && !address.id().equals(addressId))
            .forEach(previous -> {
                previous.clearDefault();
                repository.save(previous);
            });
        target.markDefault(clock.instant());
        repository.save(target);
        return target;
    }

    @Transactional
    public void delete(UUID customerId, UUID addressId) {
        repository.lockAddressesOf(customerId);
        var addresses = repository.findByCustomerId(customerId);
        var target = addresses.stream()
            .filter(address -> address.id().equals(addressId))
            .findFirst()
            .orElseThrow(AddressService::notFound);
        repository.delete(target.id(), customerId);
        if (target.isDefault()) {
            addresses.stream()
                .filter(address -> !address.id().equals(addressId))
                .min(Comparator.comparing(Address::updatedAt, Comparator.reverseOrder()).thenComparing(Address::id))
                .ifPresent(next -> {
                    next.markDefault(clock.instant());
                    repository.save(next);
                });
        }
    }

    private static ResourceNotFoundException notFound() {
        return new ResourceNotFoundException("address not found");
    }
}
```

- [ ] **Step 4: Run the tests to verify they pass**

Run: `./mvnw -o test -Dtest='AddressServiceIntegrationTests,AddressRepositoryIntegrationTests,ModularityTests'`
Expected: PASS. The two parallel tests must pass on repeated runs; run the class three times before committing: `for i in 1 2 3; do ./mvnw -o test -Dtest=AddressServiceIntegrationTests || break; done`.

- [ ] **Step 5: Commit**

```bash
git add src/main src/test
git commit -m "feat: address service with per-customer locking, default rules and a limit of ten"
```

---

### Task 4: The HTTP API and the 409 mapping

**Files:**
- Modify: `backend/src/main/java/com/amansi/platform/api/GlobalExceptionHandler.java` (add the `ConflictException` handler and a handler mapping an unreadable request body to 400)
- Create: `backend/src/main/java/com/amansi/addressesgeo/interfaces/SaveAddressRequest.java`
- Create: `backend/src/main/java/com/amansi/addressesgeo/interfaces/AddressResponse.java`
- Create: `backend/src/main/java/com/amansi/addressesgeo/interfaces/AddressController.java`
- Test: `backend/src/test/java/com/amansi/addressesgeo/interfaces/AddressControllerIntegrationTests.java`

**Interfaces:**
- Consumes: `AddressService` from Task 3; `AuthenticatedActorContext` (existing, `com.amansi.identityinfrastructure.infrastructure`).
- Produces: `GET/POST /api/v1/customer/addresses`, `GET/PUT/DELETE /api/v1/customer/addresses/{addressId}`, `POST /api/v1/customer/addresses/{addressId}/default`.

- [ ] **Step 1: Write the failing test**

```java
package com.amansi.addressesgeo.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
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

import java.time.Duration;
import java.util.UUID;
import java.util.regex.Pattern;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@Testcontainers
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class AddressControllerIntegrationTests {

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

    private static final String BASE = "/api/v1/customer/addresses";
    private static final Pattern ID = Pattern.compile("\"id\"\\s*:\\s*\"([0-9a-f-]{36})\"");

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    String customerToken;
    String otherCustomerToken;

    private String tokenFor(ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(UUID.randomUUID(), type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @BeforeEach
    void tokens() {
        customerToken = tokenFor(ActorType.CUSTOMER);
        otherCustomerToken = tokenFor(ActorType.CUSTOMER);
    }

    private static String body(String label, String latitude, String longitude, String landmark, String note) {
        return """
            {"label":"%s","latitude":%s,"longitude":%s,"landmark":"%s"%s}
            """.formatted(label, latitude, longitude, landmark, note == null ? "" : ",\"deliveryNote\":\"" + note + "\"");
    }

    private static String valid(String label) {
        return body(label, "12.6392", "-8.0029", "blue gate near Total station", null);
    }

    private String create(String token, String json) throws Exception {
        MvcResult result = mockMvc.perform(post(BASE).header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON).content(json))
            .andExpect(status().isCreated())
            .andReturn();
        var matcher = ID.matcher(result.getResponse().getContentAsString());
        assertThat(matcher.find()).isTrue();
        return matcher.group(1);
    }

    @Test
    void everyEndpointRequiresACustomerToken() throws Exception {
        var vendorToken = tokenFor(ActorType.VENDOR_STAFF);
        var id = UUID.randomUUID();

        mockMvc.perform(get(BASE)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(BASE).header("Authorization", vendorToken)).andExpect(status().isUnauthorized());
        mockMvc.perform(post(BASE).contentType(MediaType.APPLICATION_JSON).content(valid("Home")))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(get(BASE + "/" + id)).andExpect(status().isUnauthorized());
        mockMvc.perform(put(BASE + "/" + id).contentType(MediaType.APPLICATION_JSON).content(valid("Home")))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(post(BASE + "/" + id + "/default")).andExpect(status().isUnauthorized());
        mockMvc.perform(delete(BASE + "/" + id)).andExpect(status().isUnauthorized());
    }

    @Test
    void createReturns201WithTheAddressAndMakesTheFirstOneTheDefault() throws Exception {
        mockMvc.perform(post(BASE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(body("Home", "12.6392", "-8.0029", "blue gate near Total station", "call on arrival")))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.label").value("Home"))
            .andExpect(jsonPath("$.latitude").value(12.6392))
            .andExpect(jsonPath("$.longitude").value(-8.0029))
            .andExpect(jsonPath("$.landmark").value("blue gate near Total station"))
            .andExpect(jsonPath("$.deliveryNote").value("call on arrival"))
            .andExpect(jsonPath("$.isDefault").value(true))
            .andExpect(jsonPath("$.createdAt").exists())
            .andExpect(jsonPath("$.updatedAt").exists())
            .andExpect(jsonPath("$.customerId").doesNotExist());
    }

    @Test
    void listIsDefaultFirstThenMostRecentlyUpdated() throws Exception {
        create(customerToken, valid("Home"));
        create(customerToken, valid("Work"));
        create(customerToken, valid("Gym"));

        mockMvc.perform(get(BASE).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.length()").value(3))
            .andExpect(jsonPath("$[0].label").value("Home"))
            .andExpect(jsonPath("$[0].isDefault").value(true))
            .andExpect(jsonPath("$[1].label").value("Gym"))
            .andExpect(jsonPath("$[2].label").value("Work"));
    }

    @Test
    void getReturnsTheAddress() throws Exception {
        var id = create(customerToken, valid("Home"));

        mockMvc.perform(get(BASE + "/" + id).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.id").value(id))
            .andExpect(jsonPath("$.label").value("Home"));
    }

    @Test
    void putReplacesTheDetailsButNeverTheDefaultFlag() throws Exception {
        var home = create(customerToken, valid("Home"));
        var work = create(customerToken, valid("Work"));

        mockMvc.perform(put(BASE + "/" + work).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {"label":"Office","latitude":12.7,"longitude":-8.1,"landmark":"green door","deliveryNote":"ring twice","isDefault":true}
                    """))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.label").value("Office"))
            .andExpect(jsonPath("$.latitude").value(12.7))
            .andExpect(jsonPath("$.landmark").value("green door"))
            .andExpect(jsonPath("$.isDefault").value(false));

        mockMvc.perform(get(BASE + "/" + home).header("Authorization", customerToken))
            .andExpect(jsonPath("$.isDefault").value(true));
    }

    @Test
    void postDefaultMakesTheAddressTheOnlyDefault() throws Exception {
        var home = create(customerToken, valid("Home"));
        var work = create(customerToken, valid("Work"));

        mockMvc.perform(post(BASE + "/" + work + "/default").header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.isDefault").value(true));

        mockMvc.perform(get(BASE + "/" + home).header("Authorization", customerToken))
            .andExpect(jsonPath("$.isDefault").value(false));
    }

    @Test
    void deleteReturns204AndPromotesTheNextAddress() throws Exception {
        var home = create(customerToken, valid("Home"));
        var work = create(customerToken, valid("Work"));

        mockMvc.perform(delete(BASE + "/" + home).header("Authorization", customerToken))
            .andExpect(status().isNoContent());

        mockMvc.perform(get(BASE + "/" + home).header("Authorization", customerToken)).andExpect(status().isNotFound());
        mockMvc.perform(get(BASE + "/" + work).header("Authorization", customerToken))
            .andExpect(jsonPath("$.isDefault").value(true));
    }

    @Test
    void anotherCustomerGetsTheSame404ForEveryOperationAsForAMissingAddress() throws Exception {
        var mine = create(customerToken, valid("Home"));
        var missing = UUID.randomUUID().toString();

        for (var id : new String[] {mine, missing}) {
            mockMvc.perform(get(BASE + "/" + id).header("Authorization", otherCustomerToken))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
            mockMvc.perform(put(BASE + "/" + id).header("Authorization", otherCustomerToken)
                    .contentType(MediaType.APPLICATION_JSON).content(valid("Hijack")))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
            mockMvc.perform(post(BASE + "/" + id + "/default").header("Authorization", otherCustomerToken))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
            mockMvc.perform(delete(BASE + "/" + id).header("Authorization", otherCustomerToken))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
        }

        mockMvc.perform(get(BASE).header("Authorization", otherCustomerToken))
            .andExpect(jsonPath("$.length()").value(0));
        mockMvc.perform(get(BASE + "/" + mine).header("Authorization", customerToken))
            .andExpect(status().isOk()).andExpect(jsonPath("$.label").value("Home"));
    }

    @Test
    void aCustomerIdInTheBodyIsIgnored() throws Exception {
        var victim = UUID.randomUUID();
        var json = """
            {"label":"Home","latitude":12.6,"longitude":-8.0,"landmark":"blue gate","customerId":"%s"}
            """.formatted(victim);

        var id = create(customerToken, json);

        mockMvc.perform(get(BASE + "/" + id).header("Authorization", customerToken)).andExpect(status().isOk());
        mockMvc.perform(get(BASE + "/" + id).header("Authorization", otherCustomerToken)).andExpect(status().isNotFound());
    }

    @Test
    void anIsDefaultValueInACreateBodyDoesNotForceTheDefault() throws Exception {
        create(customerToken, valid("Home"));
        var json = """
            {"label":"Work","latitude":12.6,"longitude":-8.0,"landmark":"blue gate","isDefault":true}
            """;

        mockMvc.perform(post(BASE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(json))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.isDefault").value(false));
    }

    @Test
    void invalidBodiesAreBadRequests() throws Exception {
        var bad = new String[] {
            body("", "12.6", "-8.0", "blue gate", null),
            body("   ", "12.6", "-8.0", "blue gate", null),
            body("x".repeat(51), "12.6", "-8.0", "blue gate", null),
            body("Home", "12.6", "-8.0", "ab", null),
            body("Home", "12.6", "-8.0", "x".repeat(201), null),
            body("Home", "12.6", "-8.0", "blue gate", "x".repeat(201)),
            body("Home", "91", "-8.0", "blue gate", null),
            body("Home", "12.6", "181", "blue gate", null),
            """
            {"label":"Home","longitude":-8.0,"landmark":"blue gate"}
            """,
            """
            {"label":"Home","latitude":12.6,"landmark":"blue gate"}
            """,
            """
            {"latitude":12.6,"longitude":-8.0,"landmark":"blue gate"}
            """,
            """
            {"label":"Home","latitude":"abc","longitude":-8.0,"landmark":"blue gate"}
            """,
            "{not json"
        };

        for (var json : bad) {
            mockMvc.perform(post(BASE).header("Authorization", customerToken)
                    .contentType(MediaType.APPLICATION_JSON).content(json))
                .andExpect(status().isBadRequest());
        }
        mockMvc.perform(get(BASE).header("Authorization", customerToken)).andExpect(jsonPath("$.length()").value(0));
    }

    @Test
    void aMissingRequestBodyIsABadRequestThatDoesNotEchoInput() throws Exception {
        mockMvc.perform(post(BASE).header("Authorization", customerToken).contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.code").value("INVALID_REQUEST"));

        mockMvc.perform(post(BASE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{\"label\":\"secret-marker\",\"latitude\":\"abc\"}"))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.detail").value(org.hamcrest.Matchers.not(org.hamcrest.Matchers.containsString("secret-marker"))));
    }

    @Test
    void anInvalidUpdateIsABadRequestAndChangesNothing() throws Exception {
        var id = create(customerToken, valid("Home"));

        mockMvc.perform(put(BASE + "/" + id).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(body("", "12.6", "-8.0", "blue gate", null)))
            .andExpect(status().isBadRequest());

        mockMvc.perform(get(BASE + "/" + id).header("Authorization", customerToken))
            .andExpect(jsonPath("$.label").value("Home"));
    }

    @Test
    void theEleventhAddressIsAConflictWithCodeConflict() throws Exception {
        for (int i = 1; i <= 10; i++) {
            create(customerToken, valid("Place " + i));
        }

        mockMvc.perform(post(BASE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(valid("Place 11")))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("CONFLICT"));

        mockMvc.perform(get(BASE).header("Authorization", customerToken))
            .andExpect(jsonPath("$.length()").value(10));
    }
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `./mvnw -o test -Dtest=AddressControllerIntegrationTests`
Expected: FAIL (404 or 401 for the unknown routes, and no 409 mapping).

- [ ] **Step 3: Add the 409 mapping and the unreadable-body mapping**

In `GlobalExceptionHandler.java`, add the import `org.springframework.http.converter.HttpMessageNotReadableException` with the other imports, and directly before the existing `DataIntegrityViolationException` handler add:
```java
    @ExceptionHandler(ConflictException.class)
    public ProblemDetail handleConflict(ConflictException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.CONFLICT, "Conflict", "CONFLICT", exception.getMessage());
    }

    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ProblemDetail handleUnreadableBody(HttpMessageNotReadableException exception, HttpServletRequest request) {
        return problemDetail(request, HttpStatus.BAD_REQUEST, "Invalid Request", "INVALID_REQUEST", "the request body is missing or malformed");
    }
```
(`ConflictException` is in the same package, so no import is needed for it. The detail is a fixed string on purpose: it must never echo the request body.)

- [ ] **Step 4: Write the request, response and controller**

`SaveAddressRequest.java`:
```java
package com.amansi.addressesgeo.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import org.jspecify.annotations.Nullable;

public record SaveAddressRequest(
    @NotBlank String label,
    @NotNull Double latitude,
    @NotNull Double longitude,
    @NotBlank String landmark,
    @Nullable String deliveryNote) {
}
```

`AddressResponse.java`:
```java
package com.amansi.addressesgeo.interfaces;

import com.amansi.addressesgeo.domain.Address;
import com.fasterxml.jackson.annotation.JsonProperty;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record AddressResponse(
    UUID id,
    String label,
    double latitude,
    double longitude,
    String landmark,
    @Nullable String deliveryNote,
    @JsonProperty("isDefault") boolean isDefault,
    Instant createdAt,
    Instant updatedAt) {

    public static AddressResponse from(Address address) {
        return new AddressResponse(
            address.id(), address.label(), address.pin().latitude(), address.pin().longitude(),
            address.landmark(), address.deliveryNote(), address.isDefault(), address.createdAt(), address.updatedAt());
    }
}
```

`AddressController.java`:
```java
package com.amansi.addressesgeo.interfaces;

import com.amansi.addressesgeo.application.AddressService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.GeoPoint;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/addresses")
public class AddressController {

    private final AddressService service;

    public AddressController(AddressService service) {
        this.service = service;
    }

    @GetMapping
    public List<AddressResponse> list() {
        return service.list(currentCustomerId()).stream().map(AddressResponse::from).toList();
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public AddressResponse create(@Valid @RequestBody SaveAddressRequest request) {
        return AddressResponse.from(service.create(
            currentCustomerId(), request.label(), pinOf(request), request.landmark(), request.deliveryNote()));
    }

    @GetMapping("/{addressId}")
    public AddressResponse get(@PathVariable UUID addressId) {
        return AddressResponse.from(service.get(currentCustomerId(), addressId));
    }

    @PutMapping("/{addressId}")
    public AddressResponse update(@PathVariable UUID addressId, @Valid @RequestBody SaveAddressRequest request) {
        return AddressResponse.from(service.update(
            currentCustomerId(), addressId, request.label(), pinOf(request), request.landmark(), request.deliveryNote()));
    }

    @PostMapping("/{addressId}/default")
    public AddressResponse makeDefault(@PathVariable UUID addressId) {
        return AddressResponse.from(service.makeDefault(currentCustomerId(), addressId));
    }

    @DeleteMapping("/{addressId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable UUID addressId) {
        service.delete(currentCustomerId(), addressId);
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }

    private static GeoPoint pinOf(SaveAddressRequest request) {
        return GeoPoint.of(request.latitude(), request.longitude());
    }
}
```

- [ ] **Step 5: Run the tests to verify they pass**

Run: `./mvnw -o test -Dtest='AddressControllerIntegrationTests,GlobalExceptionHandlerTests,CustomerAuthControllerIntegrationTests,DriverAuthControllerIntegrationTests,ModularityTests'`
Expected: PASS (the auth controller tests confirm the new shared handler did not change existing endpoint behavior). If `jsonPath("$.isDefault")` assertions fail because the field serializes as `default`, the `@JsonProperty("isDefault")` on the component is what fixes it; do not rename the JSON field.

- [ ] **Step 6: Commit**

```bash
git add src/main src/test
git commit -m "feat: customer address endpoints and the 409 conflict mapping"
```

---

### Task 5: Documentation and full verification

**Files:**
- Modify: `docs/DOMAIN_MODEL.md` (§16)
- Modify: `docs/PRODUCT_REQUIREMENTS.md` (§7 decisions table)

- [ ] **Step 1: Update `DOMAIN_MODEL.md` §16**

Replace this exact paragraph:
```
Confirmed: **GPS-pin-first.** **Address** attributes: id, owner reference (CustomerAccount, or
none for an ad-hoc order-time address), GeoPoint (lat/lng — the source of truth), free-text label
(e.g. "Home"), free-text landmark description (e.g. "blue gate near Total station, Hamdallaye").
No dependency on formal street/postal fields; they may exist as optional free text but are never
required or relied upon for delivery routing.
```
with:
```
Confirmed: **GPS-pin-first.** **Address** (a saved delivery address, owned by exactly one
CustomerAccount) attributes: id, `customer_id`, GeoPoint (lat/lng — the source of truth, required
and finite), label (required, 1 to 50 characters, e.g. "Home"), landmark description (required, 3
to 200 characters, e.g. "blue gate near Total station, Hamdallaye"), optional delivery note (up
to 200 characters), default flag, timestamps. There are no street, postal, city or neighborhood
fields and nothing relies on them for delivery routing.

Rules (confirmed 2026-09-25): a customer has at most 10 saved addresses; the first saved address
is the default; choosing a default clears the previous one, so there is never more than one;
deleting the default promotes the remaining address with the latest update; deletion is a hard
delete. There are no ownerless address records: a one-off "deliver here once" address is a pin and
landmark entered at checkout and stored inside the Order as a snapshot, exactly like a saved one,
so editing or deleting a saved address never changes a past Order.
```

- [ ] **Step 2: Update `PRODUCT_REQUIREMENTS.md` §7**

Add a row to the confirmed-decisions table, after the "Storefront reads" row:
```
| Saved addresses (confirmed 2026-09-25) | Saved addresses only in the addresses module; the Order stores its own snapshot of the chosen address, and a one-off address is a pin and landmark entered at checkout and stored inside the Order. A saved address has a required label, pin and landmark and an optional delivery note, with no street or city fields. At most 10 per customer, exactly one default, hard delete. Implemented: `/api/v1/customer/addresses`. |
```

- [ ] **Step 3: Run the complete backend suite**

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

- [ ] **Step 4: Commit**

```bash
git add ../docs
git commit -m "docs: record saved addresses in the domain model and requirements"
```

---

## Self-Review

**Spec coverage**

| Spec requirement | Task |
|---|---|
| Address aggregate, field rules, finite coordinates | 1 |
| Default rules (first, switch, promote on delete) | 3 |
| Limit of 10, configurable, 409 | 3, 4 |
| `V36`, index, partial unique index, grant | 2 |
| No RLS, ownership in repository signatures | 2, 3 |
| Token-only caller; body `customerId` ignored | 4 |
| Same 404 for missing and foreign | 3, 4 |
| Per-customer advisory lock, concurrency tests | 2, 3 |
| Six endpoints and error table | 4 |
| Docs (DOMAIN_MODEL §16, PRODUCT_REQUIREMENTS §7) | 5 |
| Modulith verification | 2, 3, 4 (ModularityTests in each run) |

**Placeholder scan:** none.

**Type consistency:** `Address` accessors (`id()`, `customerId()`, `label()`, `pin()`, `landmark()`, `deliveryNote()`, `isDefault()`, `createdAt()`, `updatedAt()`), `AddressRepository` method names and parameter order, and `AddressService` method signatures are used identically in Tasks 1 to 4. The `isDefault` JSON property name is fixed by `@JsonProperty` and asserted in the controller tests.

**Review Focus coverage:** 1 (service isolation test and controller 404 test), 2 (parallel tests), 3 (domain non-finite tests, controller `91` and `181`), 4 (service delete tests), 5 (domain boundary tests, controller bad bodies), 6 (controller `customerId` and `isDefault` body tests), 7 (service limit tests, controller 409 test).
