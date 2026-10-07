package com.amansi.driveridentity.application;

import org.jspecify.annotations.Nullable;

public record EmergencyContact(String name, String relationship, String phone, @Nullable String address) {
}
