package com.amansi.vendormanagement.interfaces;

import com.amansi.testsupport.PostgresIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import tools.jackson.databind.json.JsonMapper;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class LocationRequestCompatibilityTests extends PostgresIntegrationTest {

    @Autowired
    JsonMapper json;

    @Test
    void aPanelThatStillSendsTheRetiredDeliveryRadiusIsAccepted() {
        var request = json.readValue("""
            {"name":"Main","address":"Rue 1","city":"Bamako","province":"Bamako",
             "latitude":12.6,"longitude":-8.0,"deliveryRadiusMeters":3000}
            """, UpdateLocationRequest.class);

        assertThat(request.name()).isEqualTo("Main");
        assertThat(request.longitude()).isEqualTo(-8.0);
    }
}
