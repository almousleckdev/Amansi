package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface SubscriptionRepository {

    Optional<BusinessSubscription> find(UUID businessId);

    Optional<BusinessSubscription> findForUpdate(UUID businessId);

    void insert(BusinessSubscription subscription);

    boolean update(BusinessSubscription subscription);

    void insertPayment(SubscriptionPayment payment, @Nullable UUID requestId);

    Optional<SubscriptionPayment> findPaymentByRequestId(UUID businessId, UUID requestId);

    List<SubscriptionPayment> paymentsOf(UUID businessId);

    List<UUID> activeBusinessesDueBefore(Instant dueCutoff);

    List<SubscriptionReminder> claimDueSoon(Instant now, Instant dueBy);

    List<SubscriptionReminder> claimOverdue(Instant now, Instant dueAfter);

    Set<UUID> dueBefore(Collection<UUID> businessIds, Instant dueCutoff);

    Page<SubscriptionOverview> search(SubscriptionFilter filter, Instant now, SubscriptionPolicy policy, PageRequest pageRequest);
}
