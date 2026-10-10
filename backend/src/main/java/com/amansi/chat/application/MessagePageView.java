package com.amansi.chat.application;

import java.util.List;

public record MessagePageView(List<MessageView> items, boolean hasMore) {

    public MessagePageView {
        items = List.copyOf(items);
    }
}
