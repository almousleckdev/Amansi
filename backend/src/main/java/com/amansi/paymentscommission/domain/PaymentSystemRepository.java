package com.amansi.paymentscommission.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface PaymentSystemRepository {

    Optional<Payment> findByProviderReferenceForUpdate(String reference);

    Optional<Payment> findByIdForUpdate(UUID id);

    void save(Payment payment);

    List<Payment> findByStatus(PaymentStatus status, int limit);

    Page<Payment> findPageByStatus(PaymentStatus status, PageRequest pageRequest);

    List<Payment> findStuckRefunds(Instant updatedBefore, int limit);
}
