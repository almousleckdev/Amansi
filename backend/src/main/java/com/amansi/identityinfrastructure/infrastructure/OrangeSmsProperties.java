package com.amansi.identityinfrastructure.infrastructure;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

public record OrangeSmsProperties(

    @NotBlank
    String authorizationHeader,

    @NotBlank
    String tokenUrl,

    @NotBlank
    @Pattern(regexp = ".*\\{sender}.*")
    String smsUrl,

    @NotBlank
    @Pattern(regexp = "^tel:\\+[1-9]\\d{7,14}$")
    String senderNumber,

    @NotBlank
    String senderName
) {
}
