package com.amansi.chat.application;

import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.ChatImage;
import com.amansi.chat.domain.ChatVoiceUpload;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.platformadmin.application.AuditLogService;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.Page;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Duration;
import java.util.List;
import java.util.UUID;

@Service
public class SupportInboxService {

    private static final String RESOURCE_TYPE = "CHAT_CONVERSATION";

    private final ConversationRepository conversations;
    private final ConversationAccessPolicy policy;
    private final ConversationViewAssembler assembler;
    private final MessageService messageService;
    private final ChatImageService imageService;
    private final ChatVoiceService voiceService;
    private final ChatTicketService tickets;
    private final AuditLogService auditLog;

    SupportInboxService(
            ConversationRepository conversations, ConversationAccessPolicy policy, ConversationViewAssembler assembler,
            MessageService messageService, ChatImageService imageService, ChatVoiceService voiceService,
            ChatTicketService tickets, AuditLogService auditLog) {
        this.conversations = conversations;
        this.policy = policy;
        this.assembler = assembler;
        this.messageService = messageService;
        this.imageService = imageService;
        this.voiceService = voiceService;
        this.tickets = tickets;
        this.auditLog = auditLog;
    }

    @Transactional(readOnly = true)
    @RequiresPermission(Permission.SUPPORT_READ)
    public Page<ConversationView> threads(boolean onlyUnread, int page, int size) {
        var actor = staff();
        var items = conversations.findSupportThreads(onlyUnread, size, page * size);
        return new Page<>(assembler.assemble(actor, items), page, size, conversations.countSupportThreads(onlyUnread));
    }

    @Transactional
    @RequiresPermission(Permission.SUPPORT_READ)
    public ConversationView open(UUID conversationId) {
        var actor = staff();
        var conversation = policy.requireParticipant(conversationId, actor);
        auditLog.recordAdminAction("SUPPORT_CHAT_VIEWED", RESOURCE_TYPE, conversationId.toString(), null);
        return assembler.assemble(actor, List.of(conversation)).get(0);
    }

    @RequiresPermission(Permission.SUPPORT_READ)
    public MessagePageView messages(UUID conversationId, Long before, Long after, int limit) {
        return messageService.history(staff(), conversationId, before, after, limit);
    }

    @RequiresPermission(Permission.SUPPORT_MANAGE)
    public SendResult reply(UUID conversationId, SendCommand command) {
        var result = messageService.send(staff(), conversationId, command);
        if (!result.duplicate()) {
            auditLog.recordAdminAction("SUPPORT_CHAT_REPLIED", RESOURCE_TYPE, conversationId.toString(), null);
        }
        return result;
    }

    @RequiresPermission(Permission.SUPPORT_READ)
    public void markRead(UUID conversationId, long upToSequence) {
        messageService.markRead(staff(), conversationId, upToSequence);
    }

    @RequiresPermission(Permission.SUPPORT_MANAGE)
    public ChatImage uploadImage(UUID conversationId, MultipartFile file) {
        return imageService.upload(staff(), conversationId, file);
    }

    @RequiresPermission(Permission.SUPPORT_MANAGE)
    public ChatVoiceUpload uploadVoice(UUID conversationId, MultipartFile file, Duration duration) {
        return voiceService.upload(staff(), conversationId, file, duration);
    }

    @RequiresPermission(Permission.SUPPORT_READ)
    public ChatTicket issueTicket() {
        return tickets.issue(staff(), ActorType.PLATFORM_ADMIN);
    }

    @Transactional(readOnly = true)
    @RequiresPermission(Permission.SUPPORT_READ)
    public long unreadThreads() {
        return conversations.countSupportThreads(true);
    }

    private ChatActor staff() {
        return ChatActor.support(auditLog.currentAdminId());
    }
}
