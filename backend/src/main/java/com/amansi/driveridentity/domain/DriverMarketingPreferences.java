package com.amansi.driveridentity.domain;

public record DriverMarketingPreferences(boolean sms, boolean call, boolean email, boolean push, boolean chatApps) {

    public static DriverMarketingPreferences none() {
        return new DriverMarketingPreferences(false, false, false, false, false);
    }
}
