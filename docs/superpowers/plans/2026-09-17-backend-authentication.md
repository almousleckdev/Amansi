# Backend Authentication Module Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement real, working Customer and Driver authentication in the backend — phone+OTP
for both, plus Google and Apple Sign-In for Customer — with identity separation enforced at the
API boundary via JWT claims, not left to client-side discipline.

**Architecture:** `identity-infrastructure` is a shared technical service (OTP issuance/
verification, Google/Apple ID-token verification, JWT/refresh-token issuance) with no aggregate
of its own. `customer-identity` and `driver-identity` are separate Spring Modulith modules, each
owning its own aggregate (`CustomerAccount`, `DriverAccount`) and its own REST endpoints, calling
into `identity-infrastructure`'s services but never sharing a database table or session concept
with each other. Domain aggregates stay framework-free (Clean Architecture: domain depends on
nothing outside itself); JPA entities and repository implementations live in each module's
`infrastructure` package and map to/from the domain aggregate.

**Tech Stack:** Spring Boot 4.1 / Java 21 (already in place), Spring Security (new), Nimbus JOSE
+ JWT (`com.nimbusds:nimbus-jose-jwt`, new) for JWT issuance/validation and JWKS-based Google/
Apple ID-token verification, Redis (already available via `spring-boot-starter-data-redis`) for
OTP codes, rate-limit counters, and refresh-token storage, PostgreSQL/Flyway (already in place).

**Spec:** `docs/superpowers/specs/2026-09-17-backend-authentication-design.md` — read this in
full before starting; it has the approved flow diagrams, token claim shapes, and rationale this
plan implements. This plan refines two details beyond the spec, both consistent with its intent:
(1) the spec's 7 named exception types are consolidated into 4 generic, reusable ones living
alongside the existing `DomainException`/`ResourceNotFoundException` in `com.amansi.platform.api`
— `RateLimitedException` (429), `ExpiredResourceException` (410), `InvalidCredentialsException`
(401), `AccountNotApprovedException` (403) — matching the codebase's existing single shared
`GlobalExceptionHandler` convention rather than introducing per-module exception handling; (2) no
dedicated migration-only test is added — the new tables are implicitly verified by every
integration test in Tasks 8 and 11 onward, which insert/query rows through them, consistent with
how `V4`–`V6` were never given their own dedicated migration test either.

## Global Constraints

- **Amendment discovered during Task 3 execution, applies to every remaining task:** every
  `@SpringBootTest`-annotated integration test in this plan relies on the test-classpath JWT
  secret default added in Task 1 (`src/test/resources/config/application.yml`) — never pass
  `properties = "amansi.security.jwt-secret=" + "..."` as an annotation attribute. This was the
  plan's original (wrong) pattern; `"a".repeat(32)` is not a Java compile-time constant, so it
  cannot appear inside an annotation element, and every such usage has already been removed from
  this plan's text. Every `@SpringBootTest` in this plan whose class body needs a valid secret at
  all already gets one automatically from Task 1's global test config — plain `@SpringBootTest`
  with no `properties` attribute is correct everywhere in this plan.
- **Second amendment, also discovered during Task 3:** `@SpringBootTest` boots the full
  application context, which includes JPA/datasource auto-configuration — this needs a reachable
  real Postgres even for a test that never touches a repository, or context startup fails/hangs.
  Every `@SpringBootTest`-annotated integration test in this plan must pair a `PostgreSQLContainer`
  (the same `postgis/postgis:18-3.6-alpine` + `db-init/roles.sql` + datasource/flyway
  dynamic-properties pattern used throughout this plan and the existing codebase) alongside
  whatever else it needs (Redis, WireMock) — this has been corrected in every remaining task's
  test below; Task 4's `TokenServiceIntegrationTests`, Task 5's two ID-token verifier tests, and
  Task 6's `ActorTypeAuthenticationFilterIntegrationTests` are the ones that were missing it.
- No comments in any source file. No `Co-Authored-By: Claude` or any AI-attribution trailer in
  any commit message — see `CLAUDE.md`'s Git Conventions section, this is a hard rule.
- Domain aggregates (`CustomerAccount`, `DriverAccount`) have zero imports from `jakarta.persistence`,
  Spring, or any other framework — pure Java records/classes with factory methods and behavior
  methods. JPA entities are separate classes in each module's `infrastructure` package.
- Every module's REST controllers return DTOs, never the domain aggregate directly.
- OTP codes are never returned in any HTTP response, including in dev — the log line is the only
  place a dev-mode code appears, keeping the API contract identical to what a real SMS provider
  integration will look like later.
- Rate limits and TTLs are exactly as specified per-task below — do not invent different values.
- Every database-dependent or Redis-dependent test uses a real Testcontainers instance — no
  mocked `RedisTemplate`, no mocked `EntityManager`/repository. The one legitimate mock in this
  plan is a WireMock-stubbed JWKS HTTP endpoint for Google/Apple verifier tests (an external
  third party's key-serving endpoint, not our own logic).
- `identity-infrastructure` never imports anything from `customer-identity` or `driver-identity`,
  and vice versa — only the two identity modules import from `identity-infrastructure`'s public
  (non-`internal`) API, per Spring Modulith's default module visibility rules already governing
  this codebase.
- New Postgres tables are created in the schema Flyway migration `V3__module_schemas.sql`
  already granted to `amansi_app` (`customeridentity`, `driveridentity`) — every new migration
  still needs its own explicit `grant select, insert, update, delete ... to amansi_app`, since
  migrations run as the `postgres` superuser and object ownership doesn't follow schema
  authorization automatically (see `V5__event_publication_grants_and_types.sql` for the existing
  precedent).
- Follow existing file/package conventions exactly: `package-info.java` per layer with
  `@org.jspecify.annotations.NullMarked`, `OncePerRequestFilter` for request-scoped filters
  (mirrors `TenantContextFilter`), `ProblemDetail`-based error responses (mirrors
  `GlobalExceptionHandler`), Testcontainers with `postgis/postgis:18-3.6-alpine` via
  `DockerImageName.parse(...).asCompatibleSubstituteFor("postgres")` for any Postgres-backed test.

---

## Task 1: JWT signing config, Redis config, module visibility, and pom.xml dependencies

**Files:**
- Modify: `backend/pom.xml`
- Modify: `backend/src/main/java/com/amansi/identityinfrastructure/package-info.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/AmansiSecurityProperties.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/RedisConfig.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/SecurityConfig.java`
- Create: `backend/src/test/resources/config/application.yml`
- Modify: `backend/src/main/resources/application.yml`
- Modify: `backend/docker-compose.yml`
- Test: `backend/src/test/java/com/amansi/identityinfrastructure/infrastructure/AmansiSecurityPropertiesTests.java`

**Second critical note, discovered during execution (not in the original design):** adding
`spring-boot-starter-security` (Step 1) activates Spring Security's default auto-configuration
the moment it's on the classpath — every endpoint, including every pre-existing one
(`/diagnostics/**`, actuator health, etc.), starts requiring authentication and returns 401/403
via Spring Security's default entry point instead of reaching this project's own
`GlobalExceptionHandler`. The real enforcement mechanism (`ActorTypeAuthenticationFilter`) isn't
built until Task 6, so without an interim fix, every pre-existing test hitting a real endpoint
would stay broken from Task 1 through Task 6 — five tasks of a red suite, violating "keep the
repository buildable and tests passing after each task." Step 7 below adds a **minimal**
`SecurityConfig` now — CSRF disabled, stateless sessions, `permitAll()` on every request, no
filter yet (there is nothing to filter with) — so Spring Security stops blocking anything while
still being present on the classpath. Task 6 later **modifies this same file** to add the real
`ActorTypeAuthenticationFilter` via `.addFilterBefore(...)` — it does not create a second config.

Also discovered during execution: Spring Boot's exact-resource `classpath:/application.yml`
lookup (used for `src/test/resources/application.yml`) uses `ClassLoader.getResource()`, which
returns exactly one physical file — since Maven Surefire puts `test-classes` ahead of `classes`
on the classpath, a test-side `application.yml` at that exact path **completely shadows** the
main one instead of layering on top of it, silently deleting every other property (breaking
`amansi.admin-datasource.*` and everything else). Step 8 below uses
`src/test/resources/config/application.yml` instead — `classpath:/config/` is a *separate* entry
in Spring Boot's default config-location search order, so it layers additively rather than
replacing anything.

**Critical architectural note:** `identity-infrastructure`'s current `package-info.java` has no
`@ApplicationModule` annotation, meaning it defaults to Spring Modulith's closed-module behavior
— every subpackage (`.application`, `.domain`, `.infrastructure`) is module-internal, invisible
to other modules. This plan has `customer-identity` and `driver-identity` importing
`OtpService`/`TokenService`/`GoogleIdTokenVerifier`/`AppleIdTokenVerifier` directly from
`identity-infrastructure`'s `.application` package throughout Tasks 3-12 — under the default
closed behavior, `ModularityTests.modulesAreVerified()` (`ApplicationModules.verify()`) would
fail the first time any of those imports compiles into a later task's code. Since
`identity-infrastructure` is explicitly documented (`docs/ARCHITECTURE.md` §8) as "a shared
technical service" meant to be called by both identity modules, Step 0 below marks it `OPEN` —
the correct, intentional Spring Modulith mechanism for exactly this kind of shared-service module,
rather than leaving the codebase to accidentally pass or fail based on an unexamined default.

**Interfaces:**
- Produces: `AmansiSecurityProperties` (record, `jwtSecret(): String`, validated non-blank,
  minimum 32 characters — HMAC-SHA256 requires a sufficiently long key), a `RedisTemplate<String,
  String>` bean, and an `OPEN`-type `identity-infrastructure` module — consumed by Task 3
  (`OtpService`) and Task 4 (`TokenService`), and by every later task's cross-module imports.

- [ ] **Step 0: Mark `identity-infrastructure` as an OPEN Spring Modulith module**

Modify `backend/src/main/java/com/amansi/identityinfrastructure/package-info.java` — change from:

```java
@org.jspecify.annotations.NullMarked
package com.amansi.identityinfrastructure;
```

to:

```java
@org.springframework.modulith.ApplicationModule(type = org.springframework.modulith.ApplicationModule.Type.OPEN)
@org.jspecify.annotations.NullMarked
package com.amansi.identityinfrastructure;
```

`customer-identity` and `driver-identity` remain default (closed) modules — only their own
`.interfaces`-layer REST controllers and whatever domain types other tasks explicitly reference
cross-module are exposed; nothing in this plan requires either of them to be `OPEN`.

- [ ] **Step 1: Add dependencies to `pom.xml`**

Add inside the existing `<dependencies>` block (after `spring-boot-starter-data-redis`):

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
<dependency>
    <groupId>com.nimbusds</groupId>
    <artifactId>nimbus-jose-jwt</artifactId>
    <version>9.37.3</version>
</dependency>
```

Add inside the existing `<dependencies>` block, in the test-scoped section (alongside
`spring-boot-testcontainers`):

```xml
<dependency>
    <groupId>com.github.tomakehurst</groupId>
    <artifactId>wiremock-jre8</artifactId>
    <version>2.35.2</version>
    <scope>test</scope>
</dependency>
```

- [ ] **Step 2: Write the failing config-validation test**

Write `backend/src/test/java/com/amansi/identityinfrastructure/infrastructure/AmansiSecurityPropertiesTests.java`:

```java
package com.amansi.identityinfrastructure.infrastructure;

import jakarta.validation.ConstraintViolation;
import jakarta.validation.Validation;
import jakarta.validation.Validator;
import org.junit.jupiter.api.Test;

import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;

class AmansiSecurityPropertiesTests {

    private final Validator validator = Validation.buildDefaultValidatorFactory().getValidator();

    @Test
    void rejectsBlankJwtSecret() {
        var properties = new AmansiSecurityProperties("");
        Set<ConstraintViolation<AmansiSecurityProperties>> violations = validator.validate(properties);
        assertThat(violations).isNotEmpty();
    }

    @Test
    void rejectsJwtSecretShorterThan32Characters() {
        var properties = new AmansiSecurityProperties("too-short");
        Set<ConstraintViolation<AmansiSecurityProperties>> violations = validator.validate(properties);
        assertThat(violations).isNotEmpty();
    }

    @Test
    void acceptsA32CharacterOrLongerSecret() {
        var properties = new AmansiSecurityProperties("a".repeat(32));
        Set<ConstraintViolation<AmansiSecurityProperties>> violations = validator.validate(properties);
        assertThat(violations).isEmpty();
    }
}
```

- [ ] **Step 3: Run the test to verify it fails**

Run: `cd backend && ./mvnw test -Dtest=AmansiSecurityPropertiesTests`
Expected: FAIL — `AmansiSecurityProperties` doesn't exist yet.

- [ ] **Step 4: Implement `AmansiSecurityProperties`**

Write `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/AmansiSecurityProperties.java`:

```java
package com.amansi.identityinfrastructure.infrastructure;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "amansi.security")
public record AmansiSecurityProperties(

    @NotBlank
    @Size(min = 32)
    String jwtSecret
) {
}
```

- [ ] **Step 5: Run the test to verify it passes**

Run: `cd backend && ./mvnw test -Dtest=AmansiSecurityPropertiesTests`
Expected: PASS — all 3 tests green.

- [ ] **Step 6: Enable configuration properties scanning and wire the property key**

Find the main application class (`grep -rl "@SpringBootApplication" backend/src/main/java`) and
add `@ConfigurationPropertiesScan` to its class-level annotations if not already present (check
first — if `@EnableConfigurationProperties` or `@ConfigurationPropertiesScan` already exists,
adapt Step 4 to register `AmansiSecurityProperties` there instead of relying on component
scanning; do not add a second, conflicting mechanism).

Modify `backend/src/main/resources/application.yml` — add at the root level (alongside the
existing `amansi:` block that has `admin-datasource`):

```yaml
amansi:
  security:
    jwt-secret: ${AMANSI_JWT_SECRET:}
```

(Empty default — this makes the property present-but-blank when `AMANSI_JWT_SECRET` isn't set,
which the `@NotBlank` validation correctly rejects at startup, achieving fail-fast without a
committed real secret.)

- [ ] **Step 7: Add Redis config bean**

Write `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/RedisConfig.java`:

```java
package com.amansi.identityinfrastructure.infrastructure;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.redis.connection.RedisConnectionFactory;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.data.redis.serializer.StringRedisSerializer;

@Configuration
public class RedisConfig {

    @Bean
    public RedisTemplate<String, String> redisTemplate(RedisConnectionFactory connectionFactory) {
        var template = new RedisTemplate<String, String>();
        template.setConnectionFactory(connectionFactory);
        template.setKeySerializer(new StringRedisSerializer());
        template.setValueSerializer(new StringRedisSerializer());
        template.setHashKeySerializer(new StringRedisSerializer());
        template.setHashValueSerializer(new StringRedisSerializer());
        template.afterPropertiesSet();
        return template;
    }
}
```

(The two hash serializers were added retroactively — the original version left them unset,
which defaults to Java serialization and breaks native Redis hash-integer commands like `HINCRBY`.
Task 3's `OtpService` calls `redisTemplate.opsForHash().increment(...)`, which surfaced this as a
`RedisSystemException: ERR hash value is not an integer` — fixed and verified there, folded back
into this task's canonical code for anyone building Task 1 fresh from this plan.)

- [ ] **Step 8: Add a minimal, permissive `SecurityConfig`**

Write `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/SecurityConfig.java`:

```java
package com.amansi.identityinfrastructure.infrastructure;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            .csrf(AbstractHttpConfigurer::disable)
            .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(auth -> auth.anyRequest().permitAll());

        return http.build();
    }
}
```

This deliberately does nothing except stop Spring Security's default auto-configuration from
blocking every endpoint — Task 6 modifies this exact file to add the real
`ActorTypeAuthenticationFilter` gate once that filter exists.

- [ ] **Step 9: Add a layered test-classpath default for the JWT secret**

Write `backend/src/test/resources/config/application.yml`:

```yaml
amansi:
  security:
    jwt-secret: test-only-jwt-signing-secret-not-for-production-use
