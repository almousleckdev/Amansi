package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.AllLocations;
import com.amansi.vendormanagement.domain.SpecificLocations;
import org.junit.jupiter.api.Test;

import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class LocationScopeRequestTests {

    @Test
    void convertsAllTypeToAllLocations() {
        var request = new LocationScopeRequest("ALL", null);

        assertThat(request.toDomain()).isInstanceOf(AllLocations.class);
    }

    @Test
    void convertsSpecificTypeToSpecificLocations() {
        var locationId = UUID.randomUUID();
        var request = new LocationScopeRequest("SPECIFIC", Set.of(locationId));

        assertThat(request.toDomain()).isEqualTo(new SpecificLocations(Set.of(locationId)));
    }

    @Test
    void rejectsAnUnknownType() {
        var request = new LocationScopeRequest("EVERYTHING", null);

        assertThatThrownBy(request::toDomain).isInstanceOf(IllegalArgumentException.class);
    }
}
