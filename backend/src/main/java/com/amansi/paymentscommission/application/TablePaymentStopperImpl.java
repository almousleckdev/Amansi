package com.amansi.paymentscommission.application;

import com.amansi.cartordering.application.TablePaymentStopper;
import com.amansi.paymentscommission.domain.CancelResult;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import com.amansi.platform.api.ProviderUnavailableException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
class TablePaymentStopperImpl implements TablePaymentStopper {

    private static final Logger LOGGER = LoggerFactory.getLogger(TablePaymentStopperImpl.class);

    private final PaymentSystemRepository payments;
    private final PaymentCancellation cancellation;
    private final PaymentSettlement settlement;

    TablePaymentStopperImpl(
            PaymentSystemRepository payments, PaymentCancellation cancellation, PaymentSettlement settlement) {
        this.payments = payments;
        this.cancellation = cancellation;
        this.settlement = settlement;
    }

    @Override
    public void stop(UUID billId) {
        payments.findByOrderId(billId).filter(payment -> payment.status() == PaymentStatus.PENDING).ifPresent(payment -> {
            try {
                if (cancellation.cancel(payment) == CancelResult.ALREADY_SUCCEEDED) {
                    settlement.settle(payment.id());
                }
            } catch (ProviderUnavailableException unavailable) {
                LOGGER.warn("table payment {} could not be stopped at the provider", payment.id());
            }
        });
    }
}
