# Backend Project Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Scaffold the Amansi backend as a Spring Boot 4 / Spring Modulith modular monolith — the
17-module skeleton (16 originally planned plus `wishlist`, added mid-execution as a Project
Owner request — see the Self-Review Notes), Clean Architecture layering, multi-tenancy enforcement (transaction-scoped
RLS + admin bypass role), API error conventions, database schema baseline, local dev
infrastructure, and containerized build — with nothing but scaffolding-level code. **No business
domain logic for any of the 12 real business modules (catalog, cart-ordering,
payments-commission, delivery-dispatch, promotions, reviews, notifications, chat, tenancy,
platform-admin, customer-identity, driver-identity, addresses-geo) is implemented by this plan.**
Each of those gets its own future plan once this foundation is reviewed and merged.

**Architecture:** One Maven single-module project at `backend/`, package root `com.amansi`, with
each bounded context from `docs/ARCHITECTURE.md` §3 as a direct child package (a Spring Modulith
module). Every module is internally layered `domain → application ← infrastructure`,
`interfaces → application`, per `docs/ARCHITECTURE.md` §2. A new cross-cutting `com.amansi.platform`
module (not in the original 15 — see Task 4 note) houses tenant-context and API-convention
infrastructure that every business module depends on, mirroring the precedent set by
`identity-infrastructure` (a technical-only module with no business aggregate).

**Database role bootstrapping (read before Task 1):** the app's runtime datasource connects as a
restricted role (`amansi_app`), Flyway migrations run as the `postgres` superuser, and Platform
Admin gets a third role (`amansi_admin`, RLS-bypass). Because the app's own datasource depends on
`amansi_app` existing, that role cannot be created by a Flyway migration the app's own datasource
gates — it is created by a **Postgres init script**
(`backend/src/test/resources/db-init/roles.sql`) that both Testcontainers
(`.withInitScript(...)`) and docker-compose (`docker-entrypoint-initdb.d`) run before Postgres
ever accepts a client connection, decoupling role bootstrap from the app's own startup sequence
entirely. Every integration test in this plan uses `@DynamicPropertySource` — never
`@ServiceConnection` — specifically because `@ServiceConnection` cannot express "the primary
datasource and Flyway connect as different roles against the same container," which this plan's
two-role design requires.

**Tech Stack:** Java 21, Maven, Spring Boot 4.1.1, Spring Modulith 2.1.1, PostgreSQL 18 +
PostGIS 3.6, Redis (Lettuce client), Flyway, Testcontainers, JUnit 5. Confirmed in
`docs/PRODUCT_REQUIREMENTS.md` §7 and `docs/ARCHITECTURE.md` §6 (Java version corrected to 21
per Project Owner instruction; exact Spring Boot/Modulith patch versions resolved to the current
stable releases as of this plan's writing).

**Spec:** `docs/ARCHITECTURE.md`, `docs/IMPLEMENTATION_BLUEPRINT.md` (§4, §5.1, §6.1, §13),
`docs/MULTI_TENANCY.md` (§2, §6, §8), `docs/DOMAIN_MODEL.md` (bounded context map).

## Global Constraints

- Java 21 exactly (not 25) — `docs/PRODUCT_REQUIREMENTS.md` §7.
- **No comments in source files anywhere in this plan's code.** Code must be self-explanatory
  through naming and structure — `CLAUDE.md`.
- Money is never a floating-point type — integer minor units only — `docs/IMPLEMENTATION_BLUEPRINT.md` §4.3.
- Tenant RLS context is set with **transaction-scoped** `set_config(..., true)`, never a plain
  session-level `SET` — `docs/IMPLEMENTATION_BLUEPRINT.md` §6.1.
- The `platform-admin` module's database access uses a **separate database role**
  (`amansi_admin`, `BYPASSRLS`) from every other module's role (`amansi_app`) —
  `docs/IMPLEMENTATION_BLUEPRINT.md` §6.1.
- Every tenant-owned table carries a non-nullable `business_id` and RLS is enabled on it before
  it is used outside local development — `docs/MULTI_TENANCY.md` §8.
- Errors are returned as RFC 7807 `ProblemDetail` — `docs/IMPLEMENTATION_BLUEPRINT.md` §5.1.
- Always use Testcontainers for integration tests — never a lighter in-memory substitute
  (H2, etc.) — the database is Postgres in every environment including tests.
- Every Postgres-backed integration test uses the canonical container + `@DynamicPropertySource`
  pattern from Task 1 Step 6 (`amansi_app` for the primary datasource, `postgres` for Flyway) —
  never `@ServiceConnection` on the Postgres container, for the reason given above. The container
  image is `postgis/postgis:18-3.6-alpine` (via
  `DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres")`,
  not a bare string), not plain `postgres:18-alpine` — **found and corrected during Task 8's
  review**: once Task 8 added a Flyway migration enabling the PostGIS extension, every test that
  boots the Spring context runs that migration too, and a vanilla `postgres:18-alpine` image
  doesn't have the PostGIS extension files installed, so `create extension if not exists postgis`
  fails there. Using the PostGIS-enabled image everywhere (tests and docker-compose alike) also
  means tests run against the same image production actually uses, which is a better property
  than the coincidental fact that early tasks didn't yet need the extension.
- Spring Boot 4.1 / Spring Modulith 2.1 are very recent framework versions. If an exact class or
  annotation name shown in a step doesn't compile against the installed dependency, consult that
  dependency's Javadoc/source (available in the local Maven repository after `mvn dependency:resolve`)
  and adjust — the test in the same step is what proves the fix is correct, not the plan text.

---

## Task 1: Maven project bootstrap

**Files:**
- Create: `backend/pom.xml`
- Create: `backend/src/main/java/com/amansi/BackendApplication.java`
- Create: `backend/src/main/resources/application.yml`
- Create: `backend/src/main/resources/db/migration/V1__event_publication.sql`
- Create: `backend/src/test/resources/db-init/roles.sql`
- Create: `backend/src/test/java/com/amansi/BackendApplicationTests.java`
- Create: `backend/.gitignore`
- Create: `backend/mvnw`, `backend/mvnw.cmd`, `backend/.mvn/wrapper/maven-wrapper.properties` (via `mvn wrapper:wrapper`)

**Ruling (added after Task 1's first review round found this the hard way — read before
touching this task again):** `spring-modulith-starter-jpa` auto-configures a JPA entity
(`JpaEventPublication`) the moment it's on the classpath, regardless of whether any module
publishes an event yet. With `ddl-auto: validate` and zero migrations, the very first context
load fails schema validation against a table that doesn't exist. A migration for this table is
therefore genuinely required in Task 1, not optional scaffolding creep — but its schema must come
from Spring Modulith's own bundled SQL resource (inside the resolved `spring-modulith-events-jpa`
jar on the local Maven repository, typically a `schema-postgresql.sql` resource), copied
verbatim, never hand-typed from memory or a secondhand summary — a hand-typed guess at this
schema was tried once already, was wrong (missing `listener_id`, inventing nonexistent columns),
and was masked rather than caught because a test-only `ddl-auto: create-drop` profile was added
alongside it instead of validating for real. Neither the `create-drop` profile nor an
`application-test.yml` file nor a `testcontainers-bom` addition to `pom.xml` are part of this
task — `ddl-auto: validate` in the one real `application.yml`, exercised by the one real
`BackendApplicationTests`, is what proves this task actually works. This is why the Files list
above now includes `V1__event_publication.sql` and the version numbers in Tasks 4/7/8 have been
shifted up by one (V2/V3/V4) to make room for it.

**Interfaces:**
- Produces: a bootable Spring Boot application at package root `com.amansi`, with a
  `DataSource` configured from `application.yml`'s `amansi_app` credentials, and the canonical
  Testcontainers + `@DynamicPropertySource` pattern every later task's integration tests reuse.

- [ ] **Step 1: Create the Maven project directory and `pom.xml`**

```bash
mkdir -p /Users/mac/Desktop/amansi/backend
```

Write `backend/pom.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>4.1.1</version>
        <relativePath/>
    </parent>

    <groupId>com.amansi</groupId>
    <artifactId>backend</artifactId>
    <version>0.1.0-SNAPSHOT</version>
    <name>backend</name>
    <description>Amansi platform backend</description>

    <properties>
        <java.version>21</java.version>
        <spring-modulith.version>2.1.1</spring-modulith.version>
    </properties>

    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.springframework.modulith</groupId>
                <artifactId>spring-modulith-bom</artifactId>
                <version>${spring-modulith.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>

    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-validation</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-redis</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-actuator</artifactId>
        </dependency>
        <dependency>
            <groupId>org.flywaydb</groupId>
            <artifactId>flyway-core</artifactId>
        </dependency>
        <dependency>
            <groupId>org.flywaydb</groupId>
            <artifactId>flyway-database-postgresql</artifactId>
        </dependency>
        <dependency>
            <groupId>org.postgresql</groupId>
            <artifactId>postgresql</artifactId>
            <scope>runtime</scope>
        </dependency>
        <dependency>
            <groupId>org.springframework.modulith</groupId>
            <artifactId>spring-modulith-starter-core</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.modulith</groupId>
            <artifactId>spring-modulith-starter-jpa</artifactId>
        </dependency>

        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
        <dependency>
            <groupId>org.springframework.modulith</groupId>
            <artifactId>spring-modulith-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-testcontainers</artifactId>
            <scope>test</scope>
        </dependency>
        <dependency>
            <groupId>org.testcontainers</groupId>
            <artifactId>postgresql</artifactId>
            <scope>test</scope>
        </dependency>
        <dependency>
            <groupId>org.testcontainers</groupId>
            <artifactId>junit-jupiter</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
```

