package com.amansi.referrals.infrastructure;

import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.customeridentity.application.CustomerStanding;
import com.amansi.referrals.domain.ReferralCustomer;
import com.amansi.referrals.domain.ReferralCustomerDirectory;
import org.springframework.stereotype.Component;

import java.util.Collection;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Component
class IdentityReferralCustomerDirectory implements ReferralCustomerDirectory {

    private final CustomerProfileService customers;

    IdentityReferralCustomerDirectory(CustomerProfileService customers) {
        this.customers = customers;
    }

    @Override
    public Optional<ReferralCustomer> find(UUID customerId) {
        return customers.standingOf(customerId).map(IdentityReferralCustomerDirectory::customerOf);
    }

    @Override
    public Map<UUID, String> firstNamesOf(Collection<UUID> customerIds) {
        var names = new HashMap<UUID, String>();
        customers.summariesOf(customerIds).forEach((id, summary) -> {
            var name = summary.name();
            if (name != null && !name.isBlank()) {
                names.put(id, name.strip().split("\\s+")[0]);
            }
        });
        return names;
    }

    private static ReferralCustomer customerOf(CustomerStanding standing) {
        return new ReferralCustomer(standing.id(), standing.phoneNumber(), standing.firstName(), standing.active());
    }
}
