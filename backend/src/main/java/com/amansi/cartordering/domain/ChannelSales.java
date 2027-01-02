package com.amansi.cartordering.domain;

public record ChannelSales(long orders, long foodSales) {

    public static final ChannelSales NONE = new ChannelSales(0, 0);
}
