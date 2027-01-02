package com.amansi.booking.domain;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public interface TableWatchScanRepository {

    void removeBefore(LocalDate today);

    List<TableWatch> claimToCheck(Instant now);

    boolean claimOpening(UUID watchId, Instant openingAt);

    void tableTaken(UUID watchId);
}
