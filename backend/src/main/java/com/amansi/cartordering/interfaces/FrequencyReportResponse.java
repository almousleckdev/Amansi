package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.FrequencyBucket;
import java.util.List;

public record FrequencyReportResponse(String label, long customers) {

    static List<FrequencyReportResponse> of(List<FrequencyBucket> buckets) {
        return buckets.stream().map(b -> new FrequencyReportResponse(b.label(), b.customers())).toList();
    }
}
