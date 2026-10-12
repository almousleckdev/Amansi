package com.amansi.notifications.application;

import com.amansi.notifications.domain.EmailMessage;
import com.amansi.vendormanagement.application.VendorApplicationApproved;
import com.amansi.vendormanagement.application.VendorApplicationRejected;
import com.amansi.vendormanagement.application.VendorApplicationSubmitted;
import com.amansi.vendormanagement.application.VendorBusinessDeactivated;
import com.amansi.vendormanagement.application.VendorBusinessReactivated;
import com.amansi.vendormanagement.application.VendorBusinessSuspended;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
class VendorEmailComposer {

    private static final String PANEL_LABEL = "Ouvrir mon espace / Open my dashboard";

    private final BrandedEmailLayout layout = new BrandedEmailLayout();
    private final String panelUrl;
    private final String supportEmail;

    VendorEmailComposer(
            @Value("${amansi.mail.vendor-panel-url:}") String panelUrl,
            @Value("${amansi.mail.support-email:support@naddinaexpress.com}") String supportEmail) {
        this.panelUrl = panelUrl;
        this.supportEmail = supportEmail;
    }

    EmailMessage submitted(VendorApplicationSubmitted event) {
        return layout.render(event.email(), new EmailContent(
            "Naddina : candidature reçue / application received",
            new EmailSection("Nous avons reçu votre candidature", List.of(
                "Bonjour,",
                "Nous avons bien reçu la candidature de " + event.displayName() + ". Notre équipe l'examine et vous recevrez un e-mail dès qu'une décision est prise.",
                "Vous pouvez suivre l'état de votre candidature depuis votre espace restaurant.")),
            new EmailSection("We received your application", List.of(
                "Hello,",
                "We have received the application for " + event.displayName() + ". Our team is reviewing it and you will get an email as soon as a decision is made.",
                "You can follow its status from your restaurant dashboard.")),
            panelAction()));
    }

    EmailMessage approved(VendorApplicationApproved event) {
        return layout.render(event.email(), new EmailContent(
            "Naddina : votre restaurant est approuvé / your restaurant is approved",
            new EmailSection("Votre restaurant est approuvé", List.of(
                "Bonne nouvelle : " + event.displayName() + " est approuvé sur Naddina.",
                "Vous pouvez maintenant ajouter votre menu, régler vos horaires et recevoir des commandes depuis votre espace restaurant.")),
            new EmailSection("Your restaurant is approved", List.of(
                "Good news: " + event.displayName() + " is now approved on Naddina.",
                "You can now add your menu, set your opening hours and start receiving orders from your restaurant dashboard.")),
            panelAction()));
    }

    EmailMessage rejected(VendorApplicationRejected event) {
        var frenchNext = event.canResubmit()
            ? "Vous pouvez corriger votre candidature et la renvoyer depuis votre espace restaurant."
            : "Cette décision est définitive. Pour toute question, écrivez à " + supportEmail + ".";
        var englishNext = event.canResubmit()
            ? "You can fix your application and send it again from your restaurant dashboard."
            : "This decision is final. For any question, write to " + supportEmail + ".";
        return layout.render(event.email(), new EmailContent(
            "Naddina : candidature non approuvée / application not approved",
            new EmailSection("Votre candidature n'a pas été approuvée", List.of(
                "La candidature de " + event.displayName() + " n'a pas été approuvée.",
                "Motif : " + event.reason(),
                frenchNext)),
            new EmailSection("Your application was not approved", List.of(
                "The application for " + event.displayName() + " was not approved.",
                "Reason: " + event.reason(),
                englishNext)),
            event.canResubmit() ? panelAction() : null));
    }

    EmailMessage suspended(VendorBusinessSuspended event) {
        return layout.render(event.email(), new EmailContent(
            "Naddina : restaurant suspendu / restaurant suspended",
            new EmailSection("Votre restaurant est suspendu", List.of(
                event.displayName() + " est suspendu sur Naddina : il ne reçoit plus de commandes.",
                "Motif : " + event.reason(),
                "Pour toute question, écrivez à " + supportEmail + ".")),
            new EmailSection("Your restaurant is suspended", List.of(
                event.displayName() + " is suspended on Naddina and no longer receives orders.",
                "Reason: " + event.reason(),
                "For any question, write to " + supportEmail + ".")),
            null));
    }

    EmailMessage reactivated(VendorBusinessReactivated event) {
        return layout.render(event.email(), new EmailContent(
            "Naddina : restaurant réactivé / restaurant reactivated",
            new EmailSection("Votre restaurant est réactivé", List.of(
                event.displayName() + " est de nouveau actif sur Naddina. Vous pouvez recevoir des commandes.")),
            new EmailSection("Your restaurant is active again", List.of(
                event.displayName() + " is active on Naddina again. You can receive orders.")),
            panelAction()));
    }

    EmailMessage deactivated(VendorBusinessDeactivated event) {
        return layout.render(event.email(), new EmailContent(
            "Naddina : restaurant désactivé / restaurant deactivated",
            new EmailSection("Votre restaurant est désactivé", List.of(
                event.displayName() + " a été désactivé sur Naddina.",
                "Motif : " + event.reason(),
                "Pour toute question, écrivez à " + supportEmail + ".")),
            new EmailSection("Your restaurant is deactivated", List.of(
                event.displayName() + " has been deactivated on Naddina.",
                "Reason: " + event.reason(),
                "For any question, write to " + supportEmail + ".")),
            null));
    }

    private EmailAction panelAction() {
        return panelUrl.isBlank() ? null : new EmailAction(PANEL_LABEL, panelUrl);
    }
}
