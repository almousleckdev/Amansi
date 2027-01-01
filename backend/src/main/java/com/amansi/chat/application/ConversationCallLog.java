package com.amansi.chat.application;

import com.amansi.chat.domain.CallNote;
import com.amansi.chat.domain.CallOutcome;
import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.MessageKind;
import com.amansi.platform.transaction.AfterCommit;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
@NamedInterface
public class ConversationCallLog {

    static final String FALLBACK_TEXT = "Appel vocal";

    private final ConversationNotes notes;
    private final ChatOfflinePusher pusher;
    private final AfterCommit afterCommit;

    ConversationCallLog(ConversationNotes notes, ChatOfflinePusher pusher, AfterCommit afterCommit) {
        this.notes = notes;
        this.pusher = pusher;
        this.afterCommit = afterCommit;
    }

    @Transactional
    public void append(CallLogEntry entry) {
        var caller = entry.callerSide().partyOf(entry.callerId());
        notes.add(
            entry.conversationId(), new ChatActor(caller, entry.callerId()), UUID.randomUUID(), MessageKind.CALL,
            FALLBACK_TEXT, new CallNote(entry.outcome(), entry.duration()))
            .filter(conversation -> entry.outcome() == CallOutcome.MISSED)
            .ifPresent(conversation -> afterCommit.run(() -> pusher.missedCallIfOffline(conversation, caller)));
    }
}