- [ ] **Step 2: Generate the Maven wrapper**

```bash
cd /Users/mac/Desktop/amansi/backend
mvn -N wrapper:wrapper -Dmaven=3.9.9
```

- [ ] **Step 3: Create the application entry point**

Write `backend/src/main/java/com/amansi/BackendApplication.java`:

```java
package com.amansi;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class BackendApplication {

    public static void main(String[] args) {
        SpringApplication.run(BackendApplication.class, args);
    }
}
```

- [ ] **Step 4: Create `application.yml`**

Write `backend/src/main/resources/application.yml`:

```yaml
spring:
  application:
    name: amansi-backend
  datasource:
    url: jdbc:postgresql://localhost:5432/amansi
    username: amansi_app
    password: amansi_app
  jpa:
    hibernate:
      ddl-auto: validate
    open-in-view: false
  flyway:
    enabled: true
    url: jdbc:postgresql://localhost:5432/amansi
    user: postgres
    password: postgres
    schemas: public
  data:
    redis:
      host: localhost
      port: 6379

amansi:
  admin-datasource:
    username: amansi_admin
    password: amansi_admin

management:
  endpoints:
    web:
      exposure:
        include: health,info
  endpoint:
    health:
      probes:
        enabled: true
      show-details: always
```

(`amansi.admin-datasource.*` is consumed starting in Task 5 — it is added here now so the file
is only edited once.)

- [ ] **Step 5: Create `.gitignore`**

Write `backend/.gitignore`:

```
target/
.idea/
*.iml
.vscode/
.DS_Store
```

- [ ] **Step 6: Write the shared Postgres role-bootstrap init script**

Write `backend/src/test/resources/db-init/roles.sql`:

```sql
create role amansi_app with login password 'amansi_app';
create role amansi_admin with login password 'amansi_admin' bypassrls;
```

This file is the single source of truth for the two runtime roles. Every Testcontainers-based
test in this plan loads it via `.withInitScript("db-init/roles.sql")` (classpath-relative, hence
`src/test/resources`). Task 8 mounts the same file into docker-compose's Postgres container via
a bind mount so local development uses the identical bootstrap.

- [ ] **Step 7: Write the context-load smoke test using the canonical container pattern**

Write `backend/src/test/java/com/amansi/BackendApplicationTests.java`:

```java
package com.amansi;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

@Testcontainers
@SpringBootTest
class BackendApplicationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @DynamicPropertySource
    static void datasourceProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
    }

    @Test
    void contextLoads() {
    }
}
```

This exact `postgres`/`@DynamicPropertySource` pair (only the class name and any extra
properties differ) is the pattern every later task's Postgres-backed test reuses verbatim.

- [ ] **Step 8: Run the test to verify it fails for the right reason first**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test`
Expected: FAIL — Docker must be running for the Testcontainers container to start; if it fails
with a Docker connectivity error, start Docker Desktop (or the local Docker daemon) and re-run
before proceeding. Once Docker is running, this test is expected to PASS immediately since there
is no schema to validate yet (`ddl-auto: validate` with zero entities is a no-op) and the
`amansi_app` role now exists via the init script before Spring even attempts to connect.

- [ ] **Step 9: Run the test again to confirm it passes**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test`
Expected: PASS — `BackendApplicationTests > contextLoads() PASSED`.

- [ ] **Step 10: Commit**

```bash
cd /Users/mac/Desktop/amansi/backend
git add -A
git commit -m "chore: bootstrap Spring Boot 4 backend project"
```

(`backend` is already its own git repository, matching the sibling `admin-panel`/`vendor-pane`/
`apps` directories — confirmed with the Project Owner.)

---

## Task 2: Module package skeleton and Spring Modulith boundary verification

**Files:**
- Create: `backend/src/main/java/com/amansi/sharedkernel/package-info.java`
- Create: `backend/src/main/java/com/amansi/platform/package-info.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/package-info.java`
- Create: `backend/src/main/java/com/amansi/customeridentity/package-info.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/package-info.java`
- Create: `backend/src/main/java/com/amansi/tenancy/package-info.java`
- Create: `backend/src/main/java/com/amansi/platformadmin/package-info.java`
- Create: `backend/src/main/java/com/amansi/catalog/package-info.java`
- Create: `backend/src/main/java/com/amansi/cartordering/package-info.java`
- Create: `backend/src/main/java/com/amansi/paymentscommission/package-info.java`
- Create: `backend/src/main/java/com/amansi/deliverydispatch/package-info.java`
- Create: `backend/src/main/java/com/amansi/promotions/package-info.java`
- Create: `backend/src/main/java/com/amansi/reviews/package-info.java`
- Create: `backend/src/main/java/com/amansi/notifications/package-info.java`
- Create: `backend/src/main/java/com/amansi/chat/package-info.java`
- Create: `backend/src/main/java/com/amansi/addressesgeo/package-info.java`
- Create (for each of the 14 non-sharedkernel, non-platform modules above): `domain/package-info.java`, `application/package-info.java`, `infrastructure/package-info.java`, `interfaces/package-info.java` under that module's package
- Create: `backend/src/test/java/com/amansi/ModularityTests.java`

**Interfaces:**
- Consumes: `com.amansi.BackendApplication` (Task 1) as the Modulith scan root.
- Produces: 16 top-level packages (`sharedkernel`, `platform`, plus the 14 listed in
  `docs/ARCHITECTURE.md` §3) that `ModularityTests` verifies — every later task's module-specific
  code lives inside one of these.

- [ ] **Step 1: Write the failing modularity test**

Write `backend/src/test/java/com/amansi/ModularityTests.java`:

```java
package com.amansi;

import org.junit.jupiter.api.Test;
import org.springframework.modulith.core.ApplicationModules;

class ModularityTests {

    static final ApplicationModules MODULES = ApplicationModules.of(BackendApplication.class);

    @Test
    void modulesAreVerified() {
        MODULES.verify();
    }

    @Test
    void expectedModulesAreDetected() {
        var names = MODULES.stream().map(module -> module.getName()).toList();

        var expected = java.util.List.of(
            "sharedkernel", "platform", "identityinfrastructure", "customeridentity",
            "driveridentity", "tenancy", "platformadmin", "catalog", "cartordering",
            "paymentscommission", "deliverydispatch", "promotions", "reviews",
            "notifications", "chat", "addressesgeo"
        );

        org.assertj.core.api.Assertions.assertThat(names).containsExactlyInAnyOrderElementsOf(expected);
    }
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test -Dtest=ModularityTests`
Expected: FAIL — `expectedModulesAreDetected` fails because no module packages exist yet
(`names` is empty).

- [ ] **Step 3: Create the Shared Kernel module as an open module**

Write `backend/src/main/java/com/amansi/sharedkernel/package-info.java`:

```java
@org.springframework.modulith.ApplicationModule(type = org.springframework.modulith.ApplicationModule.Type.OPEN)
@org.jspecify.annotations.NullMarked
package com.amansi.sharedkernel;
```

- [ ] **Step 4: Create the Platform (cross-cutting infrastructure) module**

Write `backend/src/main/java/com/amansi/platform/package-info.java`:

```java
@org.springframework.modulith.ApplicationModule(type = org.springframework.modulith.ApplicationModule.Type.OPEN)
@org.jspecify.annotations.NullMarked
package com.amansi.platform;
```

This module is an addition beyond the 14 modules in `docs/ARCHITECTURE.md` §3, added here because
Task 4/5/6 need a home for tenant-context and API-convention infrastructure that has no business
aggregate of its own — the same category of module as `identity-infrastructure`. It is marked
`OPEN` because, like `sharedkernel`, every business module needs to use it directly.

- [ ] **Step 5: Create the remaining 14 module root packages**

For each of the following module names, write
`backend/src/main/java/com/amansi/<module>/package-info.java` with this exact content (substitute
`<module>` for the package name and for the package declaration):

```java
@org.jspecify.annotations.NullMarked
package com.amansi.<module>;
```

Module names: `identityinfrastructure`, `customeridentity`, `driveridentity`, `tenancy`,
`platformadmin`, `catalog`, `cartordering`, `paymentscommission`, `deliverydispatch`,
`promotions`, `reviews`, `notifications`, `chat`, `addressesgeo`.

(These are regular, closed Spring Modulith modules — only classes placed directly in the module
root package, e.g. a future `com.amansi.catalog.CatalogApi`, are visible to other modules; the
layered subpackages created in the next step are internal by default.)

- [ ] **Step 6: Create the four-layer internal package skeleton for each of the 14 modules**

For each of the 14 module names from Step 5, write four files:

`backend/src/main/java/com/amansi/<module>/domain/package-info.java`:
```java
@org.jspecify.annotations.NullMarked
package com.amansi.<module>.domain;
```

`backend/src/main/java/com/amansi/<module>/application/package-info.java`:
```java
@org.jspecify.annotations.NullMarked
package com.amansi.<module>.application;
```

`backend/src/main/java/com/amansi/<module>/infrastructure/package-info.java`:
```java
@org.jspecify.annotations.NullMarked
package com.amansi.<module>.infrastructure;
```

`backend/src/main/java/com/amansi/<module>/interfaces/package-info.java`:
```java
@org.jspecify.annotations.NullMarked
package com.amansi.<module>.interfaces;
```

This produces 56 files (14 modules × 4 layers). Every file's content is identical except the
package name — there is no other logic to write in this step.

