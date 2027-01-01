package com.amansi.chat.application;

import com.amansi.booking.application.BookingProgressed;
import com.amansi.booking.application.BookingTableChanged;
import com.amansi.chat.domain.BookingChatContextProvider;
import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.ChatEvent;
import com.amansi.chat.domain.ChatEventPublisher;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.chat.domain.MessageKind;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

import java.nio.charset.StandardCharsets;
import java.util.UUID;
import java.util.stream.Collectors;

@Component
class BookingConversationListener {

    private final RestaurantThreads threads;
    private final ConversationNotes notes;
    private final ConversationRepository conversations;
    private final BookingChatContextProvider bookings;
    private final ChatEventPublisher events;

    BookingConversationListener(
            RestaurantThreads threads, ConversationNotes notes, ConversationRepository conversations,
            BookingChatContextProvider bookings, ChatEventPublisher events) {
        this.threads = threads;
        this.notes = notes;
        this.conversations = conversations;
        this.bookings = bookings;
        this.events = events;
    }

    @ApplicationModuleListener
    void on(BookingTableChanged event) {
        var thread = threads.between(event.customerId(), event.businessId());
        var restaurant = ChatActor.vendor(event.businessId(), event.staffAccountId());
        var tables = event.tables().stream().map(String::valueOf).collect(Collectors.joining(", "));
        notes.add(thread.id(), restaurant, event.changeId(), MessageKind.TABLE_CHANGED, tables, null);
        if (event.word() != null) {
            notes.add(thread.id(), restaurant, wordIdOf(event.changeId()), MessageKind.TEXT, event.word(), null);
        }
    }

    @ApplicationModuleListener
    void on(BookingProgressed event) {
        bookings.of(event.bookingId())
            .filter(booking -> !booking.open())
            .flatMap(booking -> conversations.findRestaurantThread(booking.customerId(), booking.businessId()))
            .filter(thread -> !threads.isOpen(thread))
            .ifPresent(thread -> events.publish(ChatEvent.ended(thread)));
    }

    private static UUID wordIdOf(UUID changeId) {
        return UUID.nameUUIDFromBytes(("word of " + changeId).getBytes(StandardCharsets.UTF_8));
    }
}
