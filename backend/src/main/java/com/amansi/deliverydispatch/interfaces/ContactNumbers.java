package com.amansi.deliverydispatch.interfaces;

import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

@Component
class ContactNumbers {

    private final boolean hidden;

    ContactNumbers(@Value("${amansi.dispatch.hide-phone-numbers:false}") boolean hidden) {
        this.hidden = hidden;
    }

    @Nullable String shown(@Nullable String phoneNumber) {
        return hidden ? PhoneNumber.hidden(phoneNumber) : phoneNumber;
    }
}
