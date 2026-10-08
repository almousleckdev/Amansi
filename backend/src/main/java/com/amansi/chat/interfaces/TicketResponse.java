package com.amansi.chat.interfaces;

public record TicketResponse(String ticket, int expiresInSeconds, String endpoint, String partyTopic) {
}
