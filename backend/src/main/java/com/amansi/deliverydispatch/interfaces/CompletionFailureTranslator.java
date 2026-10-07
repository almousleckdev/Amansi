package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.domain.CompletionResult;
import com.amansi.platform.api.ConflictException;
import org.springframework.stereotype.Component;

import java.util.Map;

@Component
class CompletionFailureTranslator {

    void requireDelivered(CompletionResult result) {
        switch (result) {
            case WRONG_CODE -> throw new ConflictException("the delivery code is wrong", "WRONG_DELIVERY_CODE", Map.of());
            case LOCKED -> throw new ConflictException(
                "too many wrong codes, contact support to finish this delivery", "DELIVERY_CODE_LOCKED", Map.of());
            case DELIVERED -> {
            }
        }
    }
}
