package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.Party;
import com.amansi.chat.domain.PartyDirectory;
import com.amansi.chat.domain.PartyProfile;
import com.amansi.chat.domain.PartyRole;
import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.customeridentity.application.CustomerStanding;
import com.amansi.driveridentity.application.DriverCard;
import com.amansi.driveridentity.application.DriverCardQueryService;
import com.amansi.vendormanagement.application.BusinessIdentityQuery;
import org.springframework.stereotype.Component;

import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Component
class PartyDirectoryAdapter implements PartyDirectory {

    static final String SUPPORT_NAME = "Naddina Support";
    private static final String CUSTOMER_FALLBACK = "Customer";
    private static final String RIDER_FALLBACK = "Rider";
    private static final String VENDOR_FALLBACK = "Restaurant";

    private final CustomerProfileService customers;
    private final DriverCardQueryService riders;
    private final BusinessIdentityQuery businesses;

    PartyDirectoryAdapter(CustomerProfileService customers, DriverCardQueryService riders, BusinessIdentityQuery businesses) {
        this.customers = customers;
        this.riders = riders;
        this.businesses = businesses;
    }

    @Override
    public Map<Party, PartyProfile> profilesOf(Collection<Party> parties) {
        var profiles = new HashMap<Party, PartyProfile>();
        var customerIds = idsOf(parties, PartyRole.CUSTOMER);
        var customerSummaries = customers.summariesOf(customerIds);
        customerIds.forEach(id -> {
            var summary = customerSummaries.get(id);
            profiles.put(Party.customer(id), new PartyProfile(
                Party.customer(id), summary == null ? CUSTOMER_FALLBACK : firstNameOf(summary.name(), CUSTOMER_FALLBACK),
                summary == null ? null : summary.avatarUrl()));
        });
        idsOf(parties, PartyRole.RIDER).forEach(id -> profiles.put(Party.rider(id), riders.find(id)
            .map(card -> new PartyProfile(Party.rider(id), firstNameOf(card.firstName(), RIDER_FALLBACK), card.profilePhotoUrl()))
            .orElseGet(() -> new PartyProfile(Party.rider(id), RIDER_FALLBACK, null))));
        var businessIds = idsOf(parties, PartyRole.VENDOR);
        var identities = businesses.identitiesOf(businessIds);
        businessIds.forEach(id -> {
            var identity = identities.get(id);
            profiles.put(Party.vendor(id), new PartyProfile(
                Party.vendor(id), identity == null ? VENDOR_FALLBACK : identity.displayName(),
                identity == null ? null : identity.logoUrl()));
        });
        if (parties.stream().anyMatch(Party::isSupport)) {
            profiles.put(Party.support(), new PartyProfile(Party.support(), SUPPORT_NAME, null));
        }
        return profiles;
    }

    @Override
    public Optional<String> phoneNumberOf(Party party) {
        return switch (party.role()) {
            case CUSTOMER -> customers.standingOf(party.id()).map(CustomerStanding::phoneNumber);
            case RIDER -> riders.find(party.id()).map(DriverCard::phoneNumber);
            case VENDOR, SUPPORT -> Optional.empty();
        };
    }

    private static List<UUID> idsOf(Collection<Party> parties, PartyRole role) {
        return parties.stream().filter(party -> party.role() == role).map(Party::id).distinct().toList();
    }

    private static String firstNameOf(String fullName, String fallback) {
        if (fullName == null || fullName.isBlank()) {
            return fallback;
        }
        return fullName.strip().split("\\s+")[0];
    }
}
