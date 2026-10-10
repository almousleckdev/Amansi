package com.amansi.notifications.application;

import com.amansi.notifications.domain.EmailSender;
import com.amansi.vendormanagement.application.VendorApplicationApproved;
import com.amansi.vendormanagement.application.VendorApplicationRejected;
import com.amansi.vendormanagement.application.VendorApplicationSubmitted;
import com.amansi.vendormanagement.application.VendorBusinessDeactivated;
import com.amansi.vendormanagement.application.VendorBusinessReactivated;
import com.amansi.vendormanagement.application.VendorBusinessSuspended;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class VendorEmailListener {

    private final VendorEmailComposer composer;
    private final EmailSender emailSender;

    VendorEmailListener(VendorEmailComposer composer, EmailSender emailSender) {
        this.composer = composer;
        this.emailSender = emailSender;
    }

    @ApplicationModuleListener
    void on(VendorApplicationSubmitted event) {
        emailSender.send(composer.submitted(event));
    }

    @ApplicationModuleListener
    void on(VendorApplicationApproved event) {
        emailSender.send(composer.approved(event));
    }

    @ApplicationModuleListener
    void on(VendorApplicationRejected event) {
        emailSender.send(composer.rejected(event));
    }

    @ApplicationModuleListener
    void on(VendorBusinessSuspended event) {
        emailSender.send(composer.suspended(event));
    }

    @ApplicationModuleListener
    void on(VendorBusinessReactivated event) {
        emailSender.send(composer.reactivated(event));
    }

    @ApplicationModuleListener
    void on(VendorBusinessDeactivated event) {
        emailSender.send(composer.deactivated(event));
    }
}
