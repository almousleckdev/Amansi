package com.amansi.notifications.application;

import com.amansi.notifications.domain.EmailSender;
import com.amansi.vendormanagement.application.VendorApplicationApproved;
import com.amansi.vendormanagement.application.VendorApplicationRejected;
import com.amansi.vendormanagement.application.VendorApplicationSubmitted;
import com.amansi.vendormanagement.application.VendorBusinessDeactivated;
import com.amansi.vendormanagement.application.VendorBusinessReactivated;
import com.amansi.vendormanagement.application.VendorBusinessSuspended;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;

@Component
@Async("emailTaskExecutor")
class VendorEmailListener {

    private final VendorEmailComposer composer;
    private final EmailSender emailSender;

    VendorEmailListener(VendorEmailComposer composer, EmailSender emailSender) {
        this.composer = composer;
        this.emailSender = emailSender;
    }

    @TransactionalEventListener
    void on(VendorApplicationSubmitted event) {
        emailSender.send(composer.submitted(event));
    }

    @TransactionalEventListener
    void on(VendorApplicationApproved event) {
        emailSender.send(composer.approved(event));
    }

    @TransactionalEventListener
    void on(VendorApplicationRejected event) {
        emailSender.send(composer.rejected(event));
    }

    @TransactionalEventListener
    void on(VendorBusinessSuspended event) {
        emailSender.send(composer.suspended(event));
    }

    @TransactionalEventListener
    void on(VendorBusinessReactivated event) {
        emailSender.send(composer.reactivated(event));
    }

    @TransactionalEventListener
    void on(VendorBusinessDeactivated event) {
        emailSender.send(composer.deactivated(event));
    }
}
