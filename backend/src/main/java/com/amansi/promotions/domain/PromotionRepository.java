package com.amansi.promotions.domain;

import java.util.Collection;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface PromotionRepository {

    void insert(Promotion promotion);

    boolean update(Promotion promotion);

    Optional<Promotion> findById(UUID id);

    Page<PromotionView> search(OfferFilter filter, PageRequest pageRequest);

    List<Promotion> liveAt(UUID businessId, UUID locationId, Instant now);

    List<Promotion> liveEverywhere(Instant now);

    List<Promotion> liveOf(Collection<UUID> businessIds, Instant now);

    List<Promotion> publishedOf(UUID businessId, Instant now);
}
