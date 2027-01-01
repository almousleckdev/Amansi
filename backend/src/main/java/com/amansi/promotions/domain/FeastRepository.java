package com.amansi.promotions.domain;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface FeastRepository {

    List<Feast> findAll();

    Optional<Feast> findById(UUID id);

    void insert(Feast feast, Instant now);

    void update(Feast feast, Instant now);
}
