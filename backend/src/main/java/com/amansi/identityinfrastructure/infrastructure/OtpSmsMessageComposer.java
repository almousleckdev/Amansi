package com.amansi.identityinfrastructure.infrastructure;

class OtpSmsMessageComposer {

    String compose(String code) {
        return "Bienvenue chez Naddina! Votre code de vérification est %s. "
            .formatted(code) + "Valable pendant 5 minutes. Ne le partagez avec personne.";
    }
}
