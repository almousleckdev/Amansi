package com.amansi.referrals.domain;

import java.util.Collection;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

public interface ReferralCustomerDirectory {

    Optional<ReferralCustomer> find(UUID customerId);

    Map<UUID, String> firstNamesOf(Collection<UUID> customerIds);
}
