package com.amansi.reviews.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public interface PlatformFeedbackRepository {

    void insert(PlatformFeedback feedback);

    Page<PlatformFeedbackView> search(PlatformFeedbackFilter filter, PageRequest pageRequest);

    boolean close(UUID id, FeedbackStatus outcome, UUID adminId, @Nullable String note, Instant now);
}
