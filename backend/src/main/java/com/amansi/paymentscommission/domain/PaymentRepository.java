package com.amansi.paymentscommission.domain;

import java.util.Optional;
import java.util.UUID;

public interface PaymentRepository {

    boolean insert(Payment payment);

    Optional<Payment> findByOrderIdAndCustomerId(UUID orderId, UUID customerId);
}
