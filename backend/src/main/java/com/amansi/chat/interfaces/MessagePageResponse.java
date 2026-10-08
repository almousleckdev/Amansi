package com.amansi.chat.interfaces;

import java.util.List;

public record MessagePageResponse(List<MessageResponse> items, boolean hasMore) {
}
