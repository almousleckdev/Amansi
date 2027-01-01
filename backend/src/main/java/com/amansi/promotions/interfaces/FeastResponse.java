package com.amansi.promotions.interfaces;

import com.amansi.promotions.domain.Feast;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;
import java.util.UUID;

public record FeastResponse(
    UUID id, @Nullable String code, String name, @Nullable LocalDate startsOn, @Nullable LocalDate endsOn) {

    static FeastResponse from(Feast feast) {
        return new FeastResponse(feast.id(), feast.code(), feast.name(), feast.startsOn(), feast.endsOn());
    }
}
