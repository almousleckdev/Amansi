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
