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
    void deletingTheDefaultPromotesTheFirstRemainingAddressOfTheListEvenOnAnUpdatedAtTie() {
        for (int round = 0; round < 12; round++) {
            var customer = UUID.randomUUID();
            var home = add(customer, "Home");
            var work = add(customer, "Work");
            var gym = add(customer, "Gym");
            clock.advance(Duration.ofMinutes(1));
            service.update(customer, work.id(), "Work", PIN, LANDMARK, null);
            service.update(customer, gym.id(), "Gym", PIN, LANDMARK, null);
            var expected = service.list(customer).stream()
                .filter(address -> !address.id().equals(home.id()))
                .findFirst()
                .orElseThrow();

            service.delete(customer, home.id());

            var promoted = service.list(customer).stream().filter(Address::isDefault).toList();
            assertThat(promoted).extracting(Address::id).containsExactly(expected.id());
        }
    }

    @Test
    void timestampsReturnedOnCreateEqualTheReloadedOnes() {
        var customer = UUID.randomUUID();
        clock.advance(Duration.ofNanos(123_456_789));

        var created = service.create(customer, "Home", PIN, LANDMARK, null);
        var reloaded = service.get(customer, created.id());

        assertThat(created.createdAt()).isEqualTo(reloaded.createdAt());
        assertThat(created.updatedAt()).isEqualTo(reloaded.updatedAt());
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
