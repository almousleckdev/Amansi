package com.amansi.referrals.application;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
public class ReferralMaintenanceJob {

    private final ReferralMaintenanceService maintenance;

    ReferralMaintenanceJob(ReferralMaintenanceService maintenance) {
        this.maintenance = maintenance;
    }

    @Scheduled(fixedDelayString = "${amansi.referral.maintenance-interval:PT5M}")
    public void runOnce() {
        maintenance.run();
    }
}
