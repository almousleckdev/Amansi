package com.amansi.testsupport;

import com.amansi.vendormanagement.domain.BookingSettings;
import com.amansi.vendormanagement.domain.BookingSettingsRepository;

import java.util.Collection;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

public final class BookingRules {

    private BookingRules() {
    }

    public static BookingSettingsRepository everywhere(BookingSettings settings) {
        var repository = mock(BookingSettingsRepository.class);
        when(repository.findByLocations(any())).thenAnswer(call -> call.<Collection<UUID>>getArgument(0).stream()
            .collect(Collectors.toMap(Function.identity(), id -> settings)));
        return repository;
    }
}
