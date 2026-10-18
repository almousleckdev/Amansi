package com.amansi.notifications.application;

import jakarta.annotation.PostConstruct;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.env.Environment;
import org.springframework.core.env.Profiles;
import org.springframework.stereotype.Component;

import java.net.URI;
import java.util.Locale;
import java.util.Set;

@Component
class VendorPanelUrlGuard {

    private static final Set<String> LOCAL_HOSTS = Set.of("localhost", "127.0.0.1", "0.0.0.0", "::1", "[::1]");

    private final String panelUrl;
    private final Environment environment;

    VendorPanelUrlGuard(@Value("${amansi.mail.vendor-panel-url:}") String panelUrl, Environment environment) {
        this.panelUrl = panelUrl;
        this.environment = environment;
    }

    @PostConstruct
    void rejectUnusableLinkInProduction() {
        if (environment.acceptsProfiles(Profiles.of("prod")) && !isUsableForVendors(panelUrl)) {
            throw new IllegalStateException(
                "amansi.mail.vendor-panel-url must be a public https address when the prod profile is active");
        }
    }

    static boolean isUsableForVendors(String url) {
        if (url.isBlank()) {
            return true;
        }
        try {
            var address = URI.create(url.trim());
            var host = address.getHost();
            return "https".equalsIgnoreCase(address.getScheme()) && host != null
                && !LOCAL_HOSTS.contains(host.toLowerCase(Locale.ROOT));
        } catch (IllegalArgumentException malformed) {
            return false;
        }
    }
}
