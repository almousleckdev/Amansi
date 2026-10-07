package com.amansi.vendormanagement.domain;

public record DeliveryAreaPolicy(boolean enforced) {

    public static DeliveryAreaPolicy enforcing() {
        return new DeliveryAreaPolicy(true);
    }

    public static DeliveryAreaPolicy ignoring() {
        return new DeliveryAreaPolicy(false);
    }
}
