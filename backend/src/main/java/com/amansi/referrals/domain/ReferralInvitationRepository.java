package com.amansi.referrals.domain;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface ReferralInvitationRepository {

    void lockInviter(UUID inviterCustomerId);

    void insert(ReferralInvitation invitation);

    void update(ReferralInvitation invitation);

    Optional<ReferralInvitation> findById(UUID id);

    Optional<ReferralInvitation> findByIdForUpdate(UUID id);

    Optional<ReferralInvitation> findActiveOf(UUID inviterCustomerId);

    Optional<Instant> lastCreatedAt(UUID inviterCustomerId);

    List<UUID> activeExpiredAt(Instant moment, int limit);
}
