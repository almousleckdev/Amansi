package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.BookingSettingsRepository;
import com.amansi.vendormanagement.domain.DiningTable;
import com.amansi.vendormanagement.domain.DiningTableRepository;
import com.amansi.vendormanagement.domain.PublicLocationSnapshot;
import org.springframework.stereotype.Component;

import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

@Component
public class BookableLocations {

    private final BookingSettingsRepository settings;
    private final DiningTableRepository tables;

    public BookableLocations(BookingSettingsRepository settings, DiningTableRepository tables) {
        this.settings = settings;
        this.tables = tables;
    }

    Map<UUID, BookableLocation> of(Collection<PublicLocationSnapshot> snapshots) {
        var ids = snapshots.stream().map(PublicLocationSnapshot::id).toList();
        var settingsOfEach = settings.findByLocations(ids);
        var tablesOfEach = tables.findByLocations(ids).stream().collect(Collectors.groupingBy(DiningTable::locationId));
        return snapshots.stream()
            .map(snapshot -> BookableLocation.of(
                snapshot, settingsOfEach.get(snapshot.id()), tablesOfEach.getOrDefault(snapshot.id(), List.of())))
            .collect(Collectors.toMap(BookableLocation::id, Function.identity()));
    }
}
