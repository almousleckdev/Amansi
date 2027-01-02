package com.amansi.paymentscommission.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface PaymentSystemRepository {

    Optional<Payment> findByProviderReferenceForUpdate(String reference);

    Optional<Payment> findByIdForUpdate(UUID id);

    Optional<Payment> findById(UUID id);

    Optional<Payment> findByOrderId(UUID orderId);

    void save(Payment payment);

    List<Payment> findByStatus(PaymentStatus status, int limit);

    List<Payment> findByStatusAfter(
        PaymentStatus status, @Nullable Instant afterCreatedAt, @Nullable UUID afterId, int limit);

    Page<Payment> findPageByStatus(PaymentStatus status, PageRequest pageRequest);

    List<Payment> findStuckRefunds(Instant updatedBefore, int limit);
}
