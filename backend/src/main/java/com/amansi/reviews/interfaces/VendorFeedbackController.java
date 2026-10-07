package com.amansi.reviews.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.reviews.application.PlatformFeedbackService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/vendor/feedback")
public class VendorFeedbackController {

    private final PlatformFeedbackService service;

    public VendorFeedbackController(PlatformFeedbackService service) {
        this.service = service;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void submit(@Valid @RequestBody SubmitFeedbackRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.submitAsVendor(accountId, request.kind(), request.topic(), request.rating(), request.message());
    }
}
