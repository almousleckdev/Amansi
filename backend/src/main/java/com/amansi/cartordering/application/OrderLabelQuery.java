package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderLabel;
import com.amansi.cartordering.domain.OrderLabels;
import com.amansi.cartordering.domain.PlatformOrderLabels;
import com.amansi.cartordering.domain.TenantOrderLabels;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.util.Collection;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

@NamedInterface
@Service
public class OrderLabelQuery {

    private final TenantOrderLabels tenantLabels;
    private final PlatformOrderLabels platformLabels;

    public OrderLabelQuery(TenantOrderLabels tenantLabels, PlatformOrderLabels platformLabels) {
        this.tenantLabels = tenantLabels;
        this.platformLabels = platformLabels;
    }

    public Map<UUID, OrderFinanceSummary> ofRestaurant(Collection<UUID> orderIds) {
        return summaries(tenantLabels, orderIds);
    }

    public Map<UUID, OrderFinanceSummary> ofPlatform(Collection<UUID> orderIds) {
        return summaries(platformLabels, orderIds);
    }

    private static Map<UUID, OrderFinanceSummary> summaries(OrderLabels labels, Collection<UUID> orderIds) {
        return labels.labelsOf(orderIds).entrySet().stream()
            .collect(Collectors.toMap(Map.Entry::getKey, entry -> summaryOf(entry.getValue())));
    }

    private static OrderFinanceSummary summaryOf(OrderLabel label) {
        return new OrderFinanceSummary(
            label.reference(), label.businessName(), label.foodSales(), label.deliveryFee(), label.serviceFee(),
            label.total());
    }
}
