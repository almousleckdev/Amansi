package com.amansi.promotions.interfaces;

import com.amansi.promotions.domain.CampaignOverview;

public record CampaignOverviewResponse(long running, long budget, long uses, long amountGiven, long restaurants) {

    static CampaignOverviewResponse from(CampaignOverview overview) {
        return new CampaignOverviewResponse(
            overview.running(), overview.budget(), overview.uses(), overview.amountGiven(), overview.restaurants());
    }
}
