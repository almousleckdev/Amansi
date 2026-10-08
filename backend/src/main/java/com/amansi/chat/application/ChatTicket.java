package com.amansi.chat.application;

public record ChatTicket(String ticket, int expiresInSeconds, String partyTopic) {
}
