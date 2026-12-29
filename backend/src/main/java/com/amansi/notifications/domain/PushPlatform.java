package com.amansi.notifications.domain;

public enum PushPlatform {
    ANDROID,
    IOS,
    WEB;

    public PushDeviceKind kind() {
        return this == WEB ? PushDeviceKind.BROWSER : PushDeviceKind.PHONE;
    }
}