- [ ] **Step 7: Run the test to verify it passes**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test -Dtest=ModularityTests`
Expected: PASS — both `modulesAreVerified` and `expectedModulesAreDetected` succeed, confirming
16 modules with zero boundary violations and zero cycles.

- [ ] **Step 8: Commit**

```bash
cd /Users/mac/Desktop/amansi/backend
git add -A
git commit -m "feat: scaffold 16-module Spring Modulith package skeleton"
```

---

## Task 3: Shared Kernel value objects

**Files:**
- Create: `backend/src/main/java/com/amansi/sharedkernel/CurrencyCode.java`
- Create: `backend/src/main/java/com/amansi/sharedkernel/Money.java`
- Create: `backend/src/main/java/com/amansi/sharedkernel/GeoPoint.java`
- Create: `backend/src/main/java/com/amansi/sharedkernel/PhoneNumber.java`
- Create: `backend/src/main/java/com/amansi/sharedkernel/TenantId.java`
- Create: `backend/src/test/java/com/amansi/sharedkernel/MoneyTests.java`
- Create: `backend/src/test/java/com/amansi/sharedkernel/PhoneNumberTests.java`

**Interfaces:**
- Consumes: nothing (pure domain layer, zero Spring dependency).
- Produces: `Money.of(long amountMinorUnits, CurrencyCode currency)`, `Money#add(Money)`,
  `Money#isZero()`; `GeoPoint.of(double latitude, double longitude)`; `PhoneNumber.of(String
  e164)`; `TenantId.of(UUID value)`; `TenantId.generate()` — every module built in future plans
  uses these types for money, coordinates, phone numbers, and tenant identifiers instead of
  primitives, per `docs/IMPLEMENTATION_BLUEPRINT.md` §4.3.

- [ ] **Step 1: Write the failing Money tests**

Write `backend/src/test/java/com/amansi/sharedkernel/MoneyTests.java`:

```java
package com.amansi.sharedkernel;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class MoneyTests {

    @Test
    void addsTwoAmountsInTheSameCurrency() {
        var five = Money.of(500, CurrencyCode.XOF);
        var three = Money.of(300, CurrencyCode.XOF);

        assertThat(five.add(three)).isEqualTo(Money.of(800, CurrencyCode.XOF));
    }

    @Test
    void rejectsAddingDifferentCurrencies() {
        var xof = Money.of(500, CurrencyCode.XOF);
        var usd = Money.of(500, CurrencyCode.USD);

        assertThatThrownBy(() -> xof.add(usd)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void zeroAmountIsZero() {
        assertThat(Money.zero(CurrencyCode.XOF).isZero()).isTrue();
        assertThat(Money.of(1, CurrencyCode.XOF).isZero()).isFalse();
    }

    @Test
    void rejectsNegativeConstructionWhenNotExplicitlyAllowed() {
        assertThatThrownBy(() -> Money.of(-1, CurrencyCode.XOF))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
```

- [ ] **Step 2: Write the failing PhoneNumber test**

Write `backend/src/test/java/com/amansi/sharedkernel/PhoneNumberTests.java`:

```java
package com.amansi.sharedkernel;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PhoneNumberTests {

    @Test
    void acceptsAValidE164MaliNumber() {
        var phone = PhoneNumber.of("+22370123456");

        assertThat(phone.value()).isEqualTo("+22370123456");
    }

    @Test
    void rejectsANumberWithoutALeadingPlus() {
        assertThatThrownBy(() -> PhoneNumber.of("22370123456"))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
```

- [ ] **Step 3: Run the tests to verify they fail**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test -Dtest=MoneyTests,PhoneNumberTests`
Expected: FAIL — `Money`, `CurrencyCode`, and `PhoneNumber` do not exist yet (compilation error).

- [ ] **Step 4: Implement `CurrencyCode`**

Write `backend/src/main/java/com/amansi/sharedkernel/CurrencyCode.java`:

```java
package com.amansi.sharedkernel;

public enum CurrencyCode {

    XOF(0),
    USD(2);

    private final int minorUnitDecimalPlaces;

    CurrencyCode(int minorUnitDecimalPlaces) {
        this.minorUnitDecimalPlaces = minorUnitDecimalPlaces;
    }

    public int minorUnitDecimalPlaces() {
        return minorUnitDecimalPlaces;
    }
}
```

- [ ] **Step 5: Implement `Money`**

Write `backend/src/main/java/com/amansi/sharedkernel/Money.java`:

```java
package com.amansi.sharedkernel;

public record Money(long amountMinorUnits, CurrencyCode currency) {

    public Money {
        if (amountMinorUnits < 0) {
            throw new IllegalArgumentException("amountMinorUnits must not be negative");
        }
        if (currency == null) {
            throw new IllegalArgumentException("currency is required");
        }
    }

    public static Money of(long amountMinorUnits, CurrencyCode currency) {
        return new Money(amountMinorUnits, currency);
    }

    public static Money zero(CurrencyCode currency) {
        return new Money(0, currency);
    }

    public boolean isZero() {
        return amountMinorUnits == 0;
    }

    public Money add(Money other) {
        requireSameCurrency(other);
        return new Money(this.amountMinorUnits + other.amountMinorUnits, currency);
    }

    public Money subtract(Money other) {
        requireSameCurrency(other);
        return new Money(this.amountMinorUnits - other.amountMinorUnits, currency);
    }

    private void requireSameCurrency(Money other) {
        if (this.currency != other.currency) {
            throw new IllegalArgumentException(
                "cannot combine %s and %s".formatted(this.currency, other.currency));
        }
    }
}
```

- [ ] **Step 6: Implement `PhoneNumber`**

Write `backend/src/main/java/com/amansi/sharedkernel/PhoneNumber.java`:

```java
package com.amansi.sharedkernel;

import java.util.regex.Pattern;

public record PhoneNumber(String value) {

    private static final Pattern E164 = Pattern.compile("^\\+[1-9]\\d{7,14}$");

    public PhoneNumber {
        if (value == null || !E164.matcher(value).matches()) {
            throw new IllegalArgumentException("phone number must be in E.164 format: " + value);
        }
    }

    public static PhoneNumber of(String value) {
        return new PhoneNumber(value);
    }
}
```

- [ ] **Step 7: Run the tests to verify they pass**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test -Dtest=MoneyTests,PhoneNumberTests`
Expected: PASS — all 6 tests green.

