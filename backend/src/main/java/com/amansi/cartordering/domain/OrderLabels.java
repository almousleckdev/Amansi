package com.amansi.cartordering.domain;

import java.util.Collection;
import java.util.Map;
import java.util.UUID;

public interface OrderLabels {

    Map<UUID, OrderLabel> labelsOf(Collection<UUID> orderIds);
}
