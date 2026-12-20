package com.amansi.identityinfrastructure.infrastructure;

import jakarta.validation.Validation;
import jakarta.validation.Validator;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class OrangeSmsPropertiesTests {

    private final Validator validator = Validation.buildDefaultValidatorFactory().getValidator();

    private OrangeSmsProperties valid() {
        return new OrangeSmsProperties(
            "Basic abc", "https://api.orange.com/oauth/v3/token",
            "https://api.orange.com/smsmessaging/v1/outbound/{sender}/requests", "tel:+22370000000", "Naddina");
    }

    @Test
    void acceptsACompleteConfiguration() {
        assertThat(validator.validate(valid())).isEmpty();
    }

    @Test
    void rejectsABlankAuthorizationHeader() {
        var properties = new OrangeSmsProperties(
            "", valid().tokenUrl(), valid().smsUrl(), valid().senderNumber(), valid().senderName());
        assertThat(validator.validate(properties)).isNotEmpty();
    }

    @Test
    void rejectsABlankTokenUrl() {
        var properties = new OrangeSmsProperties(
            valid().authorizationHeader(), "", valid().smsUrl(), valid().senderNumber(), valid().senderName());
        assertThat(validator.validate(properties)).isNotEmpty();
    }

    @Test
    void rejectsASmsUrlWithoutTheSenderPlaceholder() {
        var properties = new OrangeSmsProperties(
            valid().authorizationHeader(), valid().tokenUrl(), "https://api.orange.com/sms", valid().senderNumber(),
            valid().senderName());
        assertThat(validator.validate(properties)).isNotEmpty();
    }

    @Test
    void rejectsASenderNumberWithoutThePhonePrefix() {
        var properties = new OrangeSmsProperties(
            valid().authorizationHeader(), valid().tokenUrl(), valid().smsUrl(), "+22370000000", valid().senderName());
        assertThat(validator.validate(properties)).isNotEmpty();
    }

    @Test
    void rejectsABlankSenderName() {
        var properties = new OrangeSmsProperties(
            valid().authorizationHeader(), valid().tokenUrl(), valid().smsUrl(), valid().senderNumber(), "");
        assertThat(validator.validate(properties)).isNotEmpty();
    }
}