- [ ] **Step 8: Implement `GeoPoint` and `TenantId` (no separate failing test — thin value objects exercised by Task 4/5's tests)**

Write `backend/src/main/java/com/amansi/sharedkernel/GeoPoint.java`:

```java
package com.amansi.sharedkernel;

public record GeoPoint(double latitude, double longitude) {

    public GeoPoint {
        if (latitude < -90 || latitude > 90) {
            throw new IllegalArgumentException("latitude out of range: " + latitude);
        }
        if (longitude < -180 || longitude > 180) {
            throw new IllegalArgumentException("longitude out of range: " + longitude);
        }
    }

    public static GeoPoint of(double latitude, double longitude) {
        return new GeoPoint(latitude, longitude);
    }
}
```

Write `backend/src/main/java/com/amansi/sharedkernel/TenantId.java`:

```java
package com.amansi.sharedkernel;

import java.util.UUID;

public record TenantId(UUID value) {

    public TenantId {
        if (value == null) {
            throw new IllegalArgumentException("value is required");
        }
    }

    public static TenantId of(UUID value) {
        return new TenantId(value);
    }

    public static TenantId of(String value) {
        return new TenantId(UUID.fromString(value));
    }

    public static TenantId generate() {
        return new TenantId(UUID.randomUUID());
    }
}
```

- [ ] **Step 9: Run the full test suite to verify nothing broke**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test`
Expected: PASS — all tests from Tasks 1–3 green.

- [ ] **Step 10: Commit**

```bash
cd /Users/mac/Desktop/amansi/backend
git add -A
git commit -m "feat: add shared kernel value objects (Money, GeoPoint, PhoneNumber, TenantId)"
```

---

## Task 4: Transaction-scoped tenant context and RLS enforcement

**Files:**
- Create: `backend/src/main/java/com/amansi/platform/tenancy/TenantContext.java`
- Create: `backend/src/main/java/com/amansi/platform/tenancy/MissingTenantContextException.java`
- Create: `backend/src/main/java/com/amansi/platform/tenancy/TenantScoped.java`
- Create: `backend/src/main/java/com/amansi/platform/tenancy/TenantScopedTransactionAspect.java`
- Create: `backend/src/main/java/com/amansi/platform/tenancy/TransactionManagementConfig.java`
- Create: `backend/src/main/java/com/amansi/platform/tenancy/package-info.java`
- Create: `backend/src/main/resources/db/migration/V2__tenant_isolation_probe.sql`
- Create: `backend/src/test/java/com/amansi/platform/tenancy/TenantIsolationIntegrationTests.java`
- Create: `backend/src/test/java/com/amansi/platform/tenancy/ProbeServiceConfig.java`
- Create: `backend/src/test/java/com/amansi/platform/tenancy/ProbeQueryService.java`
- Modify: `backend/pom.xml` — add `spring-boot-starter-aspectj` (Spring Boot 4's replacement for
  the old `spring-boot-starter-aop`; without it `@Aspect` classes are never woven and this task's
  aspect silently never runs)

**Interfaces:**
- Consumes: `com.amansi.sharedkernel.TenantId` (Task 3); the canonical container +
  `@DynamicPropertySource` pattern (Task 1 Step 7).
- Produces: `TenantContext.set(TenantId)`, `TenantContext.current()`, `TenantContext.clear()`;
  the `@TenantScoped` annotation to place on any `@Transactional` application-service method that
  touches tenant-owned tables — every future module's application services use this. This is the
  concrete mechanism behind `docs/MULTI_TENANCY.md` §2's "application layer" enforcement, backed
  by the Postgres RLS policy this task also creates.

- [ ] **Step 1: Write `package-info.java` for the new subpackage**

Write `backend/src/main/java/com/amansi/platform/tenancy/package-info.java`:

```java
@org.jspecify.annotations.NullMarked
package com.amansi.platform.tenancy;
```

- [ ] **Step 2: Write the failing isolation integration test**

Write `backend/src/test/java/com/amansi/platform/tenancy/TenantIsolationIntegrationTests.java`:

**Correction, found during review:** the version below differs from an earlier draft in three
ways, each forced by something the earlier draft got wrong. (1) `setUp`/`cleanUp` seed and clear
fixture rows through genuine tenant-scoped transactions rather than unscoped `jdbcTemplate`
calls, because the RLS policy in Step 7 gates `INSERT`/`DELETE` too (a bare `using(...)` policy
defaults `WITH CHECK` to the same expression) — an unscoped insert would itself be rejected. This
is not a weaker test: if the aspect were broken, `setUp()` itself would throw, so the later
assertions are never vacuously true. (2) `pooledConnectionReuseDoesNotLeakTenantContextBetweenTransactions`
no longer sets a second tenant's context before its observation query — the earlier version set
tenant B's context right before querying, which meant the test would pass identically even if
`set_config`'s third argument were `false` (session-scoped, the exact bug this test exists to
catch), because the second `set_config` call would simply overwrite the leaked value before the
assertion ever looked at it. The corrected version queries with **no** context set after tenant
A's transaction commits, which is what actually proves A's setting didn't survive. (3) two new
tests close real coverage gaps. The second one invokes a real `@Transactional`+`@TenantScoped`
service method directly (no manual `TransactionTemplate`, no manual `applyTenantContext()` call)
— this is the one test in the suite that actually exercises the AOP ordering from Step 6 end to
end, and it is what would have caught that step's original ordering bug immediately. The first
one needed a second correction of its own, found in this task's re-review: an earlier version of
this fix tried to reach the GUC's true "never touched" `NULL` state (distinct from the "touched,
then reset to `''`" state every other test exercises, since this fixture shares one pooled
connection across tests via `maximum-pool-size=1`) by calling `reset app.current_business_id` on
the shared connection. That doesn't work — empirically verified against a real Postgres 18
instance, once a custom placeholder GUC has been set on a connection (even via a committed
`set_config(..., true)`), an explicit `RESET` on that same connection returns `''` again, never
`NULL` — so that test silently re-exercised the same branch `queryWithoutTenantContextReturnsNoRows`
already covers, passing for the wrong reason. The corrected version below opens a genuinely new
JDBC connection directly via `DriverManager` (bypassing the shared, already-touched HikariCP pool
entirely, which is the only way to get a connection that has truly never called `set_config` for
this GUC) and queries on it — this is what actually exercises the policy's `NULL` branch.

```java
package com.amansi.platform.tenancy;

import com.amansi.sharedkernel.TenantId;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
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

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
@Import(ProbeServiceConfig.class)
class TenantIsolationIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @DynamicPropertySource
    static void datasourceProperties(DynamicPropertyRegistry registry) {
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
    TenantScopedTransactionAspect tenantScopedTransactionAspect;

    @Autowired
    ProbeQueryService probeQueryService;

    TransactionTemplate transactionTemplate;
    TenantId tenantA;
    TenantId tenantB;

    @BeforeEach
    void setUp() {
        transactionTemplate = new TransactionTemplate(transactionManager);
        tenantA = TenantId.generate();
        tenantB = TenantId.generate();

        TenantContext.set(tenantA);
        transactionTemplate.executeWithoutResult(status -> {
            tenantScopedTransactionAspect.applyTenantContext();
            jdbcTemplate.update(
                "insert into tenant_isolation_probe (id, business_id, label) values (gen_random_uuid(), ?, 'A row')",
                tenantA.value());
        });
        TenantContext.clear();

        TenantContext.set(tenantB);
        transactionTemplate.executeWithoutResult(status -> {
            tenantScopedTransactionAspect.applyTenantContext();
            jdbcTemplate.update(
                "insert into tenant_isolation_probe (id, business_id, label) values (gen_random_uuid(), ?, 'B row')",
                tenantB.value());
        });
        TenantContext.clear();
    }

    @AfterEach
    void cleanUp() {
        TenantContext.set(tenantA);
        transactionTemplate.executeWithoutResult(status -> {
            tenantScopedTransactionAspect.applyTenantContext();
            jdbcTemplate.update("delete from tenant_isolation_probe");
        });

        TenantContext.set(tenantB);
        transactionTemplate.executeWithoutResult(status -> {
            tenantScopedTransactionAspect.applyTenantContext();
            jdbcTemplate.update("delete from tenant_isolation_probe");
        });

        TenantContext.clear();
    }

    @Test
    void queryWithoutTenantContextReturnsNoRows() {
        List<String> labels = jdbcTemplate.queryForList("select label from tenant_isolation_probe", String.class);

        assertThat(labels).isEmpty();
    }

    @Test
    void queryOnAPristineConnectionNeverGivenTenantContextReturnsNoRows() throws java.sql.SQLException {
        try (var connection = java.sql.DriverManager.getConnection(postgres.getJdbcUrl(), "amansi_app", "amansi_app");
             var statement = connection.createStatement();
             var resultSet = statement.executeQuery("select label from tenant_isolation_probe")) {

            assertThat(resultSet.next()).isFalse();
        }
    }

    @Test
    void queryScopedToTenantAOnlyReturnsTenantARows() {
        TenantContext.set(tenantA);

        List<String> labels = transactionTemplate.execute(status -> {
            tenantScopedTransactionAspect.applyTenantContext();
            return jdbcTemplate.queryForList("select label from tenant_isolation_probe", String.class);
        });

        assertThat(labels).containsExactly("A row");
    }

    @Test
    void pooledConnectionReuseDoesNotLeakTenantContextBetweenTransactions() {
        TenantContext.set(tenantA);
        transactionTemplate.executeWithoutResult(status -> tenantScopedTransactionAspect.applyTenantContext());
        TenantContext.clear();

        List<String> labels = jdbcTemplate.queryForList("select label from tenant_isolation_probe", String.class);

        assertThat(labels).isEmpty();
    }

    @Test
    void realTransactionalProxyAppliesTenantContextBeforeQueryExecutes() {
        TenantContext.set(tenantA);

        List<String> labels = probeQueryService.queryLabels();

        assertThat(labels).containsExactly("A row");
    }
}
```

`ProbeServiceConfig` and `ProbeQueryService` are deliberately **not** nested inside the test class
— each gets its own file, one clear responsibility per file, consistent with every other module
in this project. Write `backend/src/test/java/com/amansi/platform/tenancy/ProbeServiceConfig.java`:

```java
package com.amansi.platform.tenancy;

import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.jdbc.core.JdbcTemplate;

@TestConfiguration
class ProbeServiceConfig {

    @Bean
    ProbeQueryService probeQueryService(JdbcTemplate jdbcTemplate) {
        return new ProbeQueryService(jdbcTemplate);
    }
}
```

Write `backend/src/test/java/com/amansi/platform/tenancy/ProbeQueryService.java`:

```java
package com.amansi.platform.tenancy;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

class ProbeQueryService {

    private final JdbcTemplate jdbcTemplate;

    ProbeQueryService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @Transactional
    @TenantScoped
    public List<String> queryLabels() {
        return jdbcTemplate.queryForList("select label from tenant_isolation_probe", String.class);
    }
}
```

`spring.datasource.hikari.maximum-pool-size=1` forces the pool to reuse the exact same physical
connection across the sequential transactions in
`pooledConnectionReuseDoesNotLeakTenantContextBetweenTransactions` — this is what makes that test
an actual proof of transaction-scoping rather than a coincidence of connection pooling.
`realTransactionalProxyAppliesTenantContextBeforeQueryExecutes` is the test that actually
exercises Step 6's `@Order` relationship through a real Spring AOP proxy chain — every other test
in this file calls `tenantScopedTransactionAspect.applyTenantContext()` directly and therefore
cannot detect an ordering mistake between the tenant aspect and the transaction advisor.

- [ ] **Step 3: Run the test to verify it fails**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test -Dtest=TenantIsolationIntegrationTests`
Expected: FAIL — `TenantContext`, `TenantScopedTransactionAspect`, and the
`tenant_isolation_probe` table do not exist yet.

- [ ] **Step 4: Implement `TenantContext`**

Write `backend/src/main/java/com/amansi/platform/tenancy/TenantContext.java`:

```java
package com.amansi.platform.tenancy;

import com.amansi.sharedkernel.TenantId;

import java.util.Optional;

public final class TenantContext {

    private static final ThreadLocal<TenantId> CURRENT = new ThreadLocal<>();

    private TenantContext() {
    }

    public static void set(TenantId tenantId) {
        CURRENT.set(tenantId);
    }

    public static Optional<TenantId> current() {
        return Optional.ofNullable(CURRENT.get());
    }

    public static void clear() {
        CURRENT.remove();
    }
}
```

- [ ] **Step 5: Implement `MissingTenantContextException` and `@TenantScoped`**

Write `backend/src/main/java/com/amansi/platform/tenancy/MissingTenantContextException.java`:

```java
package com.amansi.platform.tenancy;

public class MissingTenantContextException extends RuntimeException {

    public MissingTenantContextException() {
        super("no tenant context set for a @TenantScoped operation");
    }
}
```

Write `backend/src/main/java/com/amansi/platform/tenancy/TenantScoped.java`:

```java
package com.amansi.platform.tenancy;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.METHOD)
public @interface TenantScoped {
}
```

- [ ] **Step 6: Implement `TenantScopedTransactionAspect` and its transaction-ordering config**

**Correction, found during this task's review (read before implementing):** an earlier version of
this step put `@Order(Ordered.HIGHEST_PRECEDENCE)` directly on the aspect and claimed this makes
it run *after* a transaction starts. That is backwards. In Spring AOP, a lower `@Order` value is
*higher* precedence and wraps *outermost* — its `@Before` advice runs *first*, before anything
nested inside it, including the `@Transactional` advisor if that advisor has a higher (i.e. less
precedent) order value, which is its default (`Ordered.LOWEST_PRECEDENCE`, since
`@EnableTransactionManagement` does not override it unless told to). Putting the tenant aspect at
`HIGHEST_PRECEDENCE` therefore made it the *outermost* wrapper, running `set_config` **before**
any transaction exists — the setting was applied on a throwaway implicit transaction and
discarded immediately, and the real `@TenantScoped @Transactional` method body ran with no tenant
context at all. This fails closed (RLS denies everything with no context set, so no cross-tenant
leak occurred), but the mechanism this whole task exists to deliver was completely inert.

The fix: give the **transaction advisor** an explicit high precedence, and leave the tenant
aspect at a numerically higher (i.e. lower-precedence, more-nested) order than that — so the
transaction advisor wraps outermost and the tenant aspect's `@Before` runs after the transaction
(and its bound connection) already exists.

Write `backend/src/main/java/com/amansi/platform/tenancy/TransactionManagementConfig.java`:

```java
package com.amansi.platform.tenancy;

import org.springframework.context.annotation.Configuration;
import org.springframework.core.Ordered;
import org.springframework.transaction.annotation.EnableTransactionManagement;

@Configuration
@EnableTransactionManagement(order = Ordered.HIGHEST_PRECEDENCE)
public class TransactionManagementConfig {
}
```

Write `backend/src/main/java/com/amansi/platform/tenancy/TenantScopedTransactionAspect.java`:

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
public class TenantScopedTransactionAspect {

    private final EntityManager entityManager;

    public TenantScopedTransactionAspect(EntityManager entityManager) {
        this.entityManager = entityManager;
    }

    @Before("@annotation(com.amansi.platform.tenancy.TenantScoped)")
    public void applyTenantContext() {
        var tenantId = TenantContext.current().orElseThrow(MissingTenantContextException::new);

        entityManager
            .createNativeQuery("select set_config('app.current_business_id', :businessId, true)")
            .setParameter("businessId", tenantId.value().toString())
            .getSingleResult();
    }
}
```

With the transaction advisor pinned to `Ordered.HIGHEST_PRECEDENCE` (the numeric minimum) and the
tenant aspect at `Ordered.HIGHEST_PRECEDENCE + 100` (a higher number, therefore lower precedence,
therefore more nested), the transaction advisor is now unambiguously the outer wrapper and the
tenant aspect's `@Before` unambiguously runs after the transaction begins. This relationship is
locked in by a real test in Step 2 below (`TenantScopedProbeService`) that goes through the actual
`@Transactional`+`@TenantScoped` proxy chain — not just by asserting the two `@Order` numbers are
different, since "different" alone doesn't guarantee which one ends up outermost.

- [ ] **Step 7: Write the Flyway migration for the probe table, its RLS policy, and grants**

Write `backend/src/main/resources/db/migration/V2__tenant_isolation_probe.sql`:

**Correction, found during review:** a bare `using (business_id = current_setting(..., true)::uuid)`
has two problems, both real, not theoretical. First, Postgres does not guarantee operand
evaluation order for `AND`, so a guard like `current_setting(...) <> '' and business_id = ...`
can still attempt (and fail) the cast even when the guard should short-circuit it — `CASE` is the
documented, guaranteed way to force evaluation order. Second, a policy declared without a
`FOR <command>` clause applies to all commands, and its `WITH CHECK` clause silently defaults to
the same expression as `USING` — so this same policy also gates `INSERT`/`UPDATE`, which the
Step 2 test's fixture setup must account for (already done above: fixture rows are seeded and
cleared through genuine tenant-scoped transactions, not unscoped inserts).

```sql
create extension if not exists pgcrypto;

create table tenant_isolation_probe (
    id uuid primary key,
    business_id uuid not null,
    label text not null
);

create index tenant_isolation_probe_business_id_idx on tenant_isolation_probe (business_id);

alter table tenant_isolation_probe enable row level security;
alter table tenant_isolation_probe force row level security;

create policy tenant_isolation_probe_isolation on tenant_isolation_probe
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

grant select, insert, update, delete on tenant_isolation_probe to amansi_app;
grant select, insert, update, delete on tenant_isolation_probe to amansi_admin;
```

`force row level security` is what stops this policy from silently becoming a no-op if the
table's owner ever changes (RLS is bypassed for a table's owner by default, even with `enable
row level security` set) — today Flyway (which owns this table) connects as `postgres` and the
app connects as the non-owner `amansi_app`, so this isn't a live gap, but every future module's
RLS-protected table should copy `force row level security` as part of this template, since an
owner change later would otherwise fail open with no error and no test failure.

The `CASE` expression is fail-closed in every state of `app.current_business_id`: **never set**
(`current_setting(..., true)` returns `NULL`; `NULL = ''` is `NULL`, not `TRUE`, so the `ELSE`
branch runs and evaluates `business_id = NULL::uuid`, which is also `NULL` — the row is hidden,
since RLS only shows rows where `USING` evaluates to `TRUE`); **set to a real tenant's UUID**
(exact equality, correct scoping); **reset to `''`** after a `set_config(..., true)` transaction
completes (the `WHEN` branch is `TRUE`, evaluates to `false` — hidden). There is no branch that
returns `TRUE` without a matching `business_id`.

`amansi_app` and `amansi_admin` already exist by the time this migration runs — they were
created by the Postgres init script (Task 1 Step 6) before Flyway (or anything else) connected.
This migration only needs to grant privileges on the table it owns, not create the roles.

- [ ] **Step 8: Run the test to verify it passes**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test -Dtest=TenantIsolationIntegrationTests`
Expected: PASS — all five tests green (`queryWithoutTenantContextReturnsNoRows`,
`queryOnAPristineConnectionNeverGivenTenantContextReturnsNoRows`, `queryScopedToTenantAOnlyReturnsTenantARows`,
the corrected `pooledConnectionReuseDoesNotLeakTenantContextBetweenTransactions`, and
`realTransactionalProxyAppliesTenantContextBeforeQueryExecutes`), proving both the RLS policy and
the AOP ordering from Step 6 actually work end to end, not just that the happy path looks right.

- [ ] **Step 9: Run the full suite to verify nothing broke**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test`
Expected: PASS.

- [ ] **Step 10: Commit**

```bash
cd /Users/mac/Desktop/amansi/backend
git add -A
git commit -m "feat: add transaction-scoped tenant context and RLS enforcement"
```

---

## Task 5: Admin bypass database role

**Files:**
- Create: `backend/src/main/java/com/amansi/platform/tenancy/AdminDataSourceConfig.java`
- Create: `backend/src/test/java/com/amansi/platform/tenancy/AdminBypassIntegrationTests.java`

**Interfaces:**
- Consumes: the `tenant_isolation_probe` table and RLS policy (Task 4); the `amansi_admin` role
  (already created by the Task 1 Step 6 init script — no new role-creation SQL needed here).
- Produces: an `adminJdbcTemplate` bean (qualified `@Qualifier("adminJdbcTemplate")`) that only
  the future `platformadmin` module's infrastructure layer is permitted to inject — enforced by
  code review convention for now (`docs/MULTI_TENANCY.md` §6 notes the audit-logging
  requirement, which is implemented alongside the real platform-admin module in a future plan,
  not here).

- [ ] **Step 1: Write the failing admin-bypass test**

Write `backend/src/test/java/com/amansi/platform/tenancy/AdminBypassIntegrationTests.java`:

```java
package com.amansi.platform.tenancy;

import com.amansi.sharedkernel.TenantId;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class AdminBypassIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @DynamicPropertySource
    static void datasourceProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
    }

    @Autowired
    JdbcTemplate jdbcTemplate;

    @Autowired
    @Qualifier("adminJdbcTemplate")
    JdbcTemplate adminJdbcTemplate;

    @Test
    void adminRoleSeesRowsAcrossAllTenantsWithoutAnyTenantContextSet() {
        TenantContext.clear();
        var tenantA = TenantId.generate();
        adminJdbcTemplate.update(
            "insert into tenant_isolation_probe (id, business_id, label) values (gen_random_uuid(), ?, 'admin-visible row')",
            tenantA.value());

        List<String> asApp = jdbcTemplate.queryForList("select label from tenant_isolation_probe", String.class);
        List<String> asAdmin = adminJdbcTemplate.queryForList("select label from tenant_isolation_probe", String.class);

        assertThat(asApp).isEmpty();
        assertThat(asAdmin).contains("admin-visible row");

        adminJdbcTemplate.update("delete from tenant_isolation_probe");
    }
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test -Dtest=AdminBypassIntegrationTests`
Expected: FAIL — no `adminJdbcTemplate` bean exists yet.

- [ ] **Step 3: Implement the second `JdbcTemplate` bean bound to the admin role**

Write `backend/src/main/java/com/amansi/platform/tenancy/AdminDataSourceConfig.java`:

```java
package com.amansi.platform.tenancy;

