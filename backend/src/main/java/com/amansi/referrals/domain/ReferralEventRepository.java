package com.amansi.referrals.domain;

import java.util.List;
import java.util.UUID;

public interface ReferralEventRepository {

    void record(ReferralEvent event);

    List<ReferralEvent> ofReferral(UUID referralId);

    List<ReferralEvent> ofInvitation(UUID invitationId);
}
