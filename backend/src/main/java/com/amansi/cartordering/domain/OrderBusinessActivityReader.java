package com.amansi.cartordering.domain;

import java.util.UUID;

public interface OrderBusinessActivityReader {
    boolean hasOpenWork(UUID businessId);
}
