package com.amansi.booking.domain;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public interface TableWatchRepository {

    void lockCustomer(UUID customerId);

    int countBesides(UUID locationId, LocalDate day, LocalDate today);

    TableWatch save(TableWatch watch);

    List<TableWatch> comingFrom(LocalDate today);

    boolean remove(UUID id);

    void removeFor(UUID locationId, LocalDate day);
}
