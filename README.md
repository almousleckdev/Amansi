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
