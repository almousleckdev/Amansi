package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.PricingConfig;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import org.springframework.stereotype.Service;

@Service
public class PricingRulesService {

    private final PricingConfig pricing;

    public PricingRulesService(PricingConfig pricing) {
        this.pricing = pricing;
    }

    @RequiresPermission(Permission.FINANCE_READ)
    public PricingConfig current() {
        return pricing;
    }
}
