package com.amansi.reviews.interfaces;

import com.amansi.reviews.application.PlatformFeedbackService;
import com.amansi.reviews.domain.FeedbackAuthorType;
import com.amansi.reviews.domain.FeedbackKind;
import com.amansi.reviews.domain.FeedbackStatus;
import com.amansi.reviews.domain.FeedbackTopic;
import com.amansi.reviews.domain.PlatformFeedbackFilter;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/feedback")
public class AdminFeedbackController {

    private static final int MAX_PAGE_SIZE = 100;

    private final PlatformFeedbackService service;

    public AdminFeedbackController(PlatformFeedbackService service) {
        this.service = service;
    }

    @GetMapping
    public Page<PlatformFeedbackResponse> search(
            @RequestParam(required = false) @Nullable List<FeedbackKind> kinds,
            @RequestParam(required = false) @Nullable FeedbackAuthorType authorType,
            @RequestParam(required = false) @Nullable FeedbackStatus status,
            @RequestParam(required = false) @Nullable FeedbackTopic topic,
            @RequestParam(required = false) @Nullable Integer rating,
            @RequestParam(required = false) @Nullable String search,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate to,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        var filter = new PlatformFeedbackFilter(
            kinds == null || kinds.isEmpty() ? List.of(FeedbackKind.values()) : kinds, authorType, status, topic, rating, search,
            from == null ? null : from.atStartOfDay(ZoneOffset.UTC).toInstant(),
            to == null ? null : to.plusDays(1).atStartOfDay(ZoneOffset.UTC).toInstant());
        return service.search(filter, PageRequest.of(page, size, MAX_PAGE_SIZE)).map(PlatformFeedbackResponse::from);
    }

    @PostMapping("/{id}/close")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void close(@PathVariable UUID id, @Valid @RequestBody CloseFeedbackRequest request) {
        service.close(id, request.outcome(), request.note());
    }
}
