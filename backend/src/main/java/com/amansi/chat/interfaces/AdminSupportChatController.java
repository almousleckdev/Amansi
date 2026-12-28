package com.amansi.chat.interfaces;

import com.amansi.chat.application.SupportInboxService;
import com.amansi.sharedkernel.Page;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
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
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/chat")
public class AdminSupportChatController {

    private static final int MAX_PAGE_SIZE = 50;

    private final SupportInboxService inbox;
    private final ChatResponseMapper mapper;

    AdminSupportChatController(SupportInboxService inbox, ChatResponseMapper mapper) {
        this.inbox = inbox;
        this.mapper = mapper;
    }

    @PostMapping("/ws-ticket")
    public TicketResponse ticket() {
        return mapper.ticket(inbox.issueTicket());
    }

    @GetMapping("/threads")
    public Page<ConversationResponse> threads(
            @RequestParam(defaultValue = "false") boolean unreadOnly, @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return inbox.threads(unreadOnly, Math.max(page, 0), Math.max(1, Math.min(size, MAX_PAGE_SIZE)))
            .map(mapper::conversation);
    }

    @GetMapping("/unread-threads")
    public UnreadResponse unreadThreads() {
        return new UnreadResponse(inbox.unreadThreads());
    }

    @GetMapping("/threads/{conversationId}")
    public ConversationResponse open(@PathVariable UUID conversationId) {
        return mapper.conversation(inbox.open(conversationId));
    }

    @GetMapping("/threads/{conversationId}/messages")
    public MessagePageResponse messages(
            @PathVariable UUID conversationId, @RequestParam(required = false) Long before,
            @RequestParam(required = false) Long after, @RequestParam(defaultValue = "30") int limit) {
        return mapper.page(inbox.messages(conversationId, before, after, limit));
    }

    @PostMapping("/threads/{conversationId}/messages")
    public ResponseEntity<MessageResponse> reply(
            @PathVariable UUID conversationId, @Valid @RequestBody SendMessageRequest request) {
        var result = inbox.reply(conversationId, request.toCommand());
        return ResponseEntity.status(result.duplicate() ? HttpStatus.OK : HttpStatus.CREATED)
            .body(mapper.message(result.message()));
    }

    @PostMapping("/threads/{conversationId}/read")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void read(@PathVariable UUID conversationId, @Valid @RequestBody MarkReadRequest request) {
        inbox.markRead(conversationId, request.upToSequence());
    }

    @PostMapping("/threads/{conversationId}/images")
    @ResponseStatus(HttpStatus.CREATED)
    public ChatImageResponse upload(@PathVariable UUID conversationId, @RequestPart("file") MultipartFile file) {
        return mapper.image(inbox.uploadImage(conversationId, file));
    }

    @PostMapping("/threads/{conversationId}/voice-notes")
    @ResponseStatus(HttpStatus.CREATED)
    public ChatVoiceResponse uploadVoice(
            @PathVariable UUID conversationId, @RequestPart("file") MultipartFile file, @RequestParam long durationMs) {
        return mapper.voice(inbox.uploadVoice(conversationId, file, Duration.ofMillis(durationMs)));
    }
}
