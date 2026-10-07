package com.amansi.vendormanagement.application;

import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import com.amansi.vendormanagement.domain.LocationStatus;
import com.amansi.vendormanagement.domain.ServiceAreaFilter;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class ServiceAreaIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    ServiceAreaService serviceAreas;

    @BeforeEach
    void seedLocations() {
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        var awa = seed.business("Chez Awa", "ACTIVE");
        seed.location(awa, "Awa Hamdallaye", 12.63, -8.0, "OPEN", 10000);
        seed.location(awa, "Awa ACI", 12.64, -8.01, "CLOSED", 4000);
        var moussa = seed.business("Chez Moussa", "ACTIVE");
        seed.location(moussa, "Moussa Kalaban", 12.6, -8.1, "OPEN", 6000);
        var gone = seed.business("Chez Gone", "DELETED");
        seed.location(gone, "Gone", 12.6, -8.1, "OPEN", 6000);
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(Permission.BUSINESS_READ)));
    }

    @AfterEach
    void clear() {
        AdminActorContext.clear();
    }

    private ServiceAreaFilter filter(LocationStatus status, String search, Integer minRadius) {
        return new ServiceAreaFilter(status, search, minRadius);
    }

    @Test
    void listsEveryLocationOfEveryRestaurantExceptDeletedOnes() {
        var page = serviceAreas.search(filter(null, null, null), PageRequest.of(0, 20, 100));

        assertThat(page.total()).isEqualTo(3);
        assertThat(page.items()).extracting(area -> area.locationName())
            .containsExactly("Awa ACI", "Awa Hamdallaye", "Moussa Kalaban");
        assertThat(page.items().get(0).businessName()).isEqualTo("Chez Awa");
        assertThat(page.items().get(0).city()).isEqualTo("Bamako");
    }

    @Test
    void filtersByStatusSearchAndMinimumRadius() {
        var paging = PageRequest.of(0, 20, 100);

        assertThat(serviceAreas.search(filter(LocationStatus.OPEN, null, null), paging).total()).isEqualTo(2);
        assertThat(serviceAreas.search(filter(null, "moussa", null), paging).items()).singleElement()
            .satisfies(area -> assertThat(area.deliveryRadiusMeters()).isEqualTo(6000));
        assertThat(serviceAreas.search(filter(null, null, 6000), paging).total()).isEqualTo(2);
        assertThat(serviceAreas.search(filter(null, "100%", null), paging).total()).isZero();
    }

    @Test
    void anAdminWithoutTheBusinessReadPermissionCannotSeeThem() {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of()));

        assertThatThrownBy(() -> serviceAreas.search(filter(null, null, null), PageRequest.of(0, 20, 100)))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void aNegativeMinimumRadiusIsRefused() {
        assertThatThrownBy(() -> filter(null, null, -1)).isInstanceOf(IllegalArgumentException.class);
    }
}
