package com.amansi.promotions.domain;

import java.time.Instant;
import java.util.List;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.Optional;
import java.util.UUID;

public interface CampaignRepository {

    void insert(Campaign campaign);

    boolean update(Campaign campaign);

    Optional<Campaign> findById(UUID id);

    List<Campaign> liveWithBanner(Instant now);

    List<Campaign> liveWithCoupon(Instant now);

    CampaignOverview overview(Instant now);

    Page<CampaignView> search(CampaignFilter filter, PageRequest pageRequest);
}
