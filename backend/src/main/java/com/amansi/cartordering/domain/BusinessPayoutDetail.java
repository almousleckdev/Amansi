package com.amansi.cartordering.domain;

import com.amansi.cartordering.domain.BusinessBalance;

import java.util.List;

public record BusinessPayoutDetail(BusinessBalance balance, List<LocationBalance> locations) {
}
