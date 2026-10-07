package com.amansi.reviews.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.reviews.application.ReviewImageUploadService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/v1/customer/review-images")
public class ReviewImageController {

    private final ReviewImageUploadService uploads;

    public ReviewImageController(ReviewImageUploadService uploads) {
        this.uploads = uploads;
    }

    @PostMapping(consumes = "multipart/form-data")
    @ResponseStatus(HttpStatus.CREATED)
    public ReviewImageResponse upload(@RequestParam("file") MultipartFile file) {
        var customerId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return new ReviewImageResponse(uploads.upload(customerId, file));
    }
}
