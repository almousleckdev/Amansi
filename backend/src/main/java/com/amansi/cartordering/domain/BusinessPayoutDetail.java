package com.amansi.cartordering.domain;

import java.util.List;

public record BusinessPayoutDetail(BusinessBalance balance, List<LocationBalance> locations) {
}
