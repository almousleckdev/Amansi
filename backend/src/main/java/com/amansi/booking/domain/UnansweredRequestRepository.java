package com.amansi.booking.domain;

import java.time.Instant;
import java.util.List;

public interface UnansweredRequestRepository {

    List<UnansweredRequest> closeDue(Instant now);

    List<UnansweredRequest> claimReminders(Instant now);
}
