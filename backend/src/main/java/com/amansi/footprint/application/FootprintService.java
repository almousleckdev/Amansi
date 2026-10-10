package com.amansi.footprint.application;

import com.amansi.footprint.domain.FootprintPolicy;
import com.amansi.footprint.domain.FootprintRepository;
import com.amansi.footprint.domain.FootprintVisit;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.storefront.application.StorefrontLocation;
import com.amansi.storefront.application.StorefrontService;
import com.amansi.vendormanagement.application.BusinessIdentityQuery;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class FootprintService {

    private static final String UNKNOWN_BUSINESS = "Restaurant";

    private final FootprintRepository footprints;
    private final StorefrontService storefront;
    private final BusinessIdentityQuery identities;
    private final Clock clock;

    FootprintService(
            FootprintRepository footprints, StorefrontService storefront, BusinessIdentityQuery identities, Clock clock) {
        this.footprints = footprints;
        this.storefront = storefront;
        this.identities = identities;
        this.clock = clock;
    }

    public void record(UUID customerId, UUID businessId) {
        if (storefront.locationsOfBusinesses(List.of(businessId), null).isEmpty()) {
            throw new ResourceNotFoundException("restaurant not found");
        }
        footprints.recordKeepingNewest(new FootprintVisit(customerId, businessId, clock.instant()), FootprintPolicy.MAX_VISITS);
    }

    @Transactional
    public void remove(UUID customerId, UUID businessId) {
        footprints.remove(customerId, businessId);
    }

    @Transactional
    public void clear(UUID customerId) {
        footprints.clear(customerId);
    }

    public Page<FootprintEntry> entriesOf(UUID customerId, @Nullable GeoPoint pin, PageRequest pageRequest) {
        var page = footprints.pageOf(customerId, pageRequest);
        var businessIds = page.items().stream().map(FootprintVisit::businessId).toList();
        var primaryLocations = primaryLocationOf(businessIds, pin);
        var identityOf = identities.identitiesOf(businessIds);
        return page.map(visit -> {
            var location = primaryLocations.get(visit.businessId());
            var identity = identityOf.get(visit.businessId());
            var name = location != null
                ? location.location().businessDisplayName()
                : identity == null ? UNKNOWN_BUSINESS : identity.displayName();
            var logo = location != null ? location.location().businessLogoUrl() : identity == null ? null : identity.logoUrl();
            return new FootprintEntry(visit.businessId(), name, logo, visit.lastViewedAt(), location);
        });
    }

    private Map<UUID, StorefrontLocation> primaryLocationOf(List<UUID> businessIds, @Nullable GeoPoint pin) {
        var primary = new LinkedHashMap<UUID, StorefrontLocation>();
        storefront.locationsOfBusinesses(businessIds, pin)
            .forEach(location -> primary.putIfAbsent(location.location().businessId(), location));
        return primary;
    }
}
