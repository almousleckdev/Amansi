package com.amansi.promotions.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.Optional;
import java.util.UUID;

public interface CampaignRepository {

    void insert(Campaign campaign);

    boolean update(Campaign campaign);

    Optional<Campaign> findById(UUID id);

    Page<CampaignView> search(CampaignFilter filter, PageRequest pageRequest);
}
