package com.amansi.addressesgeo.application;

import com.amansi.sharedkernel.GeoPoint;
import com.amansi.testsupport.PostgresIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class AddressQueryServiceIntegrationTests extends PostgresIntegrationTest {

    private static final String RECIPIENT_NAME = "Awa Traore";
    private static final String RECIPIENT_PHONE = "+22370000000";

    @Autowired
    AddressService addresses;

    @Autowired
    AddressQueryService query;

    @Test
    void aCustomersOwnAddressIsReturnedAsASnapshot() {
        var customer = UUID.randomUUID();
        var saved = addresses.create(
            customer, "Home", GeoPoint.of(12.6392, -8.0029), "blue gate near Total", "call on arrival",
            RECIPIENT_NAME, RECIPIENT_PHONE, null, "rue 1", "ACI 2000", "Bamako", "gate 1");

        var snapshot = query.find(customer, saved.id()).orElseThrow();

        assertThat(snapshot.label()).isEqualTo("Home");
        assertThat(snapshot.latitude()).isEqualTo(12.6392);
        assertThat(snapshot.longitude()).isEqualTo(-8.0029);
        assertThat(snapshot.landmark()).isEqualTo("blue gate near Total");
        assertThat(snapshot.deliveryNote()).isEqualTo("call on arrival");
        assertThat(snapshot.street()).isEqualTo("rue 1");
        assertThat(snapshot.neighborhood()).isEqualTo("ACI 2000");
        assertThat(snapshot.city()).isEqualTo("Bamako");
        assertThat(snapshot.buildingDetails()).isEqualTo("gate 1");
    }

    @Test
    void anAddressWithoutANoteHasANullNote() {
        var customer = UUID.randomUUID();
        var saved = addresses.create(
            customer, "Work", GeoPoint.of(12.6, -8.0), "green door", null, RECIPIENT_NAME, RECIPIENT_PHONE, null, null,
            null, null, null);

        assertThat(query.find(customer, saved.id()).orElseThrow().deliveryNote()).isNull();
        assertThat(query.find(customer, saved.id()).orElseThrow().street()).isNull();
    }

    @Test
    void anotherCustomersAddressAndAMissingOneAreBothEmpty() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var saved = addresses.create(
            owner, "Home", GeoPoint.of(12.6392, -8.0029), "blue gate", null, RECIPIENT_NAME, RECIPIENT_PHONE, null, null,
            null, null, null);

        assertThat(query.find(stranger, saved.id())).isEmpty();
        assertThat(query.find(owner, UUID.randomUUID())).isEmpty();
    }
}
