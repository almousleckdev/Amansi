package com.amansi.chat.application;

import com.amansi.platform.api.ConflictException;
import org.jspecify.annotations.Nullable;

public record ChatAccess(boolean canSend, @Nullable String blockedCode) {

    public static ChatAccess allowed() {
        return new ChatAccess(true, null);
    }

    public static ChatAccess ended() {
        return new ChatAccess(false, ChatEndedException.CODE);
    }

    public static ChatAccess riderNotAssigned() {
        return new ChatAccess(false, RiderNotAssignedException.CODE);
    }

    public static ChatAccess beforePickup() {
        return new ChatAccess(false, ChatBeforePickupException.CODE);
    }

    public ConflictException refusal() {
        if (RiderNotAssignedException.CODE.equals(blockedCode)) {
            return new RiderNotAssignedException();
        }
        return ChatBeforePickupException.CODE.equals(blockedCode) ? new ChatBeforePickupException() : new ChatEndedException();
    }
}
