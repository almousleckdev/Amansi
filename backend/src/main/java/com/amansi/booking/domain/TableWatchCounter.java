package com.amansi.booking.domain;

import java.time.LocalDate;
import java.util.UUID;

public interface TableWatchCounter {

    int waitingFor(UUID locationId, LocalDate day);
}