import com.zaxxer.hikari.HikariDataSource;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.jdbc.DataSourceProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.jdbc.core.JdbcTemplate;

import javax.sql.DataSource;

@Configuration
public class AdminDataSourceConfig {

    @Bean
    public DataSource adminDataSource(DataSourceProperties properties,
                                       @Value("${amansi.admin-datasource.username}") String username,
                                       @Value("${amansi.admin-datasource.password}") String password) {
        var dataSource = new HikariDataSource();
        dataSource.setJdbcUrl(properties.getUrl());
        dataSource.setUsername(username);
        dataSource.setPassword(password);
        dataSource.setPoolName("amansi-admin-pool");
        return dataSource;
    }

    @Bean
    @Qualifier("adminJdbcTemplate")
    public JdbcTemplate adminJdbcTemplate(@Qualifier("adminDataSource") DataSource adminDataSource) {
        return new JdbcTemplate(adminDataSource);
    }
}
```

`properties.getUrl()` resolves whatever `spring.datasource.url` is bound to at runtime — the
static `application.yml` value in production/local-dev, or the `@DynamicPropertySource`-injected
Testcontainers URL in tests — so this bean works correctly in both without any test-specific
branching.

- [ ] **Step 4: Run the test to verify it passes**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test -Dtest=AdminBypassIntegrationTests`
Expected: PASS.