```

(51 characters, comfortably over the 32-character minimum. `classpath:/config/application.yml`
is a separate, additive entry in Spring Boot's default config-location search order — unlike a
same-named file at the exact `classpath:/application.yml` path, it layers on top of
`src/main/resources/application.yml` instead of replacing it, so every other property — datasource,
admin-datasource, redis, etc. — is preserved for every test, regardless of active profile.)

Run: `cd backend && ./mvnw test`
Expected: every pre-existing test that was passing before this task started (all of them) still
passes, now that both the JWT-secret fail-fast validation and Spring Security's default lockdown
have interim fixes. This full-suite run is the actual verification for Steps 8-9 — there's no
narrower single-class check that would prove both fixes together.

- [ ] **Step 10: Add the JWT secret env var to `docker-compose.yml`**

Read `backend/docker-compose.yml` first. Add `AMANSI_JWT_SECRET` to the backend service's
`environment:` block (if the compose file only runs Postgres/Redis and not the app itself,
instead add a comment-free entry to a `.env.example`-equivalent — check what the file actually
contains before deciding; if it's infra-only, skip this step and note it in your report).

- [ ] **Step 11: Verify the full module builds and the module boundary is genuinely OPEN**

Run: `cd backend && ./mvnw compile`
Expected: BUILD SUCCESS.

Run: `cd backend && ./mvnw test -Dtest=ModularityTests`
Expected: PASS — both `modulesAreVerified` (confirms the `OPEN` annotation is syntactically
correct and doesn't break Modulith's own bootstrap) and `expectedModulesAreDetected` (confirms
`identity-infrastructure` is still detected as a module, just with different visibility) stay
green. This is the earliest point to catch a mistake in Step 0 — every later task depends on it
being right.

- [ ] **Step 12: Commit**

```bash
cd backend
git add pom.xml src/main/java/com/amansi/identityinfrastructure/package-info.java src/main/java/com/amansi/identityinfrastructure/infrastructure/AmansiSecurityProperties.java src/main/java/com/amansi/identityinfrastructure/infrastructure/RedisConfig.java src/main/java/com/amansi/identityinfrastructure/infrastructure/SecurityConfig.java src/test/resources/config/application.yml src/test/java/com/amansi/identityinfrastructure/infrastructure/AmansiSecurityPropertiesTests.java src/main/resources/application.yml
git add docker-compose.yml 2>/dev/null || true
git commit -m "feat: add JWT signing config, Redis template bean, and auth dependencies"
```

---

## Task 2: Shared auth exception types and GlobalExceptionHandler mappings

**Files:**
- Create: `backend/src/main/java/com/amansi/platform/api/RateLimitedException.java`
- Create: `backend/src/main/java/com/amansi/platform/api/ExpiredResourceException.java`
- Create: `backend/src/main/java/com/amansi/platform/api/InvalidCredentialsException.java`
- Create: `backend/src/main/java/com/amansi/platform/api/AccountNotApprovedException.java`
- Modify: `backend/src/main/java/com/amansi/platform/api/GlobalExceptionHandler.java`
- Modify: `backend/src/test/java/com/amansi/platform/api/GlobalExceptionHandlerTests.java`
- Modify: `backend/src/main/java/com/amansi/platform/api/DiagnosticController.java`

**Interfaces:**
- Produces: `RateLimitedException` (429), `ExpiredResourceException` (410),
  `InvalidCredentialsException` (401), `AccountNotApprovedException` (403) — each a
  `RuntimeException` subclass in `com.amansi.platform.api`, mirroring the existing
  `DomainException`/`ResourceNotFoundException` style exactly. Consumed by Task 3 (`OtpService`),
  Task 4 (`TokenService`), Task 5/6 (ID-token verifiers), and both identity modules' application
  layers.

- [ ] **Step 1: Write the four exception classes**

Write `backend/src/main/java/com/amansi/platform/api/RateLimitedException.java`:

```java
package com.amansi.platform.api;

public class RateLimitedException extends RuntimeException {

    public RateLimitedException(String message) {
        super(message);
    }
}
```

Write `backend/src/main/java/com/amansi/platform/api/ExpiredResourceException.java`:

```java
package com.amansi.platform.api;

public class ExpiredResourceException extends RuntimeException {

    public ExpiredResourceException(String message) {
        super(message);
    }
}
```

Write `backend/src/main/java/com/amansi/platform/api/InvalidCredentialsException.java`:

```java
package com.amansi.platform.api;

public class InvalidCredentialsException extends RuntimeException {

    public InvalidCredentialsException(String message) {
        super(message);
    }
}
```

Write `backend/src/main/java/com/amansi/platform/api/AccountNotApprovedException.java`:

```java
package com.amansi.platform.api;

public class AccountNotApprovedException extends RuntimeException {

    public AccountNotApprovedException(String message) {
        super(message);
    }
}
```

- [ ] **Step 2: Read the existing `GlobalExceptionHandler` and `DiagnosticController`**

Read both files in full before editing — `DiagnosticController` is `@Profile("test")`-gated and
adds one diagnostic endpoint per exception type so `GlobalExceptionHandlerTests` can trigger each
mapping without a real business flow; follow that exact pattern for the four new endpoints.

- [ ] **Step 3: Write the failing tests**

Modify `backend/src/test/java/com/amansi/platform/api/GlobalExceptionHandlerTests.java` — add
four new `@Test` methods following the file's existing style exactly (same `mockMvc.perform(get(...))`
shape as `domainExceptionMapsToUnprocessableEntityProblemDetail`):

```java
    @Test
    void rateLimitedExceptionMapsToTooManyRequestsProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/rate-limited"))
            .andExpect(status().isTooManyRequests())
            .andExpect(jsonPath("$.title").value("Rate Limited"));
    }

    @Test
    void expiredResourceExceptionMapsToGoneProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/expired-resource"))
            .andExpect(status().isGone())
            .andExpect(jsonPath("$.title").value("Resource Expired"));
    }

    @Test
    void invalidCredentialsExceptionMapsToUnauthorizedProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/invalid-credentials"))
            .andExpect(status().isUnauthorized())
            .andExpect(jsonPath("$.title").value("Invalid Credentials"));
    }

    @Test
    void accountNotApprovedExceptionMapsToForbiddenProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/account-not-approved"))
            .andExpect(status().isForbidden())
            .andExpect(jsonPath("$.title").value("Account Not Approved"));
    }
```

- [ ] **Step 4: Run the tests to verify they fail**

Run: `cd backend && ./mvnw test -Dtest=GlobalExceptionHandlerTests`
Expected: FAIL — the four new diagnostic endpoints and handler mappings don't exist yet.

- [ ] **Step 5: Add the four diagnostic endpoints**

Modify `backend/src/main/java/com/amansi/platform/api/DiagnosticController.java` — add, following
the exact style of the existing `/diagnostics/domain-error` and `/diagnostics/not-found` methods:

```java
    @GetMapping("/diagnostics/rate-limited")
    public void rateLimited() {
        throw new RateLimitedException("simulated rate limit");
    }

    @GetMapping("/diagnostics/expired-resource")
    public void expiredResource() {
        throw new ExpiredResourceException("simulated expired resource");
    }

    @GetMapping("/diagnostics/invalid-credentials")
    public void invalidCredentials() {
        throw new InvalidCredentialsException("simulated invalid credentials");
    }

    @GetMapping("/diagnostics/account-not-approved")
    public void accountNotApproved() {
        throw new AccountNotApprovedException("simulated account not approved");
    }
```

- [ ] **Step 6: Add the four handler mappings**

Modify `backend/src/main/java/com/amansi/platform/api/GlobalExceptionHandler.java` — add,
following the exact style of `handleDomainException`:

```java
    @ExceptionHandler(RateLimitedException.class)
    public ProblemDetail handleRateLimited(RateLimitedException exception) {
        var problemDetail = ProblemDetail.forStatusAndDetail(
            HttpStatus.TOO_MANY_REQUESTS, exception.getMessage());
        problemDetail.setTitle("Rate Limited");
        return problemDetail;
    }

    @ExceptionHandler(ExpiredResourceException.class)
    public ProblemDetail handleExpiredResource(ExpiredResourceException exception) {
        var problemDetail = ProblemDetail.forStatusAndDetail(
            HttpStatus.GONE, exception.getMessage());
        problemDetail.setTitle("Resource Expired");
        return problemDetail;
    }

    @ExceptionHandler(InvalidCredentialsException.class)
    public ProblemDetail handleInvalidCredentials(InvalidCredentialsException exception) {
        var problemDetail = ProblemDetail.forStatusAndDetail(
            HttpStatus.UNAUTHORIZED, exception.getMessage());
        problemDetail.setTitle("Invalid Credentials");
        return problemDetail;
    }

    @ExceptionHandler(AccountNotApprovedException.class)
    public ProblemDetail handleAccountNotApproved(AccountNotApprovedException exception) {
        var problemDetail = ProblemDetail.forStatusAndDetail(
            HttpStatus.FORBIDDEN, exception.getMessage());
        problemDetail.setTitle("Account Not Approved");
        return problemDetail;
    }
```

- [ ] **Step 7: Run the tests to verify they pass**

Run: `cd backend && ./mvnw test -Dtest=GlobalExceptionHandlerTests`
Expected: PASS — all tests in the file green (existing 3 + new 4 = 7).

- [ ] **Step 8: Commit**

```bash
cd backend
git add src/main/java/com/amansi/platform/api/RateLimitedException.java src/main/java/com/amansi/platform/api/ExpiredResourceException.java src/main/java/com/amansi/platform/api/InvalidCredentialsException.java src/main/java/com/amansi/platform/api/AccountNotApprovedException.java src/main/java/com/amansi/platform/api/GlobalExceptionHandler.java src/main/java/com/amansi/platform/api/DiagnosticController.java src/test/java/com/amansi/platform/api/GlobalExceptionHandlerTests.java
git commit -m "feat: add rate-limit, expired-resource, invalid-credentials, and account-not-approved error mappings"
```

---

## Task 3: OTP domain, Redis-backed OtpService, LoggingOtpSender

**Files:**
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/domain/OtpPurpose.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/domain/OtpSender.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/LoggingOtpSender.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/application/OtpService.java`
- Test: `backend/src/test/java/com/amansi/identityinfrastructure/application/OtpServiceIntegrationTests.java`

**Interfaces:**
- Consumes: `RedisTemplate<String, String>` (Task 1).
- Consumes: `RateLimitedException`, `ExpiredResourceException`, `InvalidCredentialsException`
  from `com.amansi.platform.api` (Task 2).
- Produces: `OtpService.requestOtp(PhoneNumber phone, OtpPurpose purpose): void`,
  `OtpService.verifyOtp(PhoneNumber phone, OtpPurpose purpose, String code): void` — consumed by
  Task 9/12's application-layer use cases.

- [ ] **Step 1: Write `OtpPurpose`**

Write `backend/src/main/java/com/amansi/identityinfrastructure/domain/OtpPurpose.java`:

```java
package com.amansi.identityinfrastructure.domain;

public enum OtpPurpose {
    CUSTOMER_PHONE_AUTH,
    CUSTOMER_LINK_PHONE,
    DRIVER_PHONE_AUTH
}
```

- [ ] **Step 2: Write `OtpSender` interface and `LoggingOtpSender`**

Write `backend/src/main/java/com/amansi/identityinfrastructure/domain/OtpSender.java`:

```java
package com.amansi.identityinfrastructure.domain;

import com.amansi.sharedkernel.PhoneNumber;

public interface OtpSender {

    void send(PhoneNumber phoneNumber, String code);
}
```

Write `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/LoggingOtpSender.java`:

```java
package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.domain.OtpSender;
import com.amansi.sharedkernel.PhoneNumber;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

@Component
public class LoggingOtpSender implements OtpSender {

    private static final Logger log = LoggerFactory.getLogger(LoggingOtpSender.class);

    @Override
    public void send(PhoneNumber phoneNumber, String code) {
        log.info("OTP for {}: {}", phoneNumber.value(), code);
    }
}
```

- [ ] **Step 3: Write the failing integration test**

Write `backend/src/test/java/com/amansi/identityinfrastructure/application/OtpServiceIntegrationTests.java`:

```java
package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.domain.OtpPurpose;
import com.amansi.platform.api.ExpiredResourceException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class OtpServiceIntegrationTests {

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

    @Autowired
    OtpService otpService;

    @Autowired
    RedisTemplate<String, String> redisTemplate;

    @Test
    void requestingThenVerifyingWithTheCorrectCodeSucceeds() {
        var phone = PhoneNumber.of("+22370000001");
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);

        String key = "otp:CUSTOMER_PHONE_AUTH:+22370000001";
        String code = redisTemplate.<String, String>opsForHash().get(key, "code");

        otpService.verifyOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH, code);
    }

    @Test
    void verifyingWithTheWrongCodeThrowsInvalidCredentials() {
        var phone = PhoneNumber.of("+22370000002");
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);

        assertThatThrownBy(() -> otpService.verifyOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH, "000000"))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void verifyingWithNoPriorRequestThrowsExpiredResource() {
        var phone = PhoneNumber.of("+22370000003");

        assertThatThrownBy(() -> otpService.verifyOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH, "123456"))
            .isInstanceOf(ExpiredResourceException.class);
    }

    @Test
    void aFourthRequestWithinTenMinutesIsRateLimited() {
        var phone = PhoneNumber.of("+22370000004");
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);

        assertThatThrownBy(() -> otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH))
            .isInstanceOf(RateLimitedException.class);
    }

    @Test
    void fiveWrongAttemptsInvalidatesTheCodeEarly() {
        var phone = PhoneNumber.of("+22370000005");
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);

        for (int i = 0; i < 5; i++) {
            assertThatThrownBy(() -> otpService.verifyOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH, "000000"));
        }

        assertThatThrownBy(() -> otpService.verifyOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH, "000000"))
            .isInstanceOf(ExpiredResourceException.class);
    }

    @Test
    void aDifferentPurposeForTheSamePhoneIsIndependentlyRateLimited() {
        var phone = PhoneNumber.of("+22370000006");
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);

        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_LINK_PHONE);
    }
}
```

- [ ] **Step 4: Run the test to verify it fails**

