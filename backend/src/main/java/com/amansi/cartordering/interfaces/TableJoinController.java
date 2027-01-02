package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableJoinService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer")
public class TableJoinController {

    private final TableJoinService service;

    public TableJoinController(TableJoinService service) {
        this.service = service;
    }

    @GetMapping("/tables/{code}/seat")
    public TableSeatResponse seat(@PathVariable String code) {
        return TableSeatResponse.from(service.seatAt(currentCustomerId(), code));
    }

    @PostMapping("/tables/{code}/join-requests")
    @ResponseStatus(HttpStatus.CREATED)
    public TableJoinRequestResponse ask(@PathVariable String code) {
        return TableJoinRequestResponse.from(service.ask(currentCustomerId(), code));
    }

    @GetMapping("/table-join-requests/{requestId}")
    public TableJoinRequestResponse request(@PathVariable UUID requestId) {
        return TableJoinRequestResponse.from(service.request(currentCustomerId(), requestId));
    }

    @PostMapping("/table-join-requests/{requestId}/cancel")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void withdraw(@PathVariable UUID requestId) {
        service.withdraw(currentCustomerId(), requestId);
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
