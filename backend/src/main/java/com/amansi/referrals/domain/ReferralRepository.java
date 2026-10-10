package com.amansi.referrals.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface ReferralRepository {

    boolean insert(Referral referral);

    void update(Referral referral);

    Optional<Referral> findById(UUID id);

    Optional<Referral> findByIdForUpdate(UUID id);

    Optional<Referral> findByReferredCustomerForUpdate(UUID referredCustomerId);

    boolean existsForReferredCustomer(UUID referredCustomerId);

    long countTakingASlot(UUID invitationId);

    Page<Referral> pageOfInviter(UUID inviterCustomerId, PageRequest pageRequest);

    Page<Referral> search(@Nullable ReferralStatus status, @Nullable UUID inviterCustomerId, PageRequest pageRequest);

    List<Referral> openAfter(@Nullable UUID afterReferralId, int limit);

    Optional<Referral> findByReferredCustomer(UUID referredCustomerId);
}