Run: `cd backend && ./mvnw test -Dtest=OtpServiceIntegrationTests`
Expected: FAIL (compilation error — `OtpService` doesn't exist yet).

- [ ] **Step 5: Implement `OtpService`**

Write `backend/src/main/java/com/amansi/identityinfrastructure/application/OtpService.java`:

```java
package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.domain.OtpPurpose;
import com.amansi.identityinfrastructure.domain.OtpSender;
import com.amansi.platform.api.ExpiredResourceException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.PhoneNumber;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

import java.security.SecureRandom;
import java.time.Duration;
import java.util.Map;

@Service
public class OtpService {

    private static final Duration CODE_TTL = Duration.ofMinutes(5);
    private static final Duration RATE_LIMIT_WINDOW = Duration.ofMinutes(10);
    private static final int MAX_REQUESTS_PER_WINDOW = 3;
    private static final int MAX_VERIFY_ATTEMPTS = 5;

    private final RedisTemplate<String, String> redisTemplate;
    private final OtpSender otpSender;
    private final SecureRandom random = new SecureRandom();

    public OtpService(RedisTemplate<String, String> redisTemplate, OtpSender otpSender) {
        this.redisTemplate = redisTemplate;
        this.otpSender = otpSender;
    }

    public void requestOtp(PhoneNumber phoneNumber, OtpPurpose purpose) {
        String rateLimitKey = "otp-rate:%s:%s".formatted(purpose, phoneNumber.value());
        Long requestCount = redisTemplate.opsForValue().increment(rateLimitKey);
        if (requestCount != null && requestCount == 1L) {
            redisTemplate.expire(rateLimitKey, RATE_LIMIT_WINDOW);
        }
        if (requestCount != null && requestCount > MAX_REQUESTS_PER_WINDOW) {
            throw new RateLimitedException("too many OTP requests for this phone number, try again later");
        }

        String code = "%06d".formatted(random.nextInt(1_000_000));
        String codeKey = "otp:%s:%s".formatted(purpose, phoneNumber.value());
        redisTemplate.opsForHash().putAll(codeKey, Map.of("code", code, "attempts", "0"));
        redisTemplate.expire(codeKey, CODE_TTL);

        otpSender.send(phoneNumber, code);
    }

    public void verifyOtp(PhoneNumber phoneNumber, OtpPurpose purpose, String suppliedCode) {
        String codeKey = "otp:%s:%s".formatted(purpose, phoneNumber.value());
        String storedCode = redisTemplate.<String, String>opsForHash().get(codeKey, "code");

        if (storedCode == null) {
            throw new ExpiredResourceException("OTP code expired or was never requested");
        }

        if (!storedCode.equals(suppliedCode)) {
            Long attempts = redisTemplate.opsForHash().increment(codeKey, "attempts", 1);
            if (attempts != null && attempts >= MAX_VERIFY_ATTEMPTS) {
                redisTemplate.delete(codeKey);
            }
            throw new InvalidCredentialsException("incorrect OTP code");
        }

        redisTemplate.delete(codeKey);
    }
}
```

- [ ] **Step 6: Run the test to verify it passes**

Run: `cd backend && ./mvnw test -Dtest=OtpServiceIntegrationTests`
Expected: PASS — all 6 tests green.

- [ ] **Step 7: Commit**

```bash
cd backend
git add src/main/java/com/amansi/identityinfrastructure/domain/OtpPurpose.java src/main/java/com/amansi/identityinfrastructure/domain/OtpSender.java src/main/java/com/amansi/identityinfrastructure/infrastructure/LoggingOtpSender.java src/main/java/com/amansi/identityinfrastructure/application/OtpService.java src/test/java/com/amansi/identityinfrastructure/application/OtpServiceIntegrationTests.java
git commit -m "feat: add OTP domain, Redis-backed OtpService, and dev-mode logging sender"
```

---

## Task 4: TokenService — JWT access tokens and refresh-token rotation

**Files:**
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/domain/ActorType.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/domain/TokenPurpose.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/domain/TokenPair.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/domain/AuthenticatedToken.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/application/TokenService.java`
- Test: `backend/src/test/java/com/amansi/identityinfrastructure/application/TokenServiceIntegrationTests.java`

**Interfaces:**
- Consumes: `AmansiSecurityProperties` (Task 1), `RedisTemplate<String, String>` (Task 1),
  `InvalidCredentialsException` (Task 2).
- Produces: `ActorType` enum (`CUSTOMER`, `DRIVER`), `TokenPurpose` enum (`ACCESS`,
  `PHONE_VERIFICATION`, `STATUS_CHECK`), `TokenPair(String accessToken, String refreshToken)`
  record, `AuthenticatedToken(UUID accountId, ActorType actorType, TokenPurpose purpose)` record,
  `TokenService.issueAccessToken(UUID accountId, ActorType actorType, TokenPurpose purpose,
  Duration ttl): String`, `TokenService.issueTokenPair(UUID accountId, ActorType actorType):
  TokenPair` (15-min access + 30-day refresh), `TokenService.validateAccessToken(String token,
  ActorType expectedActorType, TokenPurpose expectedPurpose): AuthenticatedToken`,
  `TokenService.rotateRefreshToken(String refreshToken, ActorType expectedActorType): TokenPair`
  — consumed by Task 7 (actor-type filter) and Task 9/12/10/13 (both identity modules).

- [ ] **Step 1: Write the domain types**

Write `backend/src/main/java/com/amansi/identityinfrastructure/domain/ActorType.java`:

```java
package com.amansi.identityinfrastructure.domain;

public enum ActorType {
    CUSTOMER,
    DRIVER
}
```

Write `backend/src/main/java/com/amansi/identityinfrastructure/domain/TokenPurpose.java`:

```java
package com.amansi.identityinfrastructure.domain;

public enum TokenPurpose {
    ACCESS,
    PHONE_VERIFICATION,
    STATUS_CHECK
}
```

Write `backend/src/main/java/com/amansi/identityinfrastructure/domain/TokenPair.java`:

```java
package com.amansi.identityinfrastructure.domain;

public record TokenPair(String accessToken, String refreshToken) {
}
```

Write `backend/src/main/java/com/amansi/identityinfrastructure/domain/AuthenticatedToken.java`:

```java
package com.amansi.identityinfrastructure.domain;

import java.util.UUID;

public record AuthenticatedToken(UUID accountId, ActorType actorType, TokenPurpose purpose) {
}
```

- [ ] **Step 2: Write the failing integration test**

Write `backend/src/test/java/com/amansi/identityinfrastructure/application/TokenServiceIntegrationTests.java`:

```java
package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platform.api.InvalidCredentialsException;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Duration;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class TokenServiceIntegrationTests {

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

    @Autowired
    TokenService tokenService;

    @Test
    void anIssuedAccessTokenValidatesBackToTheSameAccountAndActorType() {
        UUID accountId = UUID.randomUUID();
        String token = tokenService.issueAccessToken(accountId, ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        var authenticated = tokenService.validateAccessToken(token, ActorType.CUSTOMER, TokenPurpose.ACCESS);

        assertThat(authenticated.accountId()).isEqualTo(accountId);
        assertThat(authenticated.actorType()).isEqualTo(ActorType.CUSTOMER);
        assertThat(authenticated.purpose()).isEqualTo(TokenPurpose.ACCESS);
    }

    @Test
    void validatingWithTheWrongActorTypeThrowsInvalidCredentials() {
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        assertThatThrownBy(() -> tokenService.validateAccessToken(token, ActorType.DRIVER, TokenPurpose.ACCESS))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void validatingWithTheWrongPurposeThrowsInvalidCredentials() {
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.STATUS_CHECK, Duration.ofMinutes(15));

        assertThatThrownBy(() -> tokenService.validateAccessToken(token, ActorType.CUSTOMER, TokenPurpose.ACCESS))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void anExpiredAccessTokenFailsValidation() {
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMillis(1));

        await(50);

        assertThatThrownBy(() -> tokenService.validateAccessToken(token, ActorType.CUSTOMER, TokenPurpose.ACCESS))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void aTamperedTokenFailsValidation() {
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));
        String tampered = token.substring(0, token.length() - 4) + "abcd";

        assertThatThrownBy(() -> tokenService.validateAccessToken(tampered, ActorType.CUSTOMER, TokenPurpose.ACCESS))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void rotatingARefreshTokenIssuesANewPairAndInvalidatesTheOldRefreshToken() {
        UUID accountId = UUID.randomUUID();
        var pair = tokenService.issueTokenPair(accountId, ActorType.DRIVER);

        var rotated = tokenService.rotateRefreshToken(pair.refreshToken(), ActorType.DRIVER);

        var authenticated = tokenService.validateAccessToken(rotated.accessToken(), ActorType.DRIVER, TokenPurpose.ACCESS);
        assertThat(authenticated.accountId()).isEqualTo(accountId);

        assertThatThrownBy(() -> tokenService.rotateRefreshToken(pair.refreshToken(), ActorType.DRIVER))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void rotatingWithTheWrongActorTypeThrowsInvalidCredentials() {
        var pair = tokenService.issueTokenPair(UUID.randomUUID(), ActorType.CUSTOMER);

        assertThatThrownBy(() -> tokenService.rotateRefreshToken(pair.refreshToken(), ActorType.DRIVER))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    private static void await(long millis) {
        try {
            Thread.sleep(millis);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}
```

- [ ] **Step 3: Run the test to verify it fails**

Run: `cd backend && ./mvnw test -Dtest=TokenServiceIntegrationTests`
Expected: FAIL — `TokenService` doesn't exist yet.

- [ ] **Step 4: Implement `TokenService`**

Write `backend/src/main/java/com/amansi/identityinfrastructure/application/TokenService.java`:

```java
package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPair;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AmansiSecurityProperties;
import com.amansi.platform.api.InvalidCredentialsException;
import com.nimbusds.jose.JOSEException;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.MACSigner;
import com.nimbusds.jose.crypto.MACVerifier;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.text.ParseException;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.Date;
import java.util.UUID;

@Service
public class TokenService {

    private static final Duration ACCESS_TOKEN_TTL = Duration.ofMinutes(15);
    private static final Duration REFRESH_TOKEN_TTL = Duration.ofDays(30);

    private final RedisTemplate<String, String> redisTemplate;
    private final byte[] signingSecret;
    private final SecureRandom random = new SecureRandom();

    public TokenService(RedisTemplate<String, String> redisTemplate, AmansiSecurityProperties properties) {
        this.redisTemplate = redisTemplate;
        this.signingSecret = properties.jwtSecret().getBytes(StandardCharsets.UTF_8);
    }

    public String issueAccessToken(UUID accountId, ActorType actorType, TokenPurpose purpose, Duration ttl) {
        try {
            var claims = new JWTClaimsSet.Builder()
                .subject(accountId.toString())
                .claim("actor_type", actorType.name())
                .claim("token_purpose", purpose.name())
                .issueTime(Date.from(Instant.now()))
                .expirationTime(Date.from(Instant.now().plus(ttl)))
                .build();

            var signedJwt = new SignedJWT(new JWSHeader(JWSAlgorithm.HS256), claims);
            signedJwt.sign(new MACSigner(signingSecret));
            return signedJwt.serialize();
        } catch (JOSEException e) {
            throw new IllegalStateException("failed to sign access token", e);
        }
    }

    public TokenPair issueTokenPair(UUID accountId, ActorType actorType) {
        String accessToken = issueAccessToken(accountId, actorType, TokenPurpose.ACCESS, ACCESS_TOKEN_TTL);
        String refreshToken = storeNewRefreshToken(accountId, actorType);
        return new TokenPair(accessToken, refreshToken);
    }

    public AuthenticatedToken validateAccessToken(String token, ActorType expectedActorType, TokenPurpose expectedPurpose) {
        try {
            var signedJwt = SignedJWT.parse(token);
            if (!signedJwt.verify(new MACVerifier(signingSecret))) {
                throw new InvalidCredentialsException("invalid token signature");
            }

            var claims = signedJwt.getJWTClaimsSet();
            if (claims.getExpirationTime() == null || claims.getExpirationTime().before(new Date())) {
                throw new InvalidCredentialsException("token expired");
            }

            var actorType = ActorType.valueOf(claims.getStringClaim("actor_type"));
            var purpose = TokenPurpose.valueOf(claims.getStringClaim("token_purpose"));

            if (actorType != expectedActorType || purpose != expectedPurpose) {
                throw new InvalidCredentialsException("token not valid for this operation");
            }

            return new AuthenticatedToken(UUID.fromString(claims.getSubject()), actorType, purpose);
        } catch (ParseException | JOSEException e) {
            throw new InvalidCredentialsException("malformed token");
        }
    }

    public TokenPair rotateRefreshToken(String refreshToken, ActorType expectedActorType) {
        String redisKey = "refresh:%s:%s".formatted(expectedActorType, refreshToken);
        String accountIdValue = redisTemplate.opsForValue().get(redisKey);
        if (accountIdValue == null) {
            throw new InvalidCredentialsException("invalid or expired refresh token");
        }

        redisTemplate.delete(redisKey);

        UUID accountId = UUID.fromString(accountIdValue);
        String accessToken = issueAccessToken(accountId, expectedActorType, TokenPurpose.ACCESS, ACCESS_TOKEN_TTL);
        String newRefreshToken = storeNewRefreshToken(accountId, expectedActorType);
        return new TokenPair(accessToken, newRefreshToken);
    }

    private String storeNewRefreshToken(UUID accountId, ActorType actorType) {
        byte[] randomBytes = new byte[32];
        random.nextBytes(randomBytes);
        String refreshToken = Base64.getUrlEncoder().withoutPadding().encodeToString(randomBytes);

        String redisKey = "refresh:%s:%s".formatted(actorType, refreshToken);
        redisTemplate.opsForValue().set(redisKey, accountId.toString(), REFRESH_TOKEN_TTL);
        return refreshToken;
    }
}
```

- [ ] **Step 5: Run the test to verify it passes**

Run: `cd backend && ./mvnw test -Dtest=TokenServiceIntegrationTests`
Expected: PASS — all 7 tests green.

- [ ] **Step 6: Commit**

```bash
cd backend
git add src/main/java/com/amansi/identityinfrastructure/domain/ActorType.java src/main/java/com/amansi/identityinfrastructure/domain/TokenPurpose.java src/main/java/com/amansi/identityinfrastructure/domain/TokenPair.java src/main/java/com/amansi/identityinfrastructure/domain/AuthenticatedToken.java src/main/java/com/amansi/identityinfrastructure/application/TokenService.java src/test/java/com/amansi/identityinfrastructure/application/TokenServiceIntegrationTests.java
git commit -m "feat: add TokenService for actor-scoped JWT access tokens and refresh-token rotation"
```

---

## Task 5: Google and Apple ID-token verification

**Files:**
- Modify: `backend/src/main/resources/application.yml`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/JwksIdTokenVerifier.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/application/GoogleIdTokenVerifier.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/application/GoogleIdTokenVerifierImpl.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/application/AppleIdTokenVerifier.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/application/AppleIdTokenVerifierImpl.java`
- Test: `backend/src/test/java/com/amansi/identityinfrastructure/application/GoogleIdTokenVerifierIntegrationTests.java`
- Test: `backend/src/test/java/com/amansi/identityinfrastructure/application/AppleIdTokenVerifierIntegrationTests.java`

**Interfaces:**
- Consumes: `InvalidCredentialsException` (Task 2).
- Produces: `GoogleIdTokenVerifier` / `AppleIdTokenVerifier` — one-method interfaces
  (`String verify(String idToken)`), each with a single real `...Impl` implementation carrying
  the actual JWKS verification logic. The interface split (rather than a concrete class directly)
  exists so Task 8's test can substitute a test-only fake implementation via a `@Primary` test
  bean, without needing a second WireMock JWKS stub to re-prove verification mechanics Task 5
  already covers. Both throw `InvalidCredentialsException` on any invalid/expired/wrong-audience
  token, and `IllegalStateException` if the provider's client ID isn't configured. Consumed by
  Task 8/9 (`customer-identity` application layer — Driver never uses OAuth, so `driver-identity`
  never depends on this task).

- [ ] **Step 1: Add provider config to `application.yml`**

Modify `backend/src/main/resources/application.yml` — add under the existing `amansi:` root key,
alongside `security`:

```yaml
  identity:
    google:
      jwks-uri: https://www.googleapis.com/oauth2/v3/certs
      issuer: https://accounts.google.com
      client-id: ${AMANSI_GOOGLE_CLIENT_ID:}
    apple:
      jwks-uri: https://appleid.apple.com/auth/keys
      issuer: https://appleid.apple.com
      client-id: ${AMANSI_APPLE_CLIENT_ID:}
```

- [ ] **Step 2: Write the shared JWKS verification helper**

Write `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/JwksIdTokenVerifier.java`
— a plain (non-Spring-managed) helper class, instantiated by each concrete provider verifier with
its own JWKS URI and issuer:

```java
package com.amansi.identityinfrastructure.infrastructure;

import com.nimbusds.jose.proc.BadJOSEException;
import com.nimbusds.jose.proc.JWSVerificationKeySelector;
import com.nimbusds.jose.proc.SecurityContext;
import com.nimbusds.jose.jwk.source.JWKSource;
import com.nimbusds.jose.jwk.source.RemoteJWKSet;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.proc.DefaultJWTProcessor;
import com.nimbusds.jose.JWSAlgorithm;

import java.net.MalformedURLException;
import java.net.URL;
import java.text.ParseException;
import java.util.Date;

public class JwksIdTokenVerifier {

    private final DefaultJWTProcessor<SecurityContext> processor;
    private final String expectedIssuer;

    public JwksIdTokenVerifier(String jwksUri, String expectedIssuer) {
        this.expectedIssuer = expectedIssuer;
        try {
            JWKSource<SecurityContext> keySource = new RemoteJWKSet<>(new URL(jwksUri));
            var keySelector = new JWSVerificationKeySelector<>(JWSAlgorithm.RS256, keySource);
            this.processor = new DefaultJWTProcessor<>();
            this.processor.setJWSKeySelector(keySelector);
        } catch (MalformedURLException e) {
            throw new IllegalStateException("invalid JWKS URI: " + jwksUri, e);
        }
    }

    public String verifySubjectAndAudience(String idToken, String expectedAudience) {
        try {
            JWTClaimsSet claims = processor.process(idToken, null);

            if (!expectedIssuer.equals(claims.getIssuer())) {
                throw new VerificationFailedException("unexpected issuer: " + claims.getIssuer());
            }
            if (!claims.getAudience().contains(expectedAudience)) {
                throw new VerificationFailedException("unexpected audience");
            }
            if (claims.getExpirationTime() == null || claims.getExpirationTime().before(new Date())) {
                throw new VerificationFailedException("token expired");
            }

            return claims.getSubject();
        } catch (ParseException | BadJOSEException | java.security.NoSuchAlgorithmException | java.security.spec.InvalidKeySpecException | com.nimbusds.jose.JOSEException e) {
            throw new VerificationFailedException("token verification failed", e);
        }
    }

    public static class VerificationFailedException extends RuntimeException {
        public VerificationFailedException(String message) {
            super(message);
        }

        public VerificationFailedException(String message, Throwable cause) {
            super(message, cause);
        }
    }
}
```

- [ ] **Step 3: Write the failing tests**

Write `backend/src/test/java/com/amansi/identityinfrastructure/application/GoogleIdTokenVerifierIntegrationTests.java`:

```java
package com.amansi.identityinfrastructure.application;

import com.amansi.platform.api.InvalidCredentialsException;
import com.github.tomakehurst.wiremock.junit5.WireMockExtension;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.RSASSASigner;
import com.nimbusds.jose.jwk.RSAKey;
import com.nimbusds.jose.jwk.gen.RSAKeyGenerator;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.RegisterExtension;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Instant;
import java.util.Date;
import java.util.List;

import static com.github.tomakehurst.wiremock.client.WireMock.*;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class GoogleIdTokenVerifierIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @RegisterExtension
    static WireMockExtension wireMock = WireMockExtension.newInstance().options(wireMockConfig().dynamicPort()).build();

    static RSAKey rsaKey;

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) throws Exception {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
        rsaKey = new RSAKeyGenerator(2048).keyID("test-key").generate();
        registry.add("amansi.identity.google.jwks-uri", () -> wireMock.baseUrl() + "/certs");
        registry.add("amansi.identity.google.client-id", () -> "test-client-id");
    }

    @BeforeAll
    static void stubJwks() {
        wireMock.stubFor(get("/certs").willReturn(okJson(
            "{\"keys\":[" + rsaKey.toPublicJWK().toJSONString() + "]}")));
    }

    @Autowired
    GoogleIdTokenVerifier verifier;

    private String signedToken(String issuer, String audience, Date expiration) throws Exception {
        var claims = new JWTClaimsSet.Builder()
            .subject("google-subject-123")
            .issuer(issuer)
            .audience(audience)
            .expirationTime(expiration)
            .build();
        var jwt = new SignedJWT(new JWSHeader.Builder(JWSAlgorithm.RS256).keyID(rsaKey.getKeyID()).build(), claims);
        jwt.sign(new RSASSASigner(rsaKey));
        return jwt.serialize();
    }

    @Test
    void aValidTokenReturnsTheSubject() throws Exception {
        String token = signedToken("https://accounts.google.com", "test-client-id", Date.from(Instant.now().plusSeconds(300)));

        String subject = verifier.verify(token);

        assertThat(subject).isEqualTo("google-subject-123");
    }

    @Test
    void wrongAudienceThrowsInvalidCredentials() throws Exception {
        String token = signedToken("https://accounts.google.com", "wrong-client-id", Date.from(Instant.now().plusSeconds(300)));

        assertThatThrownBy(() -> verifier.verify(token)).isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void wrongIssuerThrowsInvalidCredentials() throws Exception {
        String token = signedToken("https://evil.example.com", "test-client-id", Date.from(Instant.now().plusSeconds(300)));

        assertThatThrownBy(() -> verifier.verify(token)).isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void expiredTokenThrowsInvalidCredentials() throws Exception {
        String token = signedToken("https://accounts.google.com", "test-client-id", Date.from(Instant.now().minusSeconds(10)));

        assertThatThrownBy(() -> verifier.verify(token)).isInstanceOf(InvalidCredentialsException.class);
    }
}
```

Write `backend/src/test/java/com/amansi/identityinfrastructure/application/AppleIdTokenVerifierIntegrationTests.java`
— identical structure to the Google test above, with these substitutions: class name
`AppleIdTokenVerifierIntegrationTests`, property keys `amansi.identity.apple.jwks-uri` /
`amansi.identity.apple.client-id`, issuer string `https://appleid.apple.com` (and
`https://evil.example.com` for the wrong-issuer case), subject `apple-subject-456`, autowired
field type `AppleIdTokenVerifier`.

- [ ] **Step 4: Run the tests to verify they fail**

Run: `cd backend && ./mvnw test -Dtest=GoogleIdTokenVerifierIntegrationTests,AppleIdTokenVerifierIntegrationTests`
Expected: FAIL — neither verifier class exists yet.

- [ ] **Step 5: Implement both verifiers as interface + impl**

Write `backend/src/main/java/com/amansi/identityinfrastructure/application/GoogleIdTokenVerifier.java`:

```java
package com.amansi.identityinfrastructure.application;

public interface GoogleIdTokenVerifier {

    String verify(String idToken);
}
```

Write `backend/src/main/java/com/amansi/identityinfrastructure/application/GoogleIdTokenVerifierImpl.java`:

```java
package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.infrastructure.JwksIdTokenVerifier;
import com.amansi.platform.api.InvalidCredentialsException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
class GoogleIdTokenVerifierImpl implements GoogleIdTokenVerifier {

    private final JwksIdTokenVerifier delegate;
    private final String clientId;

    GoogleIdTokenVerifierImpl(
            @Value("${amansi.identity.google.jwks-uri}") String jwksUri,
            @Value("${amansi.identity.google.issuer}") String issuer,
            @Value("${amansi.identity.google.client-id}") String clientId) {
        this.delegate = new JwksIdTokenVerifier(jwksUri, issuer);
        this.clientId = clientId;
    }

    @Override
    public String verify(String idToken) {
        if (clientId == null || clientId.isBlank()) {
            throw new IllegalStateException("Google OAuth client ID is not configured");
        }
        try {
            return delegate.verifySubjectAndAudience(idToken, clientId);
        } catch (JwksIdTokenVerifier.VerificationFailedException e) {
            throw new InvalidCredentialsException("invalid Google ID token");
        }
    }
}
```

Write `backend/src/main/java/com/amansi/identityinfrastructure/application/AppleIdTokenVerifier.java`:

```java
package com.amansi.identityinfrastructure.application;

public interface AppleIdTokenVerifier {

    String verify(String idToken);
}
```

Write `backend/src/main/java/com/amansi/identityinfrastructure/application/AppleIdTokenVerifierImpl.java`
— identical structure to `GoogleIdTokenVerifierImpl`, substituting `Apple`/`apple` for
`Google`/`google` throughout (property keys `amansi.identity.apple.*`, error message "invalid
Apple ID token").

- [ ] **Step 6: Run the tests to verify they pass**

Run: `cd backend && ./mvnw test -Dtest=GoogleIdTokenVerifierIntegrationTests,AppleIdTokenVerifierIntegrationTests`
Expected: PASS — all 8 tests green (4 per verifier). The tests' `@Autowired GoogleIdTokenVerifier
verifier` / `@Autowired AppleIdTokenVerifier verifier` fields now autowire the interface, which
Spring resolves to the single real `...Impl` bean — no test file changes needed for this split.

- [ ] **Step 7: Commit**

```bash
cd backend
git add src/main/resources/application.yml src/main/java/com/amansi/identityinfrastructure/infrastructure/JwksIdTokenVerifier.java src/main/java/com/amansi/identityinfrastructure/application/GoogleIdTokenVerifier.java src/main/java/com/amansi/identityinfrastructure/application/GoogleIdTokenVerifierImpl.java src/main/java/com/amansi/identityinfrastructure/application/AppleIdTokenVerifier.java src/main/java/com/amansi/identityinfrastructure/application/AppleIdTokenVerifierImpl.java src/test/java/com/amansi/identityinfrastructure/application/GoogleIdTokenVerifierIntegrationTests.java src/test/java/com/amansi/identityinfrastructure/application/AppleIdTokenVerifierIntegrationTests.java
git commit -m "feat: add Google and Apple ID-token verification via shared JWKS helper"
```

---

## Task 6: Actor-type enforcement filter and Spring Security wiring

**Files:**
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/AuthenticatedActorContext.java`
- Create: `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/ActorTypeAuthenticationFilter.java`
- Modify: `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/SecurityConfig.java`
- Test: `backend/src/test/java/com/amansi/identityinfrastructure/infrastructure/ActorTypeAuthenticationFilterIntegrationTests.java`

**Interfaces:**
- Consumes: `TokenService` (Task 4), `ActorType`/`TokenPurpose` (Task 4). `SecurityConfig` already
  exists from Task 1 (a minimal `permitAll()` config added there specifically to unblock every
  endpoint while Spring Security's dependency is present but no real filter exists yet) — this
  task modifies it, adding the actor-type filter to the chain; it does not create the file fresh.
- Produces: `AuthenticatedActorContext.current(): Optional<AuthenticatedToken>` (thread-local,
  cleared per-request — mirrors `TenantContext`'s exact API shape) — this is the actual
  enforcement mechanism: a request under `/api/v1/customer/**` whose token has `actor_type=DRIVER`
  (or no token, or an invalid one) never reaches a controller method at all. Consumed by every
  future controller in `customer-identity`/`driver-identity` (Tasks 9, 12) that needs to know
  which account is making the request, and available to any later module needing the same.

**This is the concrete mechanism that satisfies "enforce identity separation at the
authentication/authorization level, not just frontend checks."**

- [ ] **Step 1: Write `AuthenticatedActorContext`**

Write `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/AuthenticatedActorContext.java`:

```java
package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.domain.AuthenticatedToken;

import java.util.Optional;

public final class AuthenticatedActorContext {

    private static final ThreadLocal<AuthenticatedToken> CURRENT = new ThreadLocal<>();

    private AuthenticatedActorContext() {
    }

    public static void set(AuthenticatedToken token) {
        CURRENT.set(token);
    }

    public static Optional<AuthenticatedToken> current() {
        return Optional.ofNullable(CURRENT.get());
    }

    public static void clear() {
        CURRENT.remove();
    }
}
```

- [ ] **Step 2: Write the failing integration test**

Write `backend/src/test/java/com/amansi/identityinfrastructure/infrastructure/ActorTypeAuthenticationFilterIntegrationTests.java`
— exercises the filter through real HTTP requests against a diagnostic-only test endpoint added
directly in this test file's `@Configuration`, following the project's existing
`@Profile("test")`-gated diagnostic pattern:

```java
package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Duration;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@Testcontainers
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class ActorTypeAuthenticationFilterIntegrationTests {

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

    @org.springframework.boot.test.context.TestConfiguration
    static class ProbeEndpoint {

        @RestController
        static class ProbeController {

            @GetMapping("/api/v1/customer/probe")
            public String customerProbe() {
                return AuthenticatedActorContext.current()
                    .map(token -> token.accountId().toString())
                    .orElse("none");
            }
        }

        @Bean
        ProbeController probeController() {
            return new ProbeController();
        }
    }

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    @Test
    void requestWithNoTokenIsRejected() throws Exception {
        mockMvc.perform(get("/api/v1/customer/probe"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void requestWithACustomerAccessTokenIsAccepted() throws Exception {
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(get("/api/v1/customer/probe").header("Authorization", "Bearer " + token))
            .andExpect(status().isOk());
    }

    @Test
    void requestWithADriverTokenAgainstACustomerPathIsRejected() throws Exception {
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.DRIVER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(get("/api/v1/customer/probe").header("Authorization", "Bearer " + token))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void requestWithAPhoneVerificationPurposeTokenAgainstAnAccessOnlyPathIsRejected() throws Exception {
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.PHONE_VERIFICATION, Duration.ofMinutes(10));

        mockMvc.perform(get("/api/v1/customer/probe").header("Authorization", "Bearer " + token))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void publicOtpRequestPathIsNeverBlockedByTheFilter() throws Exception {
        mockMvc.perform(get("/api/v1/customer/auth/otp/request-probe"))
            .andExpect(status().isNotFound());
    }
}
```

(The last test asserts `404 Not Found`, not `401`, specifically to prove the filter let the
request through to Spring MVC's routing — a `401` there would mean the filter wrongly blocked a
public path before routing ever got a chance to say "no such endpoint.")

- [ ] **Step 3: Run the test to verify it fails**

Run: `cd backend && ./mvnw test -Dtest=ActorTypeAuthenticationFilterIntegrationTests`
Expected: FAIL — `ActorTypeAuthenticationFilter` doesn't exist yet, and `SecurityConfig` (Task 1)
currently `permitAll()`s everything with no filter, so every request the test expects to be
rejected (401) instead succeeds unprotected.

- [ ] **Step 4: Implement the filter**

Write `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/ActorTypeAuthenticationFilter.java`:

```java
package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platform.api.InvalidCredentialsException;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.LinkedHashMap;

@Component
public class ActorTypeAuthenticationFilter extends OncePerRequestFilter {

    private final TokenService tokenService;
    private final ObjectMapper objectMapper;

    public ActorTypeAuthenticationFilter(TokenService tokenService, ObjectMapper objectMapper) {
        this.tokenService = tokenService;
        this.objectMapper = objectMapper;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        try {
            String path = request.getRequestURI();
            var requirement = resolveRequirement(path);

            if (requirement == null) {
                filterChain.doFilter(request, response);
                return;
            }

            String authHeader = request.getHeader("Authorization");
            if (authHeader == null || !authHeader.startsWith("Bearer ")) {
                writeUnauthorized(response, "missing bearer token");
                return;
            }

            String token = authHeader.substring("Bearer ".length());
            var authenticated = tokenService.validateAccessToken(token, requirement.actorType(), requirement.purpose());
            AuthenticatedActorContext.set(authenticated);

            filterChain.doFilter(request, response);
        } catch (InvalidCredentialsException e) {
            writeUnauthorized(response, e.getMessage());
        } finally {
            AuthenticatedActorContext.clear();
        }
    }

    private Requirement resolveRequirement(String path) {
        if (path.matches("/api/v1/customer/auth/otp/.*")
                || path.equals("/api/v1/customer/auth/google")
                || path.equals("/api/v1/customer/auth/apple")
                || path.equals("/api/v1/customer/auth/refresh")
                || path.matches("/api/v1/driver/auth/otp/.*")
                || path.equals("/api/v1/driver/auth/refresh")) {
            return null;
        }
        if (path.equals("/api/v1/driver/auth/status")) {
            return new Requirement(ActorType.DRIVER, TokenPurpose.STATUS_CHECK);
        }
        if (path.matches("/api/v1/customer/auth/verify-phone/.*")) {
            return new Requirement(ActorType.CUSTOMER, TokenPurpose.PHONE_VERIFICATION);
        }
        if (path.startsWith("/api/v1/customer/")) {
            return new Requirement(ActorType.CUSTOMER, TokenPurpose.ACCESS);
        }
        if (path.startsWith("/api/v1/driver/")) {
            return new Requirement(ActorType.DRIVER, TokenPurpose.ACCESS);
        }
        return null;
    }

    private void writeUnauthorized(HttpServletResponse response, String detail) throws IOException {
        response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
        response.setContentType(MediaType.APPLICATION_PROBLEM_JSON_VALUE);

        var body = new LinkedHashMap<String, Object>();
        body.put("type", "about:blank");
        body.put("title", "Invalid Credentials");
        body.put("status", 401);
        body.put("detail", detail);

        response.getWriter().write(objectMapper.writeValueAsString(body));
    }

    private record Requirement(ActorType actorType, TokenPurpose purpose) {
    }
}
```

- [ ] **Step 5: Modify `SecurityConfig` to add the actor-type filter**

Read the existing `backend/src/main/java/com/amansi/identityinfrastructure/infrastructure/SecurityConfig.java`
first (from Task 1) — it currently has a `securityFilterChain(HttpSecurity http)` bean that only
disables CSRF, sets stateless sessions, and permits every request, with no filter. Modify it to
match the following: add an `ActorTypeAuthenticationFilter actorTypeFilter` parameter to the
bean method, add the `UsernamePasswordAuthenticationFilter` import, and add
`.addFilterBefore(actorTypeFilter, UsernamePasswordAuthenticationFilter.class)` to the chain.
The full resulting file:

```java
package com.amansi.identityinfrastructure.infrastructure;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http, ActorTypeAuthenticationFilter actorTypeFilter) throws Exception {
        http
            .csrf(AbstractHttpConfigurer::disable)
            .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(auth -> auth.anyRequest().permitAll())
            .addFilterBefore(actorTypeFilter, UsernamePasswordAuthenticationFilter.class);

        return http.build();
    }
}
```

(Spring Security itself permits every request — our own `ActorTypeAuthenticationFilter` is the
real gate, running earlier in the chain. This keeps 401 responses in the project's own
`ProblemDetail`-shaped format rather than Spring Security's default error format.)

- [ ] **Step 6: Run the test to verify it passes**

Run: `cd backend && ./mvnw test -Dtest=ActorTypeAuthenticationFilterIntegrationTests`
Expected: PASS — all 5 tests green.

- [ ] **Step 7: Run the full existing test suite to confirm nothing regressed**

Run: `cd backend && ./mvnw test`
Expected: every previously-passing test (tenant isolation, admin bypass, exception handler,
module schema, modularity) still passes — adding Spring Security must not have broken the
existing `/diagnostics/**` endpoints or any other test.

- [ ] **Step 8: Commit**

```bash
cd backend
git add src/main/java/com/amansi/identityinfrastructure/infrastructure/AuthenticatedActorContext.java src/main/java/com/amansi/identityinfrastructure/infrastructure/ActorTypeAuthenticationFilter.java src/main/java/com/amansi/identityinfrastructure/infrastructure/SecurityConfig.java src/test/java/com/amansi/identityinfrastructure/infrastructure/ActorTypeAuthenticationFilterIntegrationTests.java
git commit -m "feat: add actor-type enforcement filter — the real customer/driver separation boundary"
```

---

## Task 7: Identity accounts migration, CustomerAccount domain and persistence

**Files:**
- Create: `backend/src/main/resources/db/migration/V7__identity_accounts.sql`
- Create: `backend/src/main/java/com/amansi/customeridentity/domain/CustomerAccount.java`
- Create: `backend/src/main/java/com/amansi/customeridentity/domain/CustomerAccountRepository.java`
- Create: `backend/src/main/java/com/amansi/customeridentity/infrastructure/CustomerAccountJpaEntity.java`
- Create: `backend/src/main/java/com/amansi/customeridentity/infrastructure/CustomerAccountJpaRepository.java`
- Create: `backend/src/main/java/com/amansi/customeridentity/infrastructure/CustomerAccountRepositoryImpl.java`
- Test: `backend/src/test/java/com/amansi/customeridentity/domain/CustomerAccountTests.java`
- Test: `backend/src/test/java/com/amansi/customeridentity/infrastructure/CustomerAccountRepositoryImplIntegrationTests.java`

**Interfaces:**
- Consumes: `PhoneNumber` (shared kernel).
- Produces: `CustomerAccount` (domain aggregate — `registerViaPhone(PhoneNumber)`,
  `registerViaGoogle(String subject)`, `registerViaApple(String subject)`,
  `verifyPhone(PhoneNumber)`, plus `id()`, `phoneNumber()`, `phoneVerified()`, `googleSubject()`,
  `appleSubject()`, `createdAt()` accessors), `CustomerAccountRepository` (domain interface —
  `findById`, `findByPhoneNumber`, `findByGoogleSubject`, `findByAppleSubject`, `save`) — consumed
  by Task 8 (application layer). Migration also creates `driver_account`, consumed by Task 10.

- [ ] **Step 1: Write the migration**

Write `backend/src/main/resources/db/migration/V7__identity_accounts.sql`:

```sql
create table customeridentity.customer_account (
    id uuid primary key,
    phone_number varchar(20) unique,
    phone_verified boolean not null default false,
    google_subject varchar(255) unique,
    apple_subject varchar(255) unique,
    created_at timestamptz not null default now()
);

create table driveridentity.driver_account (
    id uuid primary key,
    phone_number varchar(20) unique not null,
    status varchar(20) not null default 'PENDING_APPROVAL',
    created_at timestamptz not null default now()
);

grant select, insert, update, delete on customeridentity.customer_account to amansi_app;
grant select, insert, update, delete on driveridentity.driver_account to amansi_app;
```

- [ ] **Step 2: Write the failing domain unit test**

Write `backend/src/test/java/com/amansi/customeridentity/domain/CustomerAccountTests.java`:

```java
package com.amansi.customeridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class CustomerAccountTests {

    @Test
    void registeringViaPhoneMarksPhoneVerifiedImmediately() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000010"));

        assertThat(account.phoneVerified()).isTrue();
        assertThat(account.phoneNumber()).isEqualTo(PhoneNumber.of("+22370000010"));
    }

    @Test
    void registeringViaGoogleStartsUnverified() {
        var account = CustomerAccount.registerViaGoogle("google-sub-1");

        assertThat(account.phoneVerified()).isFalse();
        assertThat(account.phoneNumber()).isNull();
        assertThat(account.googleSubject()).isEqualTo("google-sub-1");
    }

    @Test
    void registeringViaAppleStartsUnverified() {
        var account = CustomerAccount.registerViaApple("apple-sub-1");

        assertThat(account.phoneVerified()).isFalse();
        assertThat(account.appleSubject()).isEqualTo("apple-sub-1");
    }

    @Test
    void verifyingPhoneLinksTheNumberAndMarksVerified() {
        var account = CustomerAccount.registerViaGoogle("google-sub-2");

        account.verifyPhone(PhoneNumber.of("+22370000011"));

        assertThat(account.phoneVerified()).isTrue();
        assertThat(account.phoneNumber()).isEqualTo(PhoneNumber.of("+22370000011"));
    }

    @Test
    void everyNewAccountHasAUniqueId() {
        var first = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000012"));
        var second = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000013"));

        assertThat(first.id()).isNotEqualTo(second.id());
    }
}
```

- [ ] **Step 3: Run the test to verify it fails**

Run: `cd backend && ./mvnw test -Dtest=CustomerAccountTests`
Expected: FAIL — `CustomerAccount` doesn't exist yet.

- [ ] **Step 4: Implement `CustomerAccount`**

Write `backend/src/main/java/com/amansi/customeridentity/domain/CustomerAccount.java`:

```java
package com.amansi.customeridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;

import java.time.Instant;
import java.util.UUID;

public class CustomerAccount {

    private final UUID id;
    private PhoneNumber phoneNumber;
    private boolean phoneVerified;
    private final String googleSubject;
    private final String appleSubject;
    private final Instant createdAt;

    private CustomerAccount(UUID id, PhoneNumber phoneNumber, boolean phoneVerified,
            String googleSubject, String appleSubject, Instant createdAt) {
        this.id = id;
        this.phoneNumber = phoneNumber;
        this.phoneVerified = phoneVerified;
        this.googleSubject = googleSubject;
        this.appleSubject = appleSubject;
        this.createdAt = createdAt;
    }

    public static CustomerAccount registerViaPhone(PhoneNumber phoneNumber) {
        return new CustomerAccount(UUID.randomUUID(), phoneNumber, true, null, null, Instant.now());
    }

    public static CustomerAccount registerViaGoogle(String googleSubject) {
        return new CustomerAccount(UUID.randomUUID(), null, false, googleSubject, null, Instant.now());
    }

    public static CustomerAccount registerViaApple(String appleSubject) {
        return new CustomerAccount(UUID.randomUUID(), null, false, null, appleSubject, Instant.now());
    }

    public static CustomerAccount reconstitute(UUID id, PhoneNumber phoneNumber, boolean phoneVerified,
            String googleSubject, String appleSubject, Instant createdAt) {
        return new CustomerAccount(id, phoneNumber, phoneVerified, googleSubject, appleSubject, createdAt);
    }

    public void verifyPhone(PhoneNumber phoneNumber) {
        this.phoneNumber = phoneNumber;
        this.phoneVerified = true;
    }

    public UUID id() {
        return id;
    }

    public PhoneNumber phoneNumber() {
        return phoneNumber;
    }

    public boolean phoneVerified() {
        return phoneVerified;
    }

    public String googleSubject() {
        return googleSubject;
    }

    public String appleSubject() {
        return appleSubject;
    }

    public Instant createdAt() {
        return createdAt;
    }
}
```

- [ ] **Step 5: Run the test to verify it passes**

Run: `cd backend && ./mvnw test -Dtest=CustomerAccountTests`
Expected: PASS — all 5 tests green.

- [ ] **Step 6: Write `CustomerAccountRepository` (domain interface)**

Write `backend/src/main/java/com/amansi/customeridentity/domain/CustomerAccountRepository.java`:

```java
package com.amansi.customeridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;

import java.util.Optional;
import java.util.UUID;

public interface CustomerAccountRepository {

    Optional<CustomerAccount> findById(UUID id);

    Optional<CustomerAccount> findByPhoneNumber(PhoneNumber phoneNumber);

    Optional<CustomerAccount> findByGoogleSubject(String googleSubject);

    Optional<CustomerAccount> findByAppleSubject(String appleSubject);

    CustomerAccount save(CustomerAccount account);
}
```

- [ ] **Step 7: Write the failing repository integration test**

Write `backend/src/test/java/com/amansi/customeridentity/infrastructure/CustomerAccountRepositoryImplIntegrationTests.java`:

```java
package com.amansi.customeridentity.infrastructure;

import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class CustomerAccountRepositoryImplIntegrationTests {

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
    CustomerAccountRepository repository;

    @Test
    void savingThenFindingByIdRoundTrips() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000020"));

        repository.save(account);
        Optional<CustomerAccount> found = repository.findById(account.id());

        assertThat(found).isPresent();
        assertThat(found.get().phoneNumber()).isEqualTo(PhoneNumber.of("+22370000020"));
        assertThat(found.get().phoneVerified()).isTrue();
    }

    @Test
    void findingByPhoneNumberWorks() {
        var account = CustomerAccount.registerViaPhone(PhoneNumber.of("+22370000021"));
        repository.save(account);

        Optional<CustomerAccount> found = repository.findByPhoneNumber(PhoneNumber.of("+22370000021"));

        assertThat(found).isPresent();
        assertThat(found.get().id()).isEqualTo(account.id());
    }

    @Test
    void findingByGoogleSubjectWorks() {
        var account = CustomerAccount.registerViaGoogle("google-sub-integration-1");
        repository.save(account);

        Optional<CustomerAccount> found = repository.findByGoogleSubject("google-sub-integration-1");

        assertThat(found).isPresent();
        assertThat(found.get().phoneVerified()).isFalse();
    }

    @Test
    void findingByAppleSubjectWorks() {
        var account = CustomerAccount.registerViaApple("apple-sub-integration-1");
        repository.save(account);

        Optional<CustomerAccount> found = repository.findByAppleSubject("apple-sub-integration-1");

        assertThat(found).isPresent();
    }

    @Test
    void findingByUnknownIdReturnsEmpty() {
        Optional<CustomerAccount> found = repository.findById(UUID.randomUUID());

        assertThat(found).isEmpty();
    }

    @Test
    void updatingAnExistingAccountPersistsTheChange() {
        var account = CustomerAccount.registerViaGoogle("google-sub-integration-2");
        repository.save(account);

        account.verifyPhone(PhoneNumber.of("+22370000022"));
        repository.save(account);

        Optional<CustomerAccount> found = repository.findById(account.id());
        assertThat(found).isPresent();
        assertThat(found.get().phoneVerified()).isTrue();
        assertThat(found.get().phoneNumber()).isEqualTo(PhoneNumber.of("+22370000022"));
    }
}
```

- [ ] **Step 8: Run the test to verify it fails**

Run: `cd backend && ./mvnw test -Dtest=CustomerAccountRepositoryImplIntegrationTests`
Expected: FAIL — the JPA entity/repository classes don't exist yet.

- [ ] **Step 9: Implement the JPA entity, Spring Data repository, and repository adapter**

Write `backend/src/main/java/com/amansi/customeridentity/infrastructure/CustomerAccountJpaEntity.java`:

```java
package com.amansi.customeridentity.infrastructure;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "customer_account", schema = "customeridentity")
public class CustomerAccountJpaEntity {

    @Id
    private UUID id;

    @Column(name = "phone_number")
    private String phoneNumber;

    @Column(name = "phone_verified", nullable = false)
    private boolean phoneVerified;

    @Column(name = "google_subject")
    private String googleSubject;

    @Column(name = "apple_subject")
    private String appleSubject;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected CustomerAccountJpaEntity() {
    }

    public CustomerAccountJpaEntity(UUID id, String phoneNumber, boolean phoneVerified,
            String googleSubject, String appleSubject, Instant createdAt) {
        this.id = id;
        this.phoneNumber = phoneNumber;
        this.phoneVerified = phoneVerified;
        this.googleSubject = googleSubject;
        this.appleSubject = appleSubject;
        this.createdAt = createdAt;
    }

    public UUID getId() {
        return id;
    }

    public String getPhoneNumber() {
        return phoneNumber;
    }

    public boolean isPhoneVerified() {
        return phoneVerified;
    }

    public String getGoogleSubject() {
        return googleSubject;
    }

    public String getAppleSubject() {
        return appleSubject;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }
}
```

Write `backend/src/main/java/com/amansi/customeridentity/infrastructure/CustomerAccountJpaRepository.java`:

```java
package com.amansi.customeridentity.infrastructure;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

interface CustomerAccountJpaRepository extends JpaRepository<CustomerAccountJpaEntity, UUID> {

    Optional<CustomerAccountJpaEntity> findByPhoneNumber(String phoneNumber);

    Optional<CustomerAccountJpaEntity> findByGoogleSubject(String googleSubject);

    Optional<CustomerAccountJpaEntity> findByAppleSubject(String appleSubject);
}
```

Write `backend/src/main/java/com/amansi/customeridentity/infrastructure/CustomerAccountRepositoryImpl.java`:

```java
package com.amansi.customeridentity.infrastructure;

import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.sharedkernel.PhoneNumber;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.UUID;

@Repository
class CustomerAccountRepositoryImpl implements CustomerAccountRepository {

    private final CustomerAccountJpaRepository jpaRepository;

    CustomerAccountRepositoryImpl(CustomerAccountJpaRepository jpaRepository) {
        this.jpaRepository = jpaRepository;
    }

    @Override
    public Optional<CustomerAccount> findById(UUID id) {
        return jpaRepository.findById(id).map(this::toDomain);
    }

    @Override
    public Optional<CustomerAccount> findByPhoneNumber(PhoneNumber phoneNumber) {
        return jpaRepository.findByPhoneNumber(phoneNumber.value()).map(this::toDomain);
    }

    @Override
    public Optional<CustomerAccount> findByGoogleSubject(String googleSubject) {
        return jpaRepository.findByGoogleSubject(googleSubject).map(this::toDomain);
    }

    @Override
    public Optional<CustomerAccount> findByAppleSubject(String appleSubject) {
        return jpaRepository.findByAppleSubject(appleSubject).map(this::toDomain);
    }

    @Override
    public CustomerAccount save(CustomerAccount account) {
        var entity = new CustomerAccountJpaEntity(
            account.id(),
            account.phoneNumber() != null ? account.phoneNumber().value() : null,
            account.phoneVerified(),
            account.googleSubject(),
            account.appleSubject(),
            account.createdAt());
        var saved = jpaRepository.save(entity);
        return toDomain(saved);
    }

    private CustomerAccount toDomain(CustomerAccountJpaEntity entity) {
        return CustomerAccount.reconstitute(
            entity.getId(),
            entity.getPhoneNumber() != null ? PhoneNumber.of(entity.getPhoneNumber()) : null,
            entity.isPhoneVerified(),
            entity.getGoogleSubject(),
            entity.getAppleSubject(),
            entity.getCreatedAt());
    }
}
```

- [ ] **Step 10: Run the test to verify it passes**

Run: `cd backend && ./mvnw test -Dtest=CustomerAccountRepositoryImplIntegrationTests`
Expected: PASS — all 6 tests green.

- [ ] **Step 11: Commit**

```bash
cd backend
git add src/main/resources/db/migration/V7__identity_accounts.sql src/main/java/com/amansi/customeridentity/domain/CustomerAccount.java src/main/java/com/amansi/customeridentity/domain/CustomerAccountRepository.java src/main/java/com/amansi/customeridentity/infrastructure/CustomerAccountJpaEntity.java src/main/java/com/amansi/customeridentity/infrastructure/CustomerAccountJpaRepository.java src/main/java/com/amansi/customeridentity/infrastructure/CustomerAccountRepositoryImpl.java src/test/java/com/amansi/customeridentity/domain/CustomerAccountTests.java src/test/java/com/amansi/customeridentity/infrastructure/CustomerAccountRepositoryImplIntegrationTests.java
git commit -m "feat: add identity accounts migration and CustomerAccount domain/persistence"
```

---

## Task 8: Customer authentication application service

**Files:**
- Create: `backend/src/main/java/com/amansi/customeridentity/domain/OAuthAuthenticationResult.java`
- Create: `backend/src/main/java/com/amansi/customeridentity/domain/AuthenticatedResult.java`
- Create: `backend/src/main/java/com/amansi/customeridentity/domain/PhoneVerificationRequiredResult.java`
- Create: `backend/src/main/java/com/amansi/customeridentity/application/CustomerAuthenticationService.java`
- Test: `backend/src/test/java/com/amansi/customeridentity/application/CustomerAuthenticationServiceIntegrationTests.java`

**Interfaces:**
- Consumes: `OtpService`, `TokenService`, `GoogleIdTokenVerifier`, `AppleIdTokenVerifier`
  (Tasks 3-5), `CustomerAccountRepository` (Task 7).
- Produces: `CustomerAuthenticationService.requestPhoneOtp(PhoneNumber): void`,
  `.verifyPhoneOtpAndAuthenticate(PhoneNumber, String code): TokenPair`,
  `.authenticateWithGoogle(String idToken): OAuthAuthenticationResult`,
  `.authenticateWithApple(String idToken): OAuthAuthenticationResult`,
  `.requestLinkPhoneOtp(UUID accountId, PhoneNumber): void`,
  `.completePhoneLinkAndAuthenticate(UUID accountId, PhoneNumber, String code): TokenPair`,
  `.refresh(String refreshToken): TokenPair` — consumed by Task 9 (REST controllers).

- [ ] **Step 1: Write the result types**

Write `backend/src/main/java/com/amansi/customeridentity/domain/OAuthAuthenticationResult.java`:

```java
package com.amansi.customeridentity.domain;

public sealed interface OAuthAuthenticationResult permits AuthenticatedResult, PhoneVerificationRequiredResult {
}
```

Write `backend/src/main/java/com/amansi/customeridentity/domain/AuthenticatedResult.java`:

```java
package com.amansi.customeridentity.domain;

import com.amansi.identityinfrastructure.domain.TokenPair;

public record AuthenticatedResult(TokenPair tokenPair) implements OAuthAuthenticationResult {
}
```

Write `backend/src/main/java/com/amansi/customeridentity/domain/PhoneVerificationRequiredResult.java`:

```java
package com.amansi.customeridentity.domain;

public record PhoneVerificationRequiredResult(String verificationToken) implements OAuthAuthenticationResult {
}
```

- [ ] **Step 2: Write the failing integration test**

Write `backend/src/test/java/com/amansi/customeridentity/application/CustomerAuthenticationServiceIntegrationTests.java`:

```java
package com.amansi.customeridentity.application;

import com.amansi.customeridentity.domain.AuthenticatedResult;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.customeridentity.domain.PhoneVerificationRequiredResult;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class CustomerAuthenticationServiceIntegrationTests {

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

    @Autowired
    CustomerAuthenticationService service;

    @Autowired
    CustomerAccountRepository accountRepository;

    @Autowired
    TokenService tokenService;

    @Autowired
    RedisTemplate<String, String> redisTemplate;

    private String currentOtpCode(String purpose, String phone) {
        return redisTemplate.<String, String>opsForHash().get("otp:%s:%s".formatted(purpose, phone), "code");
    }

    @Test
    void phoneOtpFlowCreatesANewVerifiedAccountAndIssuesATokenPair() {
        var phone = PhoneNumber.of("+22371000001");
        service.requestPhoneOtp(phone);
        String code = currentOtpCode("CUSTOMER_PHONE_AUTH", "+22371000001");

        var tokenPair = service.verifyPhoneOtpAndAuthenticate(phone, code);

        var authenticated = tokenService.validateAccessToken(tokenPair.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS);
        var account = accountRepository.findById(authenticated.accountId());
        assertThat(account).isPresent();
        assertThat(account.get().phoneVerified()).isTrue();
    }

    @Test
    void phoneOtpFlowFindsTheExistingAccountOnASecondAuthentication() {
        var phone = PhoneNumber.of("+22371000002");
        service.requestPhoneOtp(phone);
        var firstPair = service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("CUSTOMER_PHONE_AUTH", "+22371000002"));
        var firstAccountId = tokenService.validateAccessToken(firstPair.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS).accountId();

        service.requestPhoneOtp(phone);
        var secondPair = service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("CUSTOMER_PHONE_AUTH", "+22371000002"));
        var secondAccountId = tokenService.validateAccessToken(secondPair.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS).accountId();

        assertThat(secondAccountId).isEqualTo(firstAccountId);
    }

    @Test
    void googleAuthenticationForANewAccountRequiresPhoneVerification() {
        var result = service.authenticateWithGoogle(fakeVerifiedGoogleIdToken("google-sub-flow-1"));

        assertThat(result).isInstanceOf(PhoneVerificationRequiredResult.class);
    }

    @Test
    void completingPhoneLinkAfterGoogleIssuesAFullyAuthenticatedTokenPair() {
        var result = (PhoneVerificationRequiredResult) service.authenticateWithGoogle(fakeVerifiedGoogleIdToken("google-sub-flow-2"));
        var verified = tokenService.validateAccessToken(result.verificationToken(), ActorType.CUSTOMER, TokenPurpose.PHONE_VERIFICATION);

        var phone = PhoneNumber.of("+22371000003");
        service.requestLinkPhoneOtp(verified.accountId(), phone);
        String code = currentOtpCode("CUSTOMER_LINK_PHONE", "+22371000003");

        var tokenPair = service.completePhoneLinkAndAuthenticate(verified.accountId(), phone, code);

        var authenticated = tokenService.validateAccessToken(tokenPair.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS);
        var account = accountRepository.findById(authenticated.accountId());
        assertThat(account).isPresent();
        assertThat(account.get().phoneVerified()).isTrue();
        assertThat(account.get().phoneNumber()).isEqualTo(phone);
    }

    @Test
    void refreshingATokenPairIssuesANewOne() {
        var phone = PhoneNumber.of("+22371000004");
        service.requestPhoneOtp(phone);
        var original = service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("CUSTOMER_PHONE_AUTH", "+22371000004"));

        var refreshed = service.refresh(original.refreshToken());

        assertThat(refreshed.accessToken()).isNotEqualTo(original.accessToken());
    }

    private String fakeVerifiedGoogleIdToken(String subject) {
        return "test-only-not-a-real-jwt:" + subject;
    }
}
```

Note: `fakeVerifiedGoogleIdToken` pairs with the test-only fake `GoogleIdTokenVerifier` bean added
in Step 4 below — this test is about the *application service's* branching logic (new-vs-existing
account, verified-vs-unverified), not about re-proving JWKS verification mechanics, which Task 5's
own WireMock-backed tests already cover. This is the one place in this plan a test double is
justified beyond Task 5's WireMock JWKS stub, and Step 4 scopes it narrowly (only within this test
class's Spring context, via `@Primary`, never touching the real beans used elsewhere).

- [ ] **Step 3: Run the test to verify it fails**

Run: `cd backend && ./mvnw test -Dtest=CustomerAuthenticationServiceIntegrationTests`
Expected: FAIL — `CustomerAuthenticationService` doesn't exist yet.

- [ ] **Step 4: Add a test-only fake verifier bean**

Add a `@TestConfiguration` inner class to `CustomerAuthenticationServiceIntegrationTests` that
provides `@Primary` test-double beans for `GoogleIdTokenVerifier` and `AppleIdTokenVerifier`
(both already interfaces per Task 5),
overriding the real ones only within this test class's Spring context:

```java
    @org.springframework.boot.test.context.TestConfiguration
    static class FakeVerifierConfig {

        @org.springframework.context.annotation.Bean
        @org.springframework.context.annotation.Primary
        com.amansi.identityinfrastructure.application.GoogleIdTokenVerifier googleIdTokenVerifier() {
            return idToken -> idToken.replace("test-only-not-a-real-jwt:", "");
        }
    }
```

Since `GoogleIdTokenVerifier` is already a single-method interface (Task 5), Spring accepts this
`@Primary` lambda-backed bean directly — `googleIdTokenVerifier()`'s lambda implements the
interface's single `verify(String)` method, satisfying `fakeVerifiedGoogleIdToken`'s counterpart
in the test with no other test changes needed: `fakeVerifiedGoogleIdToken("google-sub-flow-1")`
returns `"test-only-not-a-real-jwt:google-sub-flow-1"`, and the fake bean strips the prefix back
off, returning `"google-sub-flow-1"` as the verified subject.

- [ ] **Step 5: Implement `CustomerAuthenticationService`**

Write `backend/src/main/java/com/amansi/customeridentity/application/CustomerAuthenticationService.java`:

```java
package com.amansi.customeridentity.application;

import com.amansi.customeridentity.domain.AuthenticatedResult;
import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.customeridentity.domain.OAuthAuthenticationResult;
import com.amansi.customeridentity.domain.PhoneVerificationRequiredResult;
import com.amansi.identityinfrastructure.application.AppleIdTokenVerifier;
import com.amansi.identityinfrastructure.application.GoogleIdTokenVerifier;
import com.amansi.identityinfrastructure.application.OtpService;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.OtpPurpose;
import com.amansi.identityinfrastructure.domain.TokenPair;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.sharedkernel.PhoneNumber;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.util.UUID;

@Service
public class CustomerAuthenticationService {

    private final OtpService otpService;
    private final TokenService tokenService;
    private final GoogleIdTokenVerifier googleIdTokenVerifier;
    private final AppleIdTokenVerifier appleIdTokenVerifier;
    private final CustomerAccountRepository accountRepository;

    public CustomerAuthenticationService(OtpService otpService, TokenService tokenService,
            GoogleIdTokenVerifier googleIdTokenVerifier, AppleIdTokenVerifier appleIdTokenVerifier,
            CustomerAccountRepository accountRepository) {
        this.otpService = otpService;
        this.tokenService = tokenService;
        this.googleIdTokenVerifier = googleIdTokenVerifier;
        this.appleIdTokenVerifier = appleIdTokenVerifier;
        this.accountRepository = accountRepository;
    }

    public void requestPhoneOtp(PhoneNumber phoneNumber) {
        otpService.requestOtp(phoneNumber, OtpPurpose.CUSTOMER_PHONE_AUTH);
    }

    @Transactional
    public TokenPair verifyPhoneOtpAndAuthenticate(PhoneNumber phoneNumber, String code) {
        otpService.verifyOtp(phoneNumber, OtpPurpose.CUSTOMER_PHONE_AUTH, code);

        var account = accountRepository.findByPhoneNumber(phoneNumber)
            .orElseGet(() -> accountRepository.save(CustomerAccount.registerViaPhone(phoneNumber)));

        return tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER);
    }

    @Transactional
    public OAuthAuthenticationResult authenticateWithGoogle(String idToken) {
        String subject = googleIdTokenVerifier.verify(idToken);
        var account = accountRepository.findByGoogleSubject(subject)
            .orElseGet(() -> accountRepository.save(CustomerAccount.registerViaGoogle(subject)));

        return resultFor(account);
    }

    @Transactional
    public OAuthAuthenticationResult authenticateWithApple(String idToken) {
        String subject = appleIdTokenVerifier.verify(idToken);
        var account = accountRepository.findByAppleSubject(subject)
            .orElseGet(() -> accountRepository.save(CustomerAccount.registerViaApple(subject)));

        return resultFor(account);
    }

    private OAuthAuthenticationResult resultFor(CustomerAccount account) {
        if (account.phoneVerified()) {
            return new AuthenticatedResult(tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER));
        }
        String verificationToken = tokenService.issueAccessToken(
            account.id(), ActorType.CUSTOMER, TokenPurpose.PHONE_VERIFICATION, Duration.ofMinutes(10));
        return new PhoneVerificationRequiredResult(verificationToken);
    }

    public void requestLinkPhoneOtp(UUID accountId, PhoneNumber phoneNumber) {
        otpService.requestOtp(phoneNumber, OtpPurpose.CUSTOMER_LINK_PHONE);
    }

    @Transactional
    public TokenPair completePhoneLinkAndAuthenticate(UUID accountId, PhoneNumber phoneNumber, String code) {
        otpService.verifyOtp(phoneNumber, OtpPurpose.CUSTOMER_LINK_PHONE, code);

        var account = accountRepository.findById(accountId)
            .orElseThrow(() -> new IllegalStateException("account not found for verified phone-verification token"));
        account.verifyPhone(phoneNumber);
        accountRepository.save(account);

        return tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER);
    }

    public TokenPair refresh(String refreshToken) {
        return tokenService.rotateRefreshToken(refreshToken, ActorType.CUSTOMER);
    }
}
```

- [ ] **Step 6: Run the test to verify it passes**

Run: `cd backend && ./mvnw test -Dtest=CustomerAuthenticationServiceIntegrationTests`
Expected: PASS — all 5 tests green.

- [ ] **Step 7: Commit**

```bash
cd backend
git add src/main/java/com/amansi/customeridentity/domain/OAuthAuthenticationResult.java src/main/java/com/amansi/customeridentity/domain/AuthenticatedResult.java src/main/java/com/amansi/customeridentity/domain/PhoneVerificationRequiredResult.java src/main/java/com/amansi/customeridentity/application/CustomerAuthenticationService.java src/test/java/com/amansi/customeridentity/application/CustomerAuthenticationServiceIntegrationTests.java
git commit -m "feat: add CustomerAuthenticationService orchestrating OTP, OAuth, and token issuance"
```

---

## Task 9: Customer authentication REST endpoints

**Files:**
- Create: `backend/src/main/java/com/amansi/customeridentity/interfaces/PhoneOtpRequest.java`
- Create: `backend/src/main/java/com/amansi/customeridentity/interfaces/OtpVerifyRequest.java`
- Create: `backend/src/main/java/com/amansi/customeridentity/interfaces/IdTokenRequest.java`
- Create: `backend/src/main/java/com/amansi/customeridentity/interfaces/RefreshRequest.java`
- Create: `backend/src/main/java/com/amansi/customeridentity/interfaces/TokenPairResponse.java`
- Create: `backend/src/main/java/com/amansi/customeridentity/interfaces/OAuthAuthenticationResponse.java`
- Create: `backend/src/main/java/com/amansi/customeridentity/interfaces/CustomerAuthController.java`
- Test: `backend/src/test/java/com/amansi/customeridentity/interfaces/CustomerAuthControllerIntegrationTests.java`

**Interfaces:**
- Consumes: `CustomerAuthenticationService` (Task 8), `AuthenticatedActorContext` (Task 6).
- Produces: 7 REST endpoints under `/api/v1/customer/auth/**` — this task, together with Task 6's
  enforcement filter, is the concrete end-to-end proof that the whole customer authentication
  flow (and its separation from Driver) actually works over real HTTP, so no separate top-to-
  bottom "integration test" task is needed beyond this one and Task 12's driver equivalent.

- [ ] **Step 1: Write the DTOs**

Write `backend/src/main/java/com/amansi/customeridentity/interfaces/PhoneOtpRequest.java`:

```java
package com.amansi.customeridentity.interfaces;

import jakarta.validation.constraints.Pattern;

public record PhoneOtpRequest(
    @Pattern(regexp = "^\\+[1-9]\\d{7,14}$", message = "must be a valid E.164 phone number") String phoneNumber
) {
}
```

Write `backend/src/main/java/com/amansi/customeridentity/interfaces/OtpVerifyRequest.java`:

```java
package com.amansi.customeridentity.interfaces;

import jakarta.validation.constraints.Pattern;

public record OtpVerifyRequest(
    @Pattern(regexp = "^\\+[1-9]\\d{7,14}$", message = "must be a valid E.164 phone number") String phoneNumber,
    @Pattern(regexp = "^\\d{6}$", message = "must be a 6-digit code") String code
) {
}
```

Write `backend/src/main/java/com/amansi/customeridentity/interfaces/IdTokenRequest.java`:

```java
package com.amansi.customeridentity.interfaces;

import jakarta.validation.constraints.NotBlank;

public record IdTokenRequest(
    @NotBlank String idToken
) {
}
```

Write `backend/src/main/java/com/amansi/customeridentity/interfaces/RefreshRequest.java`:

```java
package com.amansi.customeridentity.interfaces;

import jakarta.validation.constraints.NotBlank;

public record RefreshRequest(
    @NotBlank String refreshToken
) {
}
```

Write `backend/src/main/java/com/amansi/customeridentity/interfaces/TokenPairResponse.java`:

```java
package com.amansi.customeridentity.interfaces;

import com.amansi.identityinfrastructure.domain.TokenPair;

public record TokenPairResponse(String accessToken, String refreshToken) {

    public static TokenPairResponse from(TokenPair pair) {
        return new TokenPairResponse(pair.accessToken(), pair.refreshToken());
    }
}
```

Write `backend/src/main/java/com/amansi/customeridentity/interfaces/OAuthAuthenticationResponse.java`:

```java
package com.amansi.customeridentity.interfaces;

import com.amansi.customeridentity.domain.AuthenticatedResult;
import com.amansi.customeridentity.domain.OAuthAuthenticationResult;
import com.amansi.customeridentity.domain.PhoneVerificationRequiredResult;

public record OAuthAuthenticationResponse(
    boolean phoneVerificationRequired,
    String accessToken,
    String refreshToken,
    String verificationToken
) {

    public static OAuthAuthenticationResponse from(OAuthAuthenticationResult result) {
        return switch (result) {
            case AuthenticatedResult authenticated -> new OAuthAuthenticationResponse(
                false, authenticated.tokenPair().accessToken(), authenticated.tokenPair().refreshToken(), null);
            case PhoneVerificationRequiredResult pending -> new OAuthAuthenticationResponse(
                true, null, null, pending.verificationToken());
        };
    }
}
```

- [ ] **Step 2: Write the failing controller integration test**

Write `backend/src/test/java/com/amansi/customeridentity/interfaces/CustomerAuthControllerIntegrationTests.java`:

```java
package com.amansi.customeridentity.interfaces;

import com.amansi.identityinfrastructure.application.AppleIdTokenVerifier;
import com.amansi.identityinfrastructure.application.GoogleIdTokenVerifier;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Duration;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@Testcontainers
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CustomerAuthControllerIntegrationTests {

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
        registry.add("amansi.security.jwt-secret", () -> "a".repeat(32));
    }

    @TestConfiguration
    static class FakeVerifierConfig {

        @Bean
        @Primary
        GoogleIdTokenVerifier googleIdTokenVerifier() {
            return idToken -> idToken.replace("test-only-not-a-real-jwt:", "");
        }

        @Bean
        @Primary
        AppleIdTokenVerifier appleIdTokenVerifier() {
            return idToken -> idToken.replace("test-only-not-a-real-jwt:", "");
        }
    }

    @Autowired
    MockMvc mockMvc;

    @Autowired
    ObjectMapper objectMapper;

    @Autowired
    RedisTemplate<String, String> redisTemplate;

    @Autowired
    TokenService tokenService;

    private String currentOtpCode(String purpose, String phone) {
        return redisTemplate.<String, String>opsForHash().get("otp:%s:%s".formatted(purpose, phone), "code");
    }

    @Test
    void fullPhoneOtpFlowReturnsAWorkingTokenPair() throws Exception {
        String phone = "+22372000001";

        mockMvc.perform(post("/api/v1/customer/auth/otp/request")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))))
            .andExpect(status().isAccepted());

        String code = currentOtpCode("CUSTOMER_PHONE_AUTH", phone);

        mockMvc.perform(post("/api/v1/customer/auth/otp/verify")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, code))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.accessToken").isNotEmpty())
            .andExpect(jsonPath("$.refreshToken").isNotEmpty());
    }

    @Test
    void requestingOtpWithAMalformedPhoneNumberIsRejected() throws Exception {
        mockMvc.perform(post("/api/v1/customer/auth/otp/request")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PhoneOtpRequest("not-a-phone-number"))))
            .andExpect(status().isBadRequest());
    }

    @Test
    void googleFlowThenPhoneLinkFlowReturnsAWorkingTokenPair() throws Exception {
        String idToken = "test-only-not-a-real-jwt:google-sub-controller-1";

        var googleResponse = mockMvc.perform(post("/api/v1/customer/auth/google")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new IdTokenRequest(idToken))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.phoneVerificationRequired").value(true))
            .andReturn();

        var oauthResult = objectMapper.readValue(googleResponse.getResponse().getContentAsString(), OAuthAuthenticationResponse.class);
        String verificationToken = oauthResult.verificationToken();
        String phone = "+22372000002";

        mockMvc.perform(post("/api/v1/customer/auth/verify-phone/otp/request")
                .header("Authorization", "Bearer " + verificationToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))))
            .andExpect(status().isAccepted());

        String code = currentOtpCode("CUSTOMER_LINK_PHONE", phone);

        mockMvc.perform(post("/api/v1/customer/auth/verify-phone/otp/verify")
                .header("Authorization", "Bearer " + verificationToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, code))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.accessToken").isNotEmpty());
    }

    @Test
    void verifyPhoneEndpointRejectsAFullAccessTokenInsteadOfAPhoneVerificationToken() throws Exception {
        String accessToken = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(post("/api/v1/customer/auth/verify-phone/otp/request")
                .header("Authorization", "Bearer " + accessToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PhoneOtpRequest("+22372000003"))))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void aDriverTokenCannotReachAnyCustomerEndpointRequiringAuthentication() throws Exception {
        String driverAccessToken = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.DRIVER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(post("/api/v1/customer/auth/verify-phone/otp/request")
                .header("Authorization", "Bearer " + driverAccessToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PhoneOtpRequest("+22372000004"))))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void refreshEndpointIssuesANewTokenPair() throws Exception {
        String phone = "+22372000005";
        mockMvc.perform(post("/api/v1/customer/auth/otp/request")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))));
        String code = currentOtpCode("CUSTOMER_PHONE_AUTH", phone);

        var verifyResponse = mockMvc.perform(post("/api/v1/customer/auth/otp/verify")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, code))))
            .andReturn();
        var tokenPair = objectMapper.readValue(verifyResponse.getResponse().getContentAsString(), TokenPairResponse.class);

        mockMvc.perform(post("/api/v1/customer/auth/refresh")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new RefreshRequest(tokenPair.refreshToken()))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.accessToken").isNotEmpty());
    }
}
```

- [ ] **Step 3: Run the test to verify it fails**

Run: `cd backend && ./mvnw test -Dtest=CustomerAuthControllerIntegrationTests`
Expected: FAIL — `CustomerAuthController` doesn't exist yet.

- [ ] **Step 4: Implement `CustomerAuthController`**

Write `backend/src/main/java/com/amansi/customeridentity/interfaces/CustomerAuthController.java`:

```java
package com.amansi.customeridentity.interfaces;

import com.amansi.customeridentity.application.CustomerAuthenticationService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.PhoneNumber;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/customer/auth")
public class CustomerAuthController {

    private final CustomerAuthenticationService service;

    public CustomerAuthController(CustomerAuthenticationService service) {
        this.service = service;
    }

    @PostMapping("/otp/request")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public void requestOtp(@Valid @RequestBody PhoneOtpRequest request) {
        service.requestPhoneOtp(PhoneNumber.of(request.phoneNumber()));
    }

    @PostMapping("/otp/verify")
    public TokenPairResponse verifyOtp(@Valid @RequestBody OtpVerifyRequest request) {
        var tokenPair = service.verifyPhoneOtpAndAuthenticate(PhoneNumber.of(request.phoneNumber()), request.code());
        return TokenPairResponse.from(tokenPair);
    }

    @PostMapping("/google")
    public OAuthAuthenticationResponse google(@Valid @RequestBody IdTokenRequest request) {
        return OAuthAuthenticationResponse.from(service.authenticateWithGoogle(request.idToken()));
    }

    @PostMapping("/apple")
    public OAuthAuthenticationResponse apple(@Valid @RequestBody IdTokenRequest request) {
        return OAuthAuthenticationResponse.from(service.authenticateWithApple(request.idToken()));
    }

    @PostMapping("/verify-phone/otp/request")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public void requestLinkPhoneOtp(@Valid @RequestBody PhoneOtpRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.requestLinkPhoneOtp(accountId, PhoneNumber.of(request.phoneNumber()));
    }

    @PostMapping("/verify-phone/otp/verify")
    public TokenPairResponse completePhoneLink(@Valid @RequestBody OtpVerifyRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        var tokenPair = service.completePhoneLinkAndAuthenticate(accountId, PhoneNumber.of(request.phoneNumber()), request.code());
        return TokenPairResponse.from(tokenPair);
    }

    @PostMapping("/refresh")
    public TokenPairResponse refresh(@Valid @RequestBody RefreshRequest request) {
        return TokenPairResponse.from(service.refresh(request.refreshToken()));
    }
}
```

- [ ] **Step 5: Run the test to verify it passes**

Run: `cd backend && ./mvnw test -Dtest=CustomerAuthControllerIntegrationTests`
Expected: PASS — all 6 tests green.

- [ ] **Step 6: Run the full existing test suite to confirm nothing regressed**

Run: `cd backend && ./mvnw test`
Expected: every test in the project passes.

- [ ] **Step 7: Commit**

```bash
cd backend
git add src/main/java/com/amansi/customeridentity/interfaces/
git add src/test/java/com/amansi/customeridentity/interfaces/
git commit -m "feat: add customer authentication REST endpoints"
```

---

## Task 10: DriverAccount domain and persistence

**Files:**
- Create: `backend/src/main/java/com/amansi/driveridentity/domain/DriverAccountStatus.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/domain/DriverAccount.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/domain/DriverAccountRepository.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/infrastructure/DriverAccountJpaEntity.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/infrastructure/DriverAccountJpaRepository.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/infrastructure/DriverAccountRepositoryImpl.java`
- Test: `backend/src/test/java/com/amansi/driveridentity/domain/DriverAccountTests.java`
- Test: `backend/src/test/java/com/amansi/driveridentity/infrastructure/DriverAccountRepositoryImplIntegrationTests.java`

**Interfaces:**
- Consumes: `PhoneNumber` (shared kernel). Uses the `driver_account` table already created by
  `V7__identity_accounts.sql` (Task 7) — no new migration in this task.
- Produces: `DriverAccountStatus` enum (`PENDING_APPROVAL`, `APPROVED`, `SUSPENDED`, `REJECTED`),
  `DriverAccount` (domain aggregate — `registerViaPhone(PhoneNumber)`, `approve()`, `suspend()`,
  `reject()` — each validates the current status allows the transition, throwing
  `IllegalStateException` otherwise — plus `id()`, `phoneNumber()`, `status()`, `createdAt()`
  accessors), `DriverAccountRepository` (domain interface — `findById`, `findByPhoneNumber`,
  `save`) — consumed by Task 11 (application layer). `approve()`/`suspend()`/`reject()` have no
  caller anywhere in this plan — they exist so a future Platform Admin task can call them; this
  task only needs to prove they work correctly in isolation (see the domain test).

- [ ] **Step 1: Write the failing domain unit test**

Write `backend/src/test/java/com/amansi/driveridentity/domain/DriverAccountTests.java`:

```java
package com.amansi.driveridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DriverAccountTests {

    @Test
    void registeringViaPhoneStartsAsPendingApproval() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000001"));

        assertThat(account.status()).isEqualTo(DriverAccountStatus.PENDING_APPROVAL);
    }

    @Test
    void approvingAPendingAccountSucceeds() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000002"));

        account.approve();

        assertThat(account.status()).isEqualTo(DriverAccountStatus.APPROVED);
    }

    @Test
    void approvingAnAlreadyRejectedAccountThrows() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000003"));
        account.reject();

        assertThatThrownBy(account::approve).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void suspendingAnApprovedAccountSucceeds() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000004"));
        account.approve();

        account.suspend();

        assertThat(account.status()).isEqualTo(DriverAccountStatus.SUSPENDED);
    }

    @Test
    void suspendingAPendingAccountThrows() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000005"));

        assertThatThrownBy(account::suspend).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void reApprovingASuspendedAccountSucceeds() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000006"));
        account.approve();
        account.suspend();

        account.approve();

        assertThat(account.status()).isEqualTo(DriverAccountStatus.APPROVED);
    }

    @Test
    void rejectingAnApprovedAccountThrows() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000007"));
        account.approve();

        assertThatThrownBy(account::reject).isInstanceOf(IllegalStateException.class);
    }
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `cd backend && ./mvnw test -Dtest=DriverAccountTests`
Expected: FAIL — `DriverAccount`/`DriverAccountStatus` don't exist yet.

- [ ] **Step 3: Implement `DriverAccountStatus` and `DriverAccount`**

Write `backend/src/main/java/com/amansi/driveridentity/domain/DriverAccountStatus.java`:

```java
package com.amansi.driveridentity.domain;

public enum DriverAccountStatus {
    PENDING_APPROVAL,
    APPROVED,
    SUSPENDED,
    REJECTED
}
```

Write `backend/src/main/java/com/amansi/driveridentity/domain/DriverAccount.java`:

```java
package com.amansi.driveridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;

import java.time.Instant;
import java.util.UUID;

public class DriverAccount {

    private final UUID id;
    private final PhoneNumber phoneNumber;
    private DriverAccountStatus status;
    private final Instant createdAt;

    private DriverAccount(UUID id, PhoneNumber phoneNumber, DriverAccountStatus status, Instant createdAt) {
        this.id = id;
        this.phoneNumber = phoneNumber;
        this.status = status;
        this.createdAt = createdAt;
    }

    public static DriverAccount registerViaPhone(PhoneNumber phoneNumber) {
        return new DriverAccount(UUID.randomUUID(), phoneNumber, DriverAccountStatus.PENDING_APPROVAL, Instant.now());
    }

    public static DriverAccount reconstitute(UUID id, PhoneNumber phoneNumber, DriverAccountStatus status, Instant createdAt) {
        return new DriverAccount(id, phoneNumber, status, createdAt);
    }

    public void approve() {
        if (status != DriverAccountStatus.PENDING_APPROVAL && status != DriverAccountStatus.SUSPENDED) {
            throw new IllegalStateException("cannot approve a driver account with status " + status);
        }
        status = DriverAccountStatus.APPROVED;
    }

    public void suspend() {
        if (status != DriverAccountStatus.APPROVED) {
            throw new IllegalStateException("cannot suspend a driver account with status " + status);
        }
        status = DriverAccountStatus.SUSPENDED;
    }

    public void reject() {
        if (status != DriverAccountStatus.PENDING_APPROVAL) {
            throw new IllegalStateException("cannot reject a driver account with status " + status);
        }
        status = DriverAccountStatus.REJECTED;
    }

    public UUID id() {
        return id;
    }

    public PhoneNumber phoneNumber() {
        return phoneNumber;
    }

    public DriverAccountStatus status() {
        return status;
    }

    public Instant createdAt() {
        return createdAt;
    }
}
```

- [ ] **Step 4: Run the test to verify it passes**

Run: `cd backend && ./mvnw test -Dtest=DriverAccountTests`
Expected: PASS — all 7 tests green.

- [ ] **Step 5: Write `DriverAccountRepository` (domain interface)**

Write `backend/src/main/java/com/amansi/driveridentity/domain/DriverAccountRepository.java`:

```java
package com.amansi.driveridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;

import java.util.Optional;
import java.util.UUID;

public interface DriverAccountRepository {

    Optional<DriverAccount> findById(UUID id);

    Optional<DriverAccount> findByPhoneNumber(PhoneNumber phoneNumber);

    DriverAccount save(DriverAccount account);
}
```

- [ ] **Step 6: Write the failing repository integration test**

Write `backend/src/test/java/com/amansi/driveridentity/infrastructure/DriverAccountRepositoryImplIntegrationTests.java`:

```java
package com.amansi.driveridentity.infrastructure;

import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class DriverAccountRepositoryImplIntegrationTests {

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
    DriverAccountRepository repository;

    @Test
    void savingThenFindingByIdRoundTrips() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000010"));

        repository.save(account);
        Optional<DriverAccount> found = repository.findById(account.id());

        assertThat(found).isPresent();
        assertThat(found.get().status()).isEqualTo(DriverAccountStatus.PENDING_APPROVAL);
    }

    @Test
    void findingByPhoneNumberWorks() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000011"));
        repository.save(account);

        Optional<DriverAccount> found = repository.findByPhoneNumber(PhoneNumber.of("+22373000011"));

        assertThat(found).isPresent();
        assertThat(found.get().id()).isEqualTo(account.id());
    }

    @Test
    void statusChangesPersistAcrossSaves() {
        var account = DriverAccount.registerViaPhone(PhoneNumber.of("+22373000012"));
        repository.save(account);

        account.approve();
        repository.save(account);

        Optional<DriverAccount> found = repository.findById(account.id());
        assertThat(found).isPresent();
        assertThat(found.get().status()).isEqualTo(DriverAccountStatus.APPROVED);
    }

    @Test
    void findingByUnknownIdReturnsEmpty() {
        Optional<DriverAccount> found = repository.findById(UUID.randomUUID());

        assertThat(found).isEmpty();
    }
}
```

- [ ] **Step 7: Run the test to verify it fails**

Run: `cd backend && ./mvnw test -Dtest=DriverAccountRepositoryImplIntegrationTests`
Expected: FAIL — the JPA entity/repository classes don't exist yet.

- [ ] **Step 8: Implement the JPA entity, Spring Data repository, and repository adapter**

Write `backend/src/main/java/com/amansi/driveridentity/infrastructure/DriverAccountJpaEntity.java`:

```java
package com.amansi.driveridentity.infrastructure;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "driver_account", schema = "driveridentity")
public class DriverAccountJpaEntity {

    @Id
    private UUID id;

    @Column(name = "phone_number", nullable = false)
    private String phoneNumber;

    @Column(name = "status", nullable = false)
    private String status;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected DriverAccountJpaEntity() {
    }

    public DriverAccountJpaEntity(UUID id, String phoneNumber, String status, Instant createdAt) {
        this.id = id;
        this.phoneNumber = phoneNumber;
        this.status = status;
        this.createdAt = createdAt;
    }

    public UUID getId() {
        return id;
    }

    public String getPhoneNumber() {
        return phoneNumber;
    }

    public String getStatus() {
        return status;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }
}
```

Write `backend/src/main/java/com/amansi/driveridentity/infrastructure/DriverAccountJpaRepository.java`:

```java
package com.amansi.driveridentity.infrastructure;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

interface DriverAccountJpaRepository extends JpaRepository<DriverAccountJpaEntity, UUID> {

    Optional<DriverAccountJpaEntity> findByPhoneNumber(String phoneNumber);
}
```

Write `backend/src/main/java/com/amansi/driveridentity/infrastructure/DriverAccountRepositoryImpl.java`:

```java
package com.amansi.driveridentity.infrastructure;

import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.sharedkernel.PhoneNumber;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.UUID;

@Repository
class DriverAccountRepositoryImpl implements DriverAccountRepository {

    private final DriverAccountJpaRepository jpaRepository;

    DriverAccountRepositoryImpl(DriverAccountJpaRepository jpaRepository) {
        this.jpaRepository = jpaRepository;
    }

    @Override
    public Optional<DriverAccount> findById(UUID id) {
        return jpaRepository.findById(id).map(this::toDomain);
    }

    @Override
    public Optional<DriverAccount> findByPhoneNumber(PhoneNumber phoneNumber) {
        return jpaRepository.findByPhoneNumber(phoneNumber.value()).map(this::toDomain);
    }

    @Override
    public DriverAccount save(DriverAccount account) {
        var entity = new DriverAccountJpaEntity(
            account.id(), account.phoneNumber().value(), account.status().name(), account.createdAt());
        var saved = jpaRepository.save(entity);
        return toDomain(saved);
    }

    private DriverAccount toDomain(DriverAccountJpaEntity entity) {
        return DriverAccount.reconstitute(
            entity.getId(),
            PhoneNumber.of(entity.getPhoneNumber()),
            DriverAccountStatus.valueOf(entity.getStatus()),
            entity.getCreatedAt());
    }
}
```

- [ ] **Step 9: Run the test to verify it passes**

Run: `cd backend && ./mvnw test -Dtest=DriverAccountRepositoryImplIntegrationTests`
Expected: PASS — all 4 tests green.

- [ ] **Step 10: Commit**

```bash
cd backend
git add src/main/java/com/amansi/driveridentity/domain/ src/main/java/com/amansi/driveridentity/infrastructure/ src/test/java/com/amansi/driveridentity/
git commit -m "feat: add DriverAccount domain, status state machine, and persistence"
```

---

## Task 11: Driver authentication application service

**Files:**
- Create: `backend/src/main/java/com/amansi/driveridentity/domain/DriverAuthenticationResult.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/domain/DriverAuthenticated.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/domain/DriverStatusPending.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/application/DriverAuthenticationService.java`
- Test: `backend/src/test/java/com/amansi/driveridentity/application/DriverAuthenticationServiceIntegrationTests.java`

**Interfaces:**
- Consumes: `OtpService`, `TokenService` (Tasks 3-4), `DriverAccountRepository` (Task 10).
- Produces: `DriverAuthenticationService.requestPhoneOtp(PhoneNumber): void`,
  `.verifyPhoneOtpAndAuthenticate(PhoneNumber, String code): DriverAuthenticationResult`,
  `.checkStatus(UUID accountId): DriverAccountStatus`, `.refresh(String refreshToken): TokenPair`
  — consumed by Task 12 (REST controllers).

- [ ] **Step 1: Write the result types**

Write `backend/src/main/java/com/amansi/driveridentity/domain/DriverAuthenticationResult.java`:

```java
package com.amansi.driveridentity.domain;

public sealed interface DriverAuthenticationResult permits DriverAuthenticated, DriverStatusPending {
}
```

Write `backend/src/main/java/com/amansi/driveridentity/domain/DriverAuthenticated.java`:

```java
package com.amansi.driveridentity.domain;

import com.amansi.identityinfrastructure.domain.TokenPair;

public record DriverAuthenticated(TokenPair tokenPair) implements DriverAuthenticationResult {
}
```

Write `backend/src/main/java/com/amansi/driveridentity/domain/DriverStatusPending.java`:

```java
package com.amansi.driveridentity.domain;

public record DriverStatusPending(String statusToken, DriverAccountStatus status) implements DriverAuthenticationResult {
}
```

- [ ] **Step 2: Write the failing integration test**

Write `backend/src/test/java/com/amansi/driveridentity/application/DriverAuthenticationServiceIntegrationTests.java`:

```java
package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.DriverAuthenticated;
import com.amansi.driveridentity.domain.DriverStatusPending;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
class DriverAuthenticationServiceIntegrationTests {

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

    @Autowired
    DriverAuthenticationService service;

    @Autowired
    DriverAccountRepository accountRepository;

    @Autowired
    TokenService tokenService;

    @Autowired
    RedisTemplate<String, String> redisTemplate;

    private String currentOtpCode(String phone) {
        return redisTemplate.<String, String>opsForHash().get("otp:DRIVER_PHONE_AUTH:%s".formatted(phone), "code");
    }

    @Test
    void aNewDriverPhoneAuthenticationReturnsAStatusPendingResultNotAFullToken() {
        var phone = PhoneNumber.of("+22374000001");
        service.requestPhoneOtp(phone);

        var result = service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000001"));

        assertThat(result).isInstanceOf(DriverStatusPending.class);
        assertThat(((DriverStatusPending) result).status()).isEqualTo(DriverAccountStatus.PENDING_APPROVAL);
    }

    @Test
    void anApprovedDriverReceivesAFullTokenPair() {
        var phone = PhoneNumber.of("+22374000002");
        service.requestPhoneOtp(phone);
        service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000002"));

        var account = accountRepository.findByPhoneNumber(phone).orElseThrow();
        account.approve();
        accountRepository.save(account);

        service.requestPhoneOtp(phone);
        var result = service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000002"));

        assertThat(result).isInstanceOf(DriverAuthenticated.class);
    }

    @Test
    void checkStatusReturnsTheCurrentStatus() {
        var phone = PhoneNumber.of("+22374000003");
        service.requestPhoneOtp(phone);
        service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000003"));
        var accountId = accountRepository.findByPhoneNumber(phone).orElseThrow().id();

        var status = service.checkStatus(accountId);

        assertThat(status).isEqualTo(DriverAccountStatus.PENDING_APPROVAL);
    }

    @Test
    void refreshingADriverTokenPairIssuesANewOne() {
        var phone = PhoneNumber.of("+22374000004");
        service.requestPhoneOtp(phone);
        service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000004"));
        var account = accountRepository.findByPhoneNumber(phone).orElseThrow();
        account.approve();
        accountRepository.save(account);

        service.requestPhoneOtp(phone);
        var result = (DriverAuthenticated) service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000004"));

        var refreshed = service.refresh(result.tokenPair().refreshToken());

        var authenticated = tokenService.validateAccessToken(refreshed.accessToken(), ActorType.DRIVER, TokenPurpose.ACCESS);
        assertThat(authenticated.accountId()).isEqualTo(account.id());
    }
}
```

- [ ] **Step 3: Run the test to verify it fails**

Run: `cd backend && ./mvnw test -Dtest=DriverAuthenticationServiceIntegrationTests`
Expected: FAIL — `DriverAuthenticationService` doesn't exist yet.

- [ ] **Step 4: Implement `DriverAuthenticationService`**

Write `backend/src/main/java/com/amansi/driveridentity/application/DriverAuthenticationService.java`:

```java
package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.DriverAuthenticated;
import com.amansi.driveridentity.domain.DriverAuthenticationResult;
import com.amansi.driveridentity.domain.DriverStatusPending;
import com.amansi.identityinfrastructure.application.OtpService;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.OtpPurpose;
import com.amansi.identityinfrastructure.domain.TokenPair;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.sharedkernel.PhoneNumber;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.util.UUID;

@Service
public class DriverAuthenticationService {

    private final OtpService otpService;
    private final TokenService tokenService;
    private final DriverAccountRepository accountRepository;

    public DriverAuthenticationService(OtpService otpService, TokenService tokenService,
            DriverAccountRepository accountRepository) {
        this.otpService = otpService;
        this.tokenService = tokenService;
        this.accountRepository = accountRepository;
    }

    public void requestPhoneOtp(PhoneNumber phoneNumber) {
        otpService.requestOtp(phoneNumber, OtpPurpose.DRIVER_PHONE_AUTH);
    }

    @Transactional
    public DriverAuthenticationResult verifyPhoneOtpAndAuthenticate(PhoneNumber phoneNumber, String code) {
        otpService.verifyOtp(phoneNumber, OtpPurpose.DRIVER_PHONE_AUTH, code);

        var account = accountRepository.findByPhoneNumber(phoneNumber)
            .orElseGet(() -> accountRepository.save(DriverAccount.registerViaPhone(phoneNumber)));

        if (account.status() == DriverAccountStatus.APPROVED) {
            return new DriverAuthenticated(tokenService.issueTokenPair(account.id(), ActorType.DRIVER));
        }

        String statusToken = tokenService.issueAccessToken(
            account.id(), ActorType.DRIVER, TokenPurpose.STATUS_CHECK, Duration.ofMinutes(10));
        return new DriverStatusPending(statusToken, account.status());
    }

    public DriverAccountStatus checkStatus(UUID accountId) {
        return accountRepository.findById(accountId)
            .orElseThrow(() -> new IllegalStateException("account not found for a validated status-check token"))
            .status();
    }

    public TokenPair refresh(String refreshToken) {
        return tokenService.rotateRefreshToken(refreshToken, ActorType.DRIVER);
    }
}
```

- [ ] **Step 5: Run the test to verify it passes**

Run: `cd backend && ./mvnw test -Dtest=DriverAuthenticationServiceIntegrationTests`
Expected: PASS — all 4 tests green.

- [ ] **Step 6: Commit**

```bash
cd backend
git add src/main/java/com/amansi/driveridentity/domain/DriverAuthenticationResult.java src/main/java/com/amansi/driveridentity/domain/DriverAuthenticated.java src/main/java/com/amansi/driveridentity/domain/DriverStatusPending.java src/main/java/com/amansi/driveridentity/application/DriverAuthenticationService.java src/test/java/com/amansi/driveridentity/application/DriverAuthenticationServiceIntegrationTests.java
git commit -m "feat: add DriverAuthenticationService — approval-gated authentication"
```

---

## Task 12: Driver authentication REST endpoints

**Files:**
- Create: `backend/src/main/java/com/amansi/driveridentity/interfaces/PhoneOtpRequest.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/interfaces/OtpVerifyRequest.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/interfaces/RefreshRequest.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/interfaces/TokenPairResponse.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/interfaces/DriverAuthenticationResponse.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/interfaces/DriverStatusResponse.java`
- Create: `backend/src/main/java/com/amansi/driveridentity/interfaces/DriverAuthController.java`
- Test: `backend/src/test/java/com/amansi/driveridentity/interfaces/DriverAuthControllerIntegrationTests.java`

**Interfaces:**
- Consumes: `DriverAuthenticationService` (Task 11), `AuthenticatedActorContext` (Task 6).
- Produces: 4 REST endpoints under `/api/v1/driver/auth/**`. This task's DTOs are intentionally
  separate types from Task 9's customer DTOs, even though `PhoneOtpRequest`/`OtpVerifyRequest`
  currently have identical shapes — each module's interface layer owns its own independently-
  evolvable API contract (a future driver-specific field, e.g. a vehicle-type hint at signup,
  should never ripple into the Customer API), so this is not the kind of duplication CLAUDE.md's
  "no duplication" rule is about (that rule targets shared *business logic*, not two modules'
  independently-versioned request contracts happening to look alike today).

- [ ] **Step 1: Write the DTOs**

Write `backend/src/main/java/com/amansi/driveridentity/interfaces/PhoneOtpRequest.java`:

```java
package com.amansi.driveridentity.interfaces;

import jakarta.validation.constraints.Pattern;

public record PhoneOtpRequest(
    @Pattern(regexp = "^\\+[1-9]\\d{7,14}$", message = "must be a valid E.164 phone number") String phoneNumber
) {
}
```

Write `backend/src/main/java/com/amansi/driveridentity/interfaces/OtpVerifyRequest.java`:

```java
package com.amansi.driveridentity.interfaces;

import jakarta.validation.constraints.Pattern;

public record OtpVerifyRequest(
    @Pattern(regexp = "^\\+[1-9]\\d{7,14}$", message = "must be a valid E.164 phone number") String phoneNumber,
    @Pattern(regexp = "^\\d{6}$", message = "must be a 6-digit code") String code
) {
}
```

Write `backend/src/main/java/com/amansi/driveridentity/interfaces/RefreshRequest.java`:

```java
package com.amansi.driveridentity.interfaces;

import jakarta.validation.constraints.NotBlank;

public record RefreshRequest(
    @NotBlank String refreshToken
) {
}
```

Write `backend/src/main/java/com/amansi/driveridentity/interfaces/TokenPairResponse.java`:

```java
package com.amansi.driveridentity.interfaces;

import com.amansi.identityinfrastructure.domain.TokenPair;

public record TokenPairResponse(String accessToken, String refreshToken) {

    public static TokenPairResponse from(TokenPair pair) {
        return new TokenPairResponse(pair.accessToken(), pair.refreshToken());
    }
}
```

Write `backend/src/main/java/com/amansi/driveridentity/interfaces/DriverAuthenticationResponse.java`:

```java
package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.domain.DriverAuthenticated;
import com.amansi.driveridentity.domain.DriverAuthenticationResult;
import com.amansi.driveridentity.domain.DriverStatusPending;

public record DriverAuthenticationResponse(
    boolean approved,
    String accessToken,
    String refreshToken,
    String statusToken,
    String status
) {

    public static DriverAuthenticationResponse from(DriverAuthenticationResult result) {
        return switch (result) {
            case DriverAuthenticated authenticated -> new DriverAuthenticationResponse(
                true, authenticated.tokenPair().accessToken(), authenticated.tokenPair().refreshToken(), null, null);
            case DriverStatusPending pending -> new DriverAuthenticationResponse(
                false, null, null, pending.statusToken(), pending.status().name());
        };
    }
}
```

Write `backend/src/main/java/com/amansi/driveridentity/interfaces/DriverStatusResponse.java`:

```java
package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.domain.DriverAccountStatus;

public record DriverStatusResponse(String status) {

    public static DriverStatusResponse from(DriverAccountStatus status) {
        return new DriverStatusResponse(status.name());
    }
}
```

- [ ] **Step 2: Write the failing controller integration test**

Write `backend/src/test/java/com/amansi/driveridentity/interfaces/DriverAuthControllerIntegrationTests.java`:

```java
package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Duration;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@Testcontainers
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class DriverAuthControllerIntegrationTests {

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
        registry.add("amansi.security.jwt-secret", () -> "a".repeat(32));
    }

    @Autowired
    MockMvc mockMvc;

    @Autowired
    ObjectMapper objectMapper;

    @Autowired
    RedisTemplate<String, String> redisTemplate;

    @Autowired
    DriverAccountRepository accountRepository;

    @Autowired
    TokenService tokenService;

    private String currentOtpCode(String phone) {
        return redisTemplate.<String, String>opsForHash().get("otp:DRIVER_PHONE_AUTH:%s".formatted(phone), "code");
    }

    @Test
    void newDriverOtpVerificationReturnsAPendingStatusNotAFullToken() throws Exception {
        String phone = "+22375000001";

        mockMvc.perform(post("/api/v1/driver/auth/otp/request")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))))
            .andExpect(status().isAccepted());

        String code = currentOtpCode(phone);

        mockMvc.perform(post("/api/v1/driver/auth/otp/verify")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, code))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.approved").value(false))
            .andExpect(jsonPath("$.status").value("PENDING_APPROVAL"))
            .andExpect(jsonPath("$.statusToken").isNotEmpty())
            .andExpect(jsonPath("$.accessToken").doesNotExist());
    }

    @Test
    void statusEndpointWithAValidStatusTokenReturnsTheCurrentStatus() throws Exception {
        String phone = "+22375000002";
        mockMvc.perform(post("/api/v1/driver/auth/otp/request")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))));
        String code = currentOtpCode(phone);

        var verifyResponse = mockMvc.perform(post("/api/v1/driver/auth/otp/verify")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, code))))
            .andReturn();
        var authResponse = objectMapper.readValue(verifyResponse.getResponse().getContentAsString(), DriverAuthenticationResponse.class);

        mockMvc.perform(get("/api/v1/driver/auth/status")
                .header("Authorization", "Bearer " + authResponse.statusToken()))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("PENDING_APPROVAL"));
    }

    @Test
    void anApprovedDriverReceivesAFullAccessTokenOnNextAuthentication() throws Exception {
        String phone = "+22375000003";
        mockMvc.perform(post("/api/v1/driver/auth/otp/request")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))));
        mockMvc.perform(post("/api/v1/driver/auth/otp/verify")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, currentOtpCode(phone)))));

        var account = accountRepository.findByPhoneNumber(com.amansi.sharedkernel.PhoneNumber.of(phone)).orElseThrow();
        account.approve();
        accountRepository.save(account);

        mockMvc.perform(post("/api/v1/driver/auth/otp/request")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))));

        mockMvc.perform(post("/api/v1/driver/auth/otp/verify")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, currentOtpCode(phone)))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.approved").value(true))
            .andExpect(jsonPath("$.accessToken").isNotEmpty());
    }

    @Test
    void aCustomerTokenCannotReachTheDriverStatusEndpoint() throws Exception {
        String customerToken = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(get("/api/v1/driver/auth/status")
                .header("Authorization", "Bearer " + customerToken))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void refreshEndpointIssuesANewDriverTokenPair() throws Exception {
        String phone = "+22375000004";
        mockMvc.perform(post("/api/v1/driver/auth/otp/request")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))));
        mockMvc.perform(post("/api/v1/driver/auth/otp/verify")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, currentOtpCode(phone)))));

        var account = accountRepository.findByPhoneNumber(com.amansi.sharedkernel.PhoneNumber.of(phone)).orElseThrow();
        account.approve();
        accountRepository.save(account);
        mockMvc.perform(post("/api/v1/driver/auth/otp/request")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))));

        var verifyResponse = mockMvc.perform(post("/api/v1/driver/auth/otp/verify")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, currentOtpCode(phone)))))
            .andReturn();
        var authResponse = objectMapper.readValue(verifyResponse.getResponse().getContentAsString(), DriverAuthenticationResponse.class);

        mockMvc.perform(post("/api/v1/driver/auth/refresh")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new RefreshRequest(authResponse.refreshToken()))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.accessToken").isNotEmpty());
    }
}
```

- [ ] **Step 3: Run the test to verify it fails**

Run: `cd backend && ./mvnw test -Dtest=DriverAuthControllerIntegrationTests`
Expected: FAIL — `DriverAuthController` doesn't exist yet.

- [ ] **Step 4: Implement `DriverAuthController`**

Write `backend/src/main/java/com/amansi/driveridentity/interfaces/DriverAuthController.java`:

```java
package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverAuthenticationService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.PhoneNumber;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/driver/auth")
public class DriverAuthController {

    private final DriverAuthenticationService service;

    public DriverAuthController(DriverAuthenticationService service) {
        this.service = service;
    }

    @PostMapping("/otp/request")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public void requestOtp(@Valid @RequestBody PhoneOtpRequest request) {
        service.requestPhoneOtp(PhoneNumber.of(request.phoneNumber()));
    }

    @PostMapping("/otp/verify")
    public DriverAuthenticationResponse verifyOtp(@Valid @RequestBody OtpVerifyRequest request) {
        var result = service.verifyPhoneOtpAndAuthenticate(PhoneNumber.of(request.phoneNumber()), request.code());
        return DriverAuthenticationResponse.from(result);
    }

    @GetMapping("/status")
    public DriverStatusResponse status() {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return DriverStatusResponse.from(service.checkStatus(accountId));
    }

    @PostMapping("/refresh")
    public TokenPairResponse refresh(@Valid @RequestBody RefreshRequest request) {
        return TokenPairResponse.from(service.refresh(request.refreshToken()));
    }
}
```

- [ ] **Step 5: Run the test to verify it passes**

Run: `cd backend && ./mvnw test -Dtest=DriverAuthControllerIntegrationTests`
Expected: PASS — all 5 tests green.

- [ ] **Step 6: Run the entire test suite and the module-boundary check**

Run: `cd backend && ./mvnw test`
Expected: every test in the project passes, including the existing `ModularityTests`
(Spring Modulith's `ApplicationModules.verify()`) — this is the check that would catch any
accidental illegal cross-module dependency introduced across Tasks 1-12 (e.g. `customer-identity`
importing something from `driver-identity`'s `domain`/`infrastructure` package). If it fails,
fix the specific illegal dependency it names before proceeding — do not suppress or skip the
check.

- [ ] **Step 7: Commit**

```bash
cd backend
git add src/main/java/com/amansi/driveridentity/interfaces/
git add src/test/java/com/amansi/driveridentity/interfaces/
git commit -m "feat: add driver authentication REST endpoints"
```

---

## Self-Review Notes

- **Spec coverage:** every section of `docs/superpowers/specs/2026-09-17-backend-authentication-design.md`
  is implemented — OTP flow with rate limiting/lockout (Task 3), Customer auth outcomes for all
  three entry methods including the phone-verification gate on Google/Apple (Tasks 7-9), Driver
  auth outcome with approval gating (Tasks 10-12), token architecture including the actor-type
  enforcement filter that is the actual "not just a frontend check" mechanism (Tasks 4, 6), the
  full data model (Task 7's migration), and the two approved refinements (consolidated exception
  types in Task 2; no separate migration-only test) are both applied consistently. Every item in
  the spec's "Follow-ups" section (real SMS provider, admin approval endpoint, Vendor Staff/Admin
  auth, MFA, logout-time token revocation) is correctly left unimplemented — `DriverAccount`'s
  `approve()`/`suspend()`/`reject()` exist and are tested in isolation (Task 10) specifically so a
  future admin task has something to call, without this plan building that caller itself.
- **Placeholder scan:** none found — the one flagged false-positive during self-review
  ("toDomain" matching a "TODO" grep pattern) is real, complete mapping code, not a stub.
- **Type-consistency check:** cross-checked every `otpService.*`, `tokenService.*`,
  `accountRepository.*`, and `AuthenticatedActorContext.*` call site across all 12 tasks against
  their producing task's declared signature — all consistent, no drift.
- **A real defect caught during self-review, fixed in place (not left as a note):** the original
  draft of Task 5 defined `GoogleIdTokenVerifier`/`AppleIdTokenVerifier` as concrete `@Service`
  classes, but Task 8's test needs to substitute a fake implementation — Task 5 was rewritten in
  place to produce interface + `...Impl` pairs from the start, so no later task retrofits an
  earlier one's already-committed code.
- **A second, more consequential defect caught during self-review, fixed in Task 1:**
  `identity-infrastructure`'s existing `package-info.java` has no `@ApplicationModule` annotation,
  which defaults to Spring Modulith's closed-module behavior and would have failed
  `ModularityTests` the first time any later task's code compiled a cross-module import from it.
  Task 1 now explicitly marks it `OPEN` (the correct mechanism for a shared technical-service
  module, matching how `docs/ARCHITECTURE.md` §8 already describes its role) and verifies this
  immediately via `ModularityTests`, rather than letting the mistake surface eight tasks later.
- **Scope discipline:** no task touches `backend/src/main/java/com/amansi/wishlist/**`,
  `tenancy/**` (beyond the pre-existing `TenantContext`/`TenantContextFilter` this plan reads but
  never modifies), or any of the other module skeletons — this plan is scoped exactly to
  `identity-infrastructure`, `customer-identity`, `driver-identity`, and the shared
  `com.amansi.platform.api` exception-handling conventions, per the spec's explicit scope.
- **Known residual risk, not fixable within this plan:** `AmansiSecurityProperties`'s fail-fast
  validation (Task 1) only fires when something actually resolves and validates the
  `@ConfigurationProperties` bean at context-startup time — if `@ConfigurationPropertiesScan`
  isn't already present on the application class, Task 1 Step 6 asks the implementer to add it,
  but the *implementer* must actually find and confirm the main class first; if that step is
  rushed, the property could silently fail to bind rather than fail-fast. Task 1's own test
  (`AmansiSecurityPropertiesTests`) only tests the validation annotations in isolation via a
  manually-constructed `Validator`, not full Spring Boot context startup with a blank secret — this
  plan does not include a dedicated "app refuses to start with a blank `AMANSI_JWT_SECRET`" test,
  since every other integration test in Tasks 3+ already supplies a valid one via
  `@SpringBootTest`, which would
  itself fail to start (and thus fail the whole test) if the fail-fast wiring were broken — this is
  adequate indirect coverage, not a gap, but is called out here so it isn't mistaken for
  deliberately-designed direct coverage.

## Execution Handoff

This plan is ready for execution. Two options:

1. **Subagent-Driven (recommended)** — fresh subagent per task, review between tasks, fast
   iteration. Given Task 1's `ApplicationModule` change and Task 8's retrofit-avoiding interface
   split are both already resolved in the plan text, task-scoped reviews should mostly be
   spec-compliance checks rather than architecture debates.
2. **Inline Execution** — batch execution in this session with checkpoints, no subagent dispatch.
