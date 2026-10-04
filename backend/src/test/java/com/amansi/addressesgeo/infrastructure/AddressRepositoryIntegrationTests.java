package com.amansi.addressesgeo.infrastructure;

import com.amansi.addressesgeo.domain.Address;
import com.amansi.addressesgeo.domain.AddressRepository;
import com.amansi.addressesgeo.domain.Gender;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.testsupport.PostgresIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.dao.DataIntegrityViolationException;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class AddressRepositoryIntegrationTests extends PostgresIntegrationTest {

    private static final GeoPoint PIN = GeoPoint.of(12.6392, -8.0029);
    private static final Instant NOON = Instant.parse("2026-09-25T12:00:00Z");
    private static final String RECIPIENT_NAME = "Awa Traore";
    private static final String RECIPIENT_PHONE = "+22370000000";

    @Autowired
    AddressRepository repository;

    private Address address(UUID customer, String label, boolean isDefault, Instant at) {
        return Address.create(
            customer, label, PIN, "blue gate near Total station", "call on arrival", RECIPIENT_NAME, RECIPIENT_PHONE, null,
            "rue 1", "ACI 2000", "Bamako", "gate 1", isDefault, at);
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
        assertThat(loaded.recipientName()).isEqualTo(RECIPIENT_NAME);
        assertThat(loaded.recipientPhone()).isEqualTo(RECIPIENT_PHONE);
        assertThat(loaded.street()).isEqualTo("rue 1");
        assertThat(loaded.neighborhood()).isEqualTo("ACI 2000");
        assertThat(loaded.city()).isEqualTo("Bamako");
        assertThat(loaded.buildingDetails()).isEqualTo("gate 1");
        assertThat(loaded.isDefault()).isTrue();
        assertThat(loaded.createdAt()).isEqualTo(NOON);
        assertThat(loaded.updatedAt()).isEqualTo(NOON);
    }

    @Test
    void anAbsentDeliveryNoteRoundTripsAsNull() {
        var customer = UUID.randomUUID();
        var saved = Address.create(
            customer, "Home", PIN, "blue gate", null, RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null, null, null, false,
            NOON);
        repository.save(saved);

        assertThat(repository.findByIdAndCustomerId(saved.id(), customer).orElseThrow().deliveryNote()).isNull();
        assertThat(repository.findByIdAndCustomerId(saved.id(), customer).orElseThrow().street()).isNull();
    }

    @Test
    void savingAgainUpdatesTheMutableFieldsOnly() {
        var customer = UUID.randomUUID();
        var saved = address(customer, "Home", true, NOON);
        repository.save(saved);

        saved.edit(
            "Work", GeoPoint.of(12.7, -8.1), "green door", null, RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null, null,
            null, NOON.plusSeconds(60));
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
    void savingAnotherCustomersIdFailsAndLeavesTheOwnersRowUnchanged() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var original = address(owner, "Home", true, NOON);
        repository.save(original);
        var hijack = Address.reconstitute(
            original.id(), stranger, "Hijacked", GeoPoint.of(1.0, 2.0), "elsewhere", "changed note", RECIPIENT_NAME,
            RECIPIENT_PHONE, null, null, null, null, null, false, NOON, NOON.plusSeconds(600));

        assertThatThrownBy(() -> repository.save(hijack)).hasRootCauseInstanceOf(IllegalStateException.class);

        var stored = repository.findByIdAndCustomerId(original.id(), owner).orElseThrow();
        assertThat(stored.label()).isEqualTo("Home");
        assertThat(stored.pin()).isEqualTo(PIN);
        assertThat(stored.landmark()).isEqualTo("blue gate near Total station");
        assertThat(stored.deliveryNote()).isEqualTo("call on arrival");
        assertThat(stored.isDefault()).isTrue();
        assertThat(stored.updatedAt()).isEqualTo(NOON);
        assertThat(repository.findByIdAndCustomerId(original.id(), stranger)).isEmpty();
        assertThat(repository.countByCustomerId(stranger)).isZero();
    }

    @Test
    void twoCustomersMayEachHaveADefault() {
        repository.save(address(UUID.randomUUID(), "Home", true, NOON));
        repository.save(address(UUID.randomUUID(), "Home", true, NOON));
    }

    @Test
    void theRecipientGenderIsSavedAndLoaded() {
        var customer = UUID.randomUUID();
        var saved = Address.create(
            customer, "Home", PIN, "blue gate", null, RECIPIENT_NAME, RECIPIENT_PHONE, Gender.MALE, null, null, null,
            null, false, NOON);
        repository.save(saved);

        assertThat(repository.findByIdAndCustomerId(saved.id(), customer).orElseThrow().recipientGender())
            .isEqualTo(Gender.MALE);

        saved.edit("Home", PIN, "blue gate", null, RECIPIENT_NAME, RECIPIENT_PHONE, null, null, null, null, null, NOON);
        repository.save(saved);

        assertThat(repository.findByIdAndCustomerId(saved.id(), customer).orElseThrow().recipientGender()).isNull();
    }
}
