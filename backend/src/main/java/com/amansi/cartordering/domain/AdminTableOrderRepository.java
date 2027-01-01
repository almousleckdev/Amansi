package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

public interface AdminTableOrderRepository {

    Page<AdminTableOrder> search(@Nullable PaymentMethod payment, @Nullable String text, PageRequest pageRequest);
}