- [ ] **Step 5: Run the full suite to verify nothing broke**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test`
Expected: PASS — Tasks 1–5 all green.

- [ ] **Step 6: Commit**

```bash
cd /Users/mac/Desktop/amansi/backend
git add -A
git commit -m "feat: add separate admin bypass database role and datasource"
```

---

## Task 6: API error conventions (ProblemDetail)

**Files:**
- Create: `backend/src/main/java/com/amansi/platform/api/DomainException.java`
- Create: `backend/src/main/java/com/amansi/platform/api/ResourceNotFoundException.java`
- Create: `backend/src/main/java/com/amansi/platform/api/GlobalExceptionHandler.java`
- Create: `backend/src/main/java/com/amansi/platform/api/package-info.java`
- Create: `backend/src/main/java/com/amansi/platform/api/DiagnosticController.java`
- Create: `backend/src/test/java/com/amansi/platform/api/GlobalExceptionHandlerTests.java`

**Interfaces:**
- Produces: `DomainException`, `ResourceNotFoundException` as the base exception types every
  future module's application layer throws; `GlobalExceptionHandler` maps them to RFC 7807
  `ProblemDetail` responses automatically for every controller in every module.

- [ ] **Step 1: Write `package-info.java`**

Write `backend/src/main/java/com/amansi/platform/api/package-info.java`:

```java
@org.jspecify.annotations.NullMarked
package com.amansi.platform.api;
```

- [ ] **Step 2: Write the failing test**

Write `backend/src/test/java/com/amansi/platform/api/GlobalExceptionHandlerTests.java`:

```java
package com.amansi.platform.api;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@Testcontainers
@SpringBootTest
@AutoConfigureMockMvc
class GlobalExceptionHandlerTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @DynamicPropertySource
    static void datasourceProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
    }

    @Autowired
    MockMvc mockMvc;

    @Test
    void domainExceptionMapsToUnprocessableEntityProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/domain-error"))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.title").value("Domain Rule Violated"))
            .andExpect(jsonPath("$.detail").value("simulated domain rule violation"));
    }

    @Test
    void resourceNotFoundExceptionMapsToNotFoundProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/not-found"))
            .andExpect(status().isNotFound())
            .andExpect(jsonPath("$.title").value("Resource Not Found"));
    }
}
```

- [ ] **Step 3: Run the test to verify it fails**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test -Dtest=GlobalExceptionHandlerTests`
Expected: FAIL — `/diagnostics/*` endpoints don't exist.

- [ ] **Step 4: Implement the exception types**

Write `backend/src/main/java/com/amansi/platform/api/DomainException.java`:

```java
package com.amansi.platform.api;

public class DomainException extends RuntimeException {

    public DomainException(String message) {
        super(message);
    }
}
```

Write `backend/src/main/java/com/amansi/platform/api/ResourceNotFoundException.java`:

```java
package com.amansi.platform.api;

public class ResourceNotFoundException extends RuntimeException {

    public ResourceNotFoundException(String message) {
        super(message);
    }
}
```

- [ ] **Step 5: Implement `GlobalExceptionHandler`**

Write `backend/src/main/java/com/amansi/platform/api/GlobalExceptionHandler.java`:

```java
package com.amansi.platform.api;

import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(DomainException.class)
    public ProblemDetail handleDomainException(DomainException exception) {
        var problemDetail = ProblemDetail.forStatusAndDetail(
            HttpStatus.UNPROCESSABLE_ENTITY, exception.getMessage());
        problemDetail.setTitle("Domain Rule Violated");
        return problemDetail;
    }

    @ExceptionHandler(ResourceNotFoundException.class)
    public ProblemDetail handleResourceNotFound(ResourceNotFoundException exception) {
        var problemDetail = ProblemDetail.forStatusAndDetail(
            HttpStatus.NOT_FOUND, exception.getMessage());
        problemDetail.setTitle("Resource Not Found");
        return problemDetail;
    }
}
```

- [ ] **Step 6: Implement the diagnostic controller used only by the test above**

Write `backend/src/main/java/com/amansi/platform/api/DiagnosticController.java`:

```java
package com.amansi.platform.api;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
class DiagnosticController {

    @GetMapping("/diagnostics/domain-error")
    void domainError() {
        throw new DomainException("simulated domain rule violation");
    }

    @GetMapping("/diagnostics/not-found")
    void notFound() {
        throw new ResourceNotFoundException("simulated missing resource");
    }
}
```

- [ ] **Step 7: Run the test to verify it passes**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test -Dtest=GlobalExceptionHandlerTests`
Expected: PASS.

- [ ] **Step 8: Run the full suite**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test`
Expected: PASS.

- [ ] **Step 9: Commit**

```bash
cd /Users/mac/Desktop/amansi/backend
git add -A
git commit -m "feat: add RFC 7807 ProblemDetail error conventions"
```

---

## Task 7: Module schema baseline

**Files:**
- Create: `backend/src/main/resources/db/migration/V3__module_schemas.sql`
- Create: `backend/src/test/java/com/amansi/platform/tenancy/ModuleSchemaMigrationTests.java`

**Interfaces:**
- Produces: 13 Postgres schemas (one per data-owning module) that every future module's Flyway
  migrations and JPA `@Table(schema = "...")` mappings target, per
  `docs/IMPLEMENTATION_BLUEPRINT.md` §6.1.

- [ ] **Step 1: Write the failing test**

Write `backend/src/test/java/com/amansi/platform/tenancy/ModuleSchemaMigrationTests.java`:

```java
package com.amansi.platform.tenancy;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class ModuleSchemaMigrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @DynamicPropertySource
    static void datasourceProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
    }

    @Autowired
    JdbcTemplate jdbcTemplate;

    @Test
    void everyDataOwningModuleHasItsOwnSchema() {
        List<String> schemas = jdbcTemplate.queryForList(
            "select nspname from pg_catalog.pg_namespace where nspname = any(?)",
            String.class,
            (Object) new String[]{
                "customeridentity", "driveridentity", "tenancy", "platformadmin", "catalog",
                "cartordering", "paymentscommission", "deliverydispatch", "promotions",
                "reviews", "notifications", "chat", "addressesgeo"
            });

        assertThat(schemas).containsExactlyInAnyOrder(
            "customeridentity", "driveridentity", "tenancy", "platformadmin", "catalog",
            "cartordering", "paymentscommission", "deliverydispatch", "promotions",
            "reviews", "notifications", "chat", "addressesgeo");
    }

    @Test
    void appRoleHasNoUsagePrivilegeOnThePlatformAdminSchema() {
        Boolean canUse = jdbcTemplate.queryForObject(
            "select has_schema_privilege('amansi_app', 'platformadmin', 'usage')", Boolean.class);

        assertThat(canUse).isFalse();
    }
}
```

