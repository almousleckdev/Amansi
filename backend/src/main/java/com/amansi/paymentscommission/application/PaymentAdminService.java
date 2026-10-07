package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.AuditLogService;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
public class PaymentAdminService {

    private static final String RESOURCE_TYPE = "PAYMENT";
    private static final String NOT_FOUND = "payment not found";

    private final PaymentSystemRepository payments;
    private final RefundService refunds;
    private final AuditLogService auditLog;

    public PaymentAdminService(PaymentSystemRepository payments, RefundService refunds, AuditLogService auditLog) {
        this.payments = payments;
        this.refunds = refunds;
        this.auditLog = auditLog;
    }

    @RequiresPermission(Permission.PAYMENT_REFUND)
    public Page<Payment> listByStatus(PaymentStatus status, PageRequest pageRequest) {
        return payments.findPageByStatus(status, pageRequest);
    }

    @RequiresPermission(Permission.PAYMENT_REFUND)
    public Payment retryRefund(UUID paymentId) {
        switch (refunds.retryFailedRefund(paymentId)) {
            case NOT_FOUND -> throw new ResourceNotFoundException(NOT_FOUND);
            case NOT_CLAIMED -> throw new ConflictException("only a payment whose refund failed can be retried");
            case STARTED -> auditLog.recordAdminAction("PAYMENT_REFUND_RETRY", RESOURCE_TYPE, paymentId.toString(), null);
        }
        return payments.findById(paymentId).orElseThrow(() -> new ResourceNotFoundException(NOT_FOUND));
    }
}
