package com.amansi.referrals.domain;

import java.util.Optional;
import java.util.UUID;

public interface ReferralTokenCodec {

    String tokenFor(UUID invitationId);

    Optional<UUID> invitationIdOf(String token);
}