**Correction, found during review:** the query above uses `pg_catalog.pg_namespace`, not
`information_schema.schemata`. This matters, not just style: `information_schema.schemata` is
privilege-filtered — it only lists schemas the querying role has `USAGE`/`CREATE` on, or owns.
Since this test queries as `amansi_app` and `platformadmin` is deliberately owned by
`amansi_admin` only, a version of this test using `information_schema.schemata` can **never**
see `platformadmin` without granting `amansi_app` broader access than it should ever have — which
is exactly the mistake made and caught during this task's first implementation (see the
Self-Review Notes at the end of this document). `pg_catalog.pg_namespace` lists every schema's
name regardless of the querying role's privileges (schema *existence* is not privilege-gated in
Postgres, only access to objects within a schema is), so this version proves the same thing
without requiring any grant beyond what's already correct. The second test,
`appRoleHasNoUsagePrivilegeOnThePlatformAdminSchema`, exists specifically so that if a future
change ever re-introduces that grant, this suite fails immediately instead of the boundary
silently eroding again.

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test -Dtest=ModuleSchemaMigrationTests`
Expected: FAIL — none of the 13 schemas exist yet, and the app role's lack of `platformadmin`
usage can't yet be verified either way since the schema doesn't exist.

- [ ] **Step 3: Write the migration**

Write `backend/src/main/resources/db/migration/V3__module_schemas.sql`:

```sql
create schema if not exists customeridentity authorization amansi_app;
create schema if not exists driveridentity authorization amansi_app;
create schema if not exists tenancy authorization amansi_app;
create schema if not exists platformadmin authorization amansi_admin;
create schema if not exists catalog authorization amansi_app;
create schema if not exists cartordering authorization amansi_app;
create schema if not exists paymentscommission authorization amansi_app;
create schema if not exists deliverydispatch authorization amansi_app;
create schema if not exists promotions authorization amansi_app;
create schema if not exists reviews authorization amansi_app;
create schema if not exists notifications authorization amansi_app;
create schema if not exists chat authorization amansi_app;
create schema if not exists addressesgeo authorization amansi_app;

grant usage on schema customeridentity, driveridentity, tenancy, catalog, cartordering,
    paymentscommission, deliverydispatch, promotions, reviews, notifications, chat, addressesgeo
    to amansi_app;
grant usage on schema platformadmin to amansi_admin;
```

Platform Admin's cross-tenant read access to every other module's schema
(`docs/MULTI_TENANCY.md` §6) is deliberately **not** granted here as a blanket `usage` grant —
it is implemented per-schema, explicitly, alongside each real module in its own future plan, so
each grant is a reviewable, intentional decision rather than a default.

- [ ] **Step 4: Run the test to verify it passes**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test -Dtest=ModuleSchemaMigrationTests`
Expected: PASS.

- [ ] **Step 5: Run the full suite**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test`
Expected: PASS.

- [ ] **Step 6: Commit**

```bash
cd /Users/mac/Desktop/amansi/backend
git add -A
git commit -m "feat: add per-module Postgres schema baseline migration"
```

---

## Task 8: Local development infrastructure (PostGIS + Redis via Docker Compose)

**Files:**
- Create: `backend/docker-compose.yml`
- Create: `backend/src/main/resources/db/migration/V4__postgis.sql`

**Interfaces:**
- Produces: a `docker compose up -d` local stack (Postgres+PostGIS on 5432, Redis on 6379) that
  Task 9's containerized backend and every future module's local development connects to. Uses
  the same `db-init/roles.sql` bootstrap as the Testcontainers tests (Task 1 Step 6).

- [ ] **Step 1: Write `docker-compose.yml`**

Write `backend/docker-compose.yml`:

```yaml
services:
  postgres:
    image: postgis/postgis:18-3.6-alpine
    container_name: amansi-postgres
    environment:
      POSTGRES_DB: amansi
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
    ports:
      - "5432:5432"
    volumes:
      - amansi_postgres_data:/var/lib/postgresql
      - ./src/test/resources/db-init/roles.sql:/docker-entrypoint-initdb.d/01-roles.sql:ro
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 10s
      timeout: 5s
      retries: 5

  redis:
    image: redis:8-alpine
    container_name: amansi-redis
    ports:
      - "6379:6379"
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5

volumes:
  amansi_postgres_data:
```

(The volume mounts at `/var/lib/postgresql`, not `/var/lib/postgresql/data` — PostgreSQL 18+
official images changed the default data directory layout; mounting the old path silently loses
data on container recreation. The init script mount reuses Task 1's
`src/test/resources/db-init/roles.sql` verbatim — one file, two consumers, no duplication.)

- [ ] **Step 2: Enable the PostGIS extension via migration**

Write `backend/src/main/resources/db/migration/V4__postgis.sql`:

```sql
create extension if not exists postgis;
```

- [ ] **Step 3: Bring up the stack and verify manually**

```bash
cd /Users/mac/Desktop/amansi/backend
docker compose up -d
docker compose ps
```

Expected: both `amansi-postgres` and `amansi-redis` show `healthy` within ~30 seconds.

- [ ] **Step 4: Run the app once against the compose stack to apply migrations, then verify PostGIS**

```bash
cd /Users/mac/Desktop/amansi/backend
./mvnw -q spring-boot:run &
sleep 15
docker compose exec postgres psql -U postgres -d amansi -c "select postgis_version();"
kill %1
```

Expected: PASS — a PostGIS version string is printed, e.g. `3.6 USE_GEOS=1 USE_PROJ=1 USE_STATS=1`.

- [ ] **Step 5: Tear down**

```bash
cd /Users/mac/Desktop/amansi/backend
docker compose down
```

- [ ] **Step 6: Commit**

```bash
cd /Users/mac/Desktop/amansi/backend
git add -A
git commit -m "feat: add docker-compose local dev stack with PostGIS and Redis"
```

---

## Task 9: Containerized backend build and health endpoint

**Files:**
- Create: `backend/Dockerfile`
- Create: `backend/.dockerignore`
- Create: `backend/src/test/java/com/amansi/platform/HealthEndpointTests.java`

**Interfaces:**
- Produces: a portable Docker image (per `docs/IMPLEMENTATION_BLUEPRINT.md` §13.1 — "plain Docker
  image, not Railway-specific build magic") and a verified `/actuator/health` endpoint reporting
  `db` and `redis` component status, which Railway's deployment health check will use later.

- [ ] **Step 1: Write the failing health test**

Write `backend/src/test/java/com/amansi/platform/HealthEndpointTests.java`:

```java
package com.amansi.platform;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@Testcontainers
@SpringBootTest
@AutoConfigureMockMvc
class HealthEndpointTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @Container
    static GenericContainer<?> redis = new GenericContainer<>(DockerImageName.parse("redis:8-alpine"))
        .withExposedPorts(6379);

    @DynamicPropertySource
    static void connectionProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
        registry.add("spring.data.redis.host", redis::getHost);
        registry.add("spring.data.redis.port", () -> redis.getMappedPort(6379));
    }

    @Autowired
    MockMvc mockMvc;

    @Test
    void healthEndpointReportsDatabaseAndRedisAsUp() throws Exception {
        mockMvc.perform(get("/actuator/health"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("UP"))
            .andExpect(jsonPath("$.components.db.status").value("UP"))
            .andExpect(jsonPath("$.components.redis.status").value("UP"));
    }
}
```

- [ ] **Step 2: Run the test to verify it fails or passes**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test -Dtest=HealthEndpointTests`
Expected: this may already PASS, since Actuator auto-configures both the DB and Redis health
indicators from beans that exist since Task 1/5 — if so, this step's purpose is confirming that,
not fixing anything. If either component is `DOWN` or absent, proceed to Step 3.

- [ ] **Step 3: Fix forward if `db` or `redis` is reported `DOWN` or absent**

If `db` is missing: confirm `spring-boot-starter-actuator` and `spring-boot-starter-data-jpa` are
both present in `pom.xml` (they are, from Task 1) — the DB health indicator is auto-configured
from the primary `DataSource` bean with no extra code needed.

If `redis` is missing: confirm `spring.data.redis.host`/`port` resolve correctly in this test's
`@DynamicPropertySource` block (Step 1) and that `management.health.redis.enabled` is not
explicitly disabled anywhere in `application.yml`.

Re-run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test -Dtest=HealthEndpointTests`
Expected: PASS.

- [ ] **Step 4: Write the Dockerfile**

Write `backend/Dockerfile`:

```dockerfile
FROM eclipse-temurin:21-jdk AS build
WORKDIR /workspace
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
RUN ./mvnw -q dependency:go-offline
COPY src/ src/
RUN ./mvnw -q package -DskipTests

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /workspace/target/backend-0.1.0-SNAPSHOT.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
```

- [ ] **Step 5: Write `.dockerignore`**

Write `backend/.dockerignore`:

```
target/
.idea/
*.iml
.git/
```

- [ ] **Step 6: Build the image and verify it starts against the compose stack**

```bash
cd /Users/mac/Desktop/amansi/backend
docker build -t amansi-backend:local .
docker compose up -d
docker run --rm -d --name amansi-backend-smoketest \
  --network backend_default \
  -e SPRING_DATASOURCE_URL=jdbc:postgresql://postgres:5432/amansi \
  -e SPRING_FLYWAY_URL=jdbc:postgresql://postgres:5432/amansi \
  -e SPRING_DATA_REDIS_HOST=redis \
  -p 8080:8080 \
  amansi-backend:local
sleep 15
curl -sf http://localhost:8080/actuator/health
docker stop amansi-backend-smoketest
docker compose down
```

Expected: the `curl` prints a JSON body with `"status":"UP"`. If the Docker Compose network name
differs from `backend_default`, run `docker network ls` to find the actual generated name and
substitute it.

- [ ] **Step 7: Run the full Maven test suite one more time**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q test`
Expected: PASS — every test from Tasks 1–9 green.

- [ ] **Step 8: Commit**

```bash
cd /Users/mac/Desktop/amansi/backend
git add -A
git commit -m "feat: add Dockerfile and verify containerized health endpoint"
```

---

## Task 10: README and CI pipeline

**Files:**
- Create: `backend/README.md`
- Create: `backend/.github/workflows/backend-ci.yml`

**Interfaces:**
- Produces: documented local setup steps and a CI pipeline that runs on every push/PR, enforcing
  the quality gates from `docs/IMPLEMENTATION_BLUEPRINT.md` §12 (build, test, Modulith boundary
  verification — the last one is already inside `./mvnw test` via `ModularityTests`, so there is
  no separate CI step needed for it).

