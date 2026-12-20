package com.amansi.notifications.application;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.mock.env.MockEnvironment;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class VendorPanelUrlGuardTests {

    private static MockEnvironment production() {
        var environment = new MockEnvironment();
        environment.setActiveProfiles("prod");
        return environment;
    }

    @ParameterizedTest
    @ValueSource(strings = {"https://vendor.naddinaexpress.com", "HTTPS://Vendor.Naddinaexpress.com/login", ""})
    void aPublicHttpsAddressOrNoAddressIsUsable(String url) {
        assertThat(VendorPanelUrlGuard.isUsableForVendors(url)).isTrue();
    }

    @ParameterizedTest
    @ValueSource(strings = {
        "http://localhost:3001", "https://localhost", "http://127.0.0.1:3001", "https://0.0.0.0", "https://[::1]:3001",
        "https://LOCALHOST:3001", "http://vendor.naddinaexpress.com", "vendor.naddinaexpress.com", "https://", "not a url"})
    void aLocalPlainOrMalformedAddressIsNotUsable(String url) {
        assertThat(VendorPanelUrlGuard.isUsableForVendors(url)).isFalse();
    }

    @Test
    void productionRefusesToStartWithALocalAddress() {
        var guard = new VendorPanelUrlGuard("http://localhost:3001", production());

        assertThatThrownBy(guard::rejectUnusableLinkInProduction)
            .isInstanceOf(IllegalStateException.class)
            .hasMessageContaining("vendor-panel-url");
    }

    @Test
    void productionStartsWithTheRealAddress() {
        var guard = new VendorPanelUrlGuard("https://vendor.naddinaexpress.com", production());

        assertThatCode(guard::rejectUnusableLinkInProduction).doesNotThrowAnyException();
    }

    @Test
    void otherProfilesMayUseALocalAddress() {
        var guard = new VendorPanelUrlGuard("http://localhost:3001", new MockEnvironment());

        assertThatCode(guard::rejectUnusableLinkInProduction).doesNotThrowAnyException();
    }
}
