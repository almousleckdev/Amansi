package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverApplicationReviewService;
import com.amansi.driveridentity.application.DriverApplicationReviewService.DriverApplicationDetail;
import com.amansi.driveridentity.application.DriverApplicationReviewService.DriverApplicationSummary;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/admin/drivers")
public class DriverApplicationAdminController {

    private final DriverApplicationReviewService service;

    public DriverApplicationAdminController(DriverApplicationReviewService service) {
        this.service = service;
    }

    @GetMapping
    public List<DriverApplicationSummary> list() {
        return service.list();
    }

    @GetMapping("/{driverAccountId}")
    public DriverApplicationDetail detail(@PathVariable UUID driverAccountId) {
        return service.detail(driverAccountId);
    }

    @PostMapping("/{driverAccountId}/approve")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void approve(@PathVariable UUID driverAccountId) {
        service.approve(driverAccountId);
    }

    @PostMapping("/{driverAccountId}/reject")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void reject(@PathVariable UUID driverAccountId, @Valid @RequestBody ReasonRequest request) {
        service.reject(driverAccountId, request.reason());
    }

    public record ReasonRequest(@NotBlank @Size(max = 1000) String reason) {
    }

    @PostMapping("/{driverAccountId}/suspend")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void suspend(@PathVariable UUID driverAccountId, @Valid @RequestBody ReasonRequest request) {
        service.suspend(driverAccountId, request.reason());
    }

    @PostMapping("/{driverAccountId}/reactivate")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void reactivate(@PathVariable UUID driverAccountId) {
        service.reactivate(driverAccountId);
    }

    @PostMapping("/{driverAccountId}/deactivate")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deactivate(@PathVariable UUID driverAccountId, @Valid @RequestBody ReasonRequest request) {
        service.deactivate(driverAccountId, request.reason());
    }

    @PostMapping("/{driverAccountId}/delete")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable UUID driverAccountId, @Valid @RequestBody ReasonRequest request) {
        service.delete(driverAccountId, request.reason());
    }
}
