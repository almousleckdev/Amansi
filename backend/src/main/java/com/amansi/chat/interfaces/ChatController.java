package com.amansi.chat.interfaces;

import com.amansi.chat.application.ChatImageService;
import com.amansi.chat.application.ChatTicketService;
import com.amansi.chat.application.ChatVoiceService;
import com.amansi.chat.application.ConversationService;
import com.amansi.chat.application.MessageService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.time.Duration;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping({"/api/v1/customer/chat", "/api/v1/driver/chat", "/api/v1/vendor/chat"})
public class ChatController {

    private final ChatActorResolver actors;
    private final ConversationService conversations;
    private final MessageService messages;
    private final ChatImageService images;
    private final ChatVoiceService voices;
    private final ChatTicketService tickets;
    private final ChatResponseMapper mapper;

    ChatController(
            ChatActorResolver actors, ConversationService conversations, MessageService messages, ChatImageService images,
            ChatVoiceService voices,
            ChatTicketService tickets, ChatResponseMapper mapper) {
        this.actors = actors;
        this.conversations = conversations;
        this.messages = messages;
        this.images = images;
        this.voices = voices;
        this.tickets = tickets;
        this.mapper = mapper;
    }

    @PostMapping("/ws-ticket")
    public TicketResponse ticket() {
        return mapper.ticket(tickets.issue(actors.current(), actors.currentType()));
    }

    @GetMapping("/conversations")
    public List<ConversationResponse> list() {
        return conversations.list(actors.current()).stream().map(mapper::conversation).toList();
    }

    @PostMapping("/conversations/orders")
    public ConversationResponse open(@Valid @RequestBody OpenOrderConversationRequest request) {
        return mapper.conversation(conversations.open(actors.current(), request.orderId(), request.with()));
    }

    @PostMapping("/conversations/restaurants")
    public ConversationResponse openRestaurant(@Valid @RequestBody OpenRestaurantConversationRequest request) {
        return mapper.conversation(conversations.openRestaurant(actors.current(), request.businessId()));
    }

    @PostMapping("/conversations/bookings")
    public ConversationResponse openBooking(@Valid @RequestBody OpenBookingConversationRequest request) {
        return mapper.conversation(conversations.openBooking(actors.current(), request.bookingId()));
    }

    @DeleteMapping("/conversations/{conversationId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable UUID conversationId) {
        conversations.hide(actors.current(), conversationId);
    }

    @GetMapping("/conversations/{conversationId}")
    public ConversationResponse get(@PathVariable UUID conversationId) {
        return mapper.conversation(conversations.get(actors.current(), conversationId));
    }

    @GetMapping("/conversations/{conversationId}/messages")
    public MessagePageResponse history(
            @PathVariable UUID conversationId, @RequestParam(required = false) Long before,
            @RequestParam(required = false) Long after, @RequestParam(defaultValue = "30") int limit) {
        return mapper.page(messages.history(actors.current(), conversationId, before, after, limit));
    }

    @PostMapping("/conversations/{conversationId}/messages")
    public ResponseEntity<MessageResponse> send(
            @PathVariable UUID conversationId, @Valid @RequestBody SendMessageRequest request) {
        var result = messages.send(actors.current(), conversationId, request.toCommand());
        return ResponseEntity.status(result.duplicate() ? HttpStatus.OK : HttpStatus.CREATED)
            .body(mapper.message(result.message()));
    }

    @PostMapping("/conversations/{conversationId}/read")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void read(@PathVariable UUID conversationId, @Valid @RequestBody MarkReadRequest request) {
        messages.markRead(actors.current(), conversationId, request.upToSequence());
    }

    @PostMapping("/conversations/{conversationId}/images")
    @ResponseStatus(HttpStatus.CREATED)
    public ChatImageResponse upload(@PathVariable UUID conversationId, @RequestPart("file") MultipartFile file) {
        return mapper.image(images.upload(actors.current(), conversationId, file));
    }

    @PostMapping("/conversations/{conversationId}/voice-notes")
    @ResponseStatus(HttpStatus.CREATED)
    public ChatVoiceResponse uploadVoice(
            @PathVariable UUID conversationId, @RequestPart("file") MultipartFile file, @RequestParam long durationMs) {
        return mapper.voice(voices.upload(actors.current(), conversationId, file, Duration.ofMillis(durationMs)));
    }

    @GetMapping("/unread-count")
    public UnreadResponse unread() {
        return new UnreadResponse(messages.unreadTotal(actors.current()));
    }
}
