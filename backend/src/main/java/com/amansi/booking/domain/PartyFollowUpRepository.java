package com.amansi.booking.domain;

import java.time.Instant;
import java.util.List;

public interface PartyFollowUpRepository {

    List<LapsedParty> closeDue(Instant now);

    List<LapsedParty> claimReminders(Instant now);
}
