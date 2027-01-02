package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableCompanyView;
import com.amansi.cartordering.application.TableOrderWindows;
import com.amansi.cartordering.domain.TableBillPayment;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record TableBillPaymentResponse(UUID id, CartPriceResponse amount, Instant deadline, boolean mine, @Nullable UUID payer) {

    static @Nullable TableBillPaymentResponse from(@Nullable TableBillPayment payment, TableOrderWindows windows, TableCompanyView company, UUID viewer) {
        return payment == null ? null : new TableBillPaymentResponse(
            payment.id(), CartPriceResponse.from(payment.amount()), payment.deadline(windows.payment()),
            payment.customerId().equals(viewer), company.personIdOf(payment.customerId()));
    }
}