- [ ] **Step 1: Write `README.md`**

Write `backend/README.md`:

```markdown
# Amansi Backend

Spring Boot 4 / Spring Modulith modular monolith. See `../docs/ARCHITECTURE.md` and
`../docs/IMPLEMENTATION_BLUEPRINT.md` for the full design.

## Prerequisites

- Java 21
- Docker (for Testcontainers-based tests and local Postgres/Redis)

## Local development

Start dependencies:

    docker compose up -d

Run the app:

    ./mvnw spring-boot:run

Run tests (each test class starts its own ephemeral Testcontainers Postgres, independent of the
compose stack above):

    ./mvnw test

## Database roles

Two Postgres roles back every environment: `amansi_app` (RLS-restricted, used by every module
except Platform Admin) and `amansi_admin` (RLS-bypass, used only by the Platform Admin module).
Both are created by `src/test/resources/db-init/roles.sql`, run automatically as a Postgres init
script by both Testcontainers and docker-compose — never by a Flyway migration, since the app's
own datasource depends on `amansi_app` already existing before it can connect.

## Module boundaries

Every top-level package under `com.amansi` is a Spring Modulith module. `ModularityTests`
verifies no illegal cross-module access and no cycles on every test run — this is a required,
not optional, part of the test suite.
```

- [ ] **Step 2: Write the CI workflow**

Write `backend/.github/workflows/backend-ci.yml`:

```yaml
name: backend-ci

on:
  push:
    paths:
      - "backend/**"
  pull_request:
    paths:
      - "backend/**"

jobs:
  build-and-test:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: backend
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "21"
          cache: maven
      - run: ./mvnw -B verify
```

- [ ] **Step 3: Verify the workflow file is valid YAML**

Run: `cd /Users/mac/Desktop/amansi/backend && python3 -c "import yaml; yaml.safe_load(open('.github/workflows/backend-ci.yml'))" && echo "valid yaml"`
Expected: prints `valid yaml`.

- [ ] **Step 4: Run the full local suite one final time**

Run: `cd /Users/mac/Desktop/amansi/backend && ./mvnw -q verify`
Expected: PASS — `verify` runs the full test suite (equivalent to `test` here since no separate
integration-test phase binding was added).

- [ ] **Step 5: Commit**

```bash
cd /Users/mac/Desktop/amansi/backend
git add -A
git commit -m "docs: add backend README and CI workflow"
```

---

## Self-Review Notes

- **Spec coverage:** `docs/ARCHITECTURE.md` §1–§10 (layering, module map, Shared Kernel, tech
  stack, auth architecture placeholder, multi-tenancy enforcement) are covered by Tasks 1–7.
  `docs/IMPLEMENTATION_BLUEPRINT.md` §6.1 (schema-per-module, transaction-scoped RLS, admin role)
  is covered by Tasks 4, 5, 7. §13.1 (Railway/Vercel-ready Docker image, PostGIS) is covered by
  Tasks 8–9. §12 (testing strategy, CI gates) is covered by Task 10 and the Modulith test in
  Task 2. Authentication (`docs/ARCHITECTURE.md` §8), the 12 real business modules' domain logic,
  observability/resilience (`docs/IMPLEMENTATION_BLUEPRINT.md` §7), and WebSocket real-time
  infrastructure are **deliberately out of scope** — each belongs to its own future plan once
  this foundation is reviewed.
- **Database role bootstrapping conflict, found and resolved during controller pre-flight
  review (before Task 1 was dispatched):** the original draft of this plan used
  `@ServiceConnection` on a default `PostgreSQLContainer` in every integration test and created
  `amansi_app`/`amansi_admin` via a Flyway migration. This does not work: `@ServiceConnection`
  wires the primary datasource to the container's own default credentials (not a role a
  migration creates later), and a Flyway-created role the app's own datasource depends on is a
  bootstrapping cycle. Fixed by moving role creation to a Postgres init script
  (`src/test/resources/db-init/roles.sql`, shared by Testcontainers `.withInitScript(...)` and
  docker-compose's `docker-entrypoint-initdb.d`) and replacing `@ServiceConnection` with explicit
  `@DynamicPropertySource` wiring throughout, so the primary datasource and Flyway can use
  different roles against the same dynamically-ported container. This is reflected in the
  Global Constraints and in every affected task (1, 4, 5, 6, 7, 9) above — it is not a residual
  risk, it is already corrected in the plan text.
- **Open items surfaced during planning, resolved before dispatch:** whether `backend/` becomes
  part of a single monorepo git history or keeps its own repo — resolved: its own repo, matching
  the sibling `admin-panel`/`vendor-pane`/`apps` pattern, confirmed with the Project Owner.
- **AOP ordering inversion in Task 4, found during that task's review (not caught before
  dispatch):** the original Step 6 put `@Order(Ordered.HIGHEST_PRECEDENCE)` directly on
  `TenantScopedTransactionAspect` and claimed this makes it run inside the `@Transactional`
  advisor. That is backwards — lower `@Order` values wrap outermost in Spring AOP, so the tenant
  aspect ran *before* any transaction existed, and `set_config(..., true)` was discarded
  immediately, making the entire mechanism inert (fail-closed, not a data leak, but non-
  functional). Fixed by pinning the transaction advisor itself to `HIGHEST_PRECEDENCE` via a new
  `TransactionManagementConfig` and moving the tenant aspect to a numerically higher (lower-
  precedence, more nested) order, plus a new test
  (`realTransactionalProxyAppliesTenantContextBeforeQueryExecutes`) that exercises the real
  `@Transactional`+`@TenantScoped` proxy chain end to end — the only test in the suite that could
  have caught this, since every other test called the aspect's method directly. Also found in the
  same review and fixed in the plan text: the pooled-connection-reuse test was vacuous (it
  overwrote the "leaked" value with a second tenant's context before observing anything, so it
  would pass identically under a session-scoped, non-transaction-scoped `set_config`); a coverage
  gap for the GUC's true "never touched" `NULL` state; and a missing `force row level security`
  on the RLS-protected table (latent fail-open if the table's owner ever changes). All four are
  corrected in Task 4's text above, not left as residual risk.
- **Second-order correction to the same task's fix, found during the fix round's own re-review:**
  the first attempt at closing the "never touched NULL" coverage gap above used
  `reset app.current_business_id` on the shared, already-touched pooled connection
  (`maximum-pool-size=1`), and was itself wrong — empirically verified against a real Postgres 18
  instance that an explicit `RESET` on a custom placeholder GUC that has ever been set on that
  connection returns `''` again, never `NULL`, so that test silently re-tested the same branch as
  `queryWithoutTenantContextReturnsNoRows` and gave false confidence. Corrected in Task 4 Step 2
  to open a genuinely new `DriverManager` connection (bypassing the shared HikariCP pool
  entirely) for that one test, which is the only way to observe a connection that has truly never
  called `set_config` for this GUC.
- **Test design defect in Task 7, found during that task's review:** the original Step 1 test
  queried `information_schema.schemata` (as the `amansi_app` role) to confirm all 13 schemas
  exist. That view is privilege-filtered — a role only sees schemas it has `USAGE`/`CREATE` on or
  owns — so this test could structurally never see `platformadmin` (deliberately owned by
  `amansi_admin` only) without widening `amansi_app`'s grants. The first implementation attempt
  hit exactly this wall and "fixed" it by adding `platformadmin` to `amansi_app`'s `usage` grant
  in the migration itself — silently re-opening the tenant/admin boundary Tasks 4-5 established,
  as an unreviewed side effect of making a test pass, not a decision. The grant exposed no admin
  data directly (schema `USAGE` alone grants no table access), but it pre-opened the schema gate
  that otherwise blocks Postgres's PUBLIC-by-default `EXECUTE` on functions and `USAGE` on types
  inside `platformadmin` — the same fail-open shape as Task 5's bug, just one layer further out.
  Corrected in Task 7 Step 1: the test now queries `pg_catalog.pg_namespace` (schema *existence*
  is not privilege-gated in Postgres, only access to objects within a schema is, so this proves
  the same thing without needing any grant), and a second test now explicitly asserts
  `amansi_app` has no `usage` privilege on `platformadmin`, so this exact regression fails loudly
  if it ever recurs rather than needing a human to notice a stray schema name in a migration.
- **Cross-task container image gap, found during Task 8's review:** Task 8 adds a Flyway
  migration enabling the PostGIS extension. Flyway runs every migration in
  `db/migration` against whatever Postgres instance a test's Spring context connects to, so this
  migration now runs during every earlier task's Testcontainers-based tests too, not just Task
  8's own. Every earlier task (1, 4, 5, 6, 7) specified `postgres:18-alpine` (no PostGIS binaries
  installed) as its container image, which made `create extension if not exists postgis` fail
  during those tests' context startup once Task 8 landed. Corrected globally (Global Constraints
  above, and Tasks 1/4/5/6/7/9's container declarations): every Testcontainers-based test now uses
  `postgis/postgis:18-3.6-alpine` via `DockerImageName...asCompatibleSubstituteFor("postgres")`
  (a bare string image name is rejected by Testcontainers' `PostgreSQLContainer`, which validates
  the image is a recognized Postgres-compatible one unless told otherwise). This was applied to
  the plan text for all affected tasks and to the already-committed test files for Tasks 1, 4, 5,
  6, and 7 as a single follow-up fix, reviewed the same as any other task.
