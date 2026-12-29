package com.amansi.notifications.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.notifications.application.AccountNotificationService;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/notifications")
public class CustomerNotificationController {

    private static final int MAX_PAGE_SIZE = 50;

    private final AccountNotificationService service;

    public CustomerNotificationController(AccountNotificationService service) {
        this.service = service;
    }

    @GetMapping
    public Page<NotificationResponse> list(
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.pageOf(currentCustomerId(), PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(NotificationResponse::from);
    }

    @GetMapping("/unread-count")
    public UnreadCountResponse unreadCount() {
        return new UnreadCountResponse(service.unreadCountOf(currentCustomerId()));
    }

    @PostMapping("/read-all")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void readAll() {
        service.markAllRead(currentCustomerId());
    }

    @PostMapping("/{notificationId}/read")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void read(@PathVariable UUID notificationId) {
        service.markRead(currentCustomerId(), notificationId);
    }

    @DeleteMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void clear() {
        service.clear(currentCustomerId());
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
