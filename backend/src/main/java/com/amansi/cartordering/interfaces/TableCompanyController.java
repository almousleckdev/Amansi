package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableCallTransactions;
import com.amansi.cartordering.application.TableJoinTransactions;
import com.amansi.cartordering.application.TableOrderService;
import com.amansi.cartordering.application.TableOrderWindows;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/table-visits/{visitId}")
public class TableCompanyController {

    private final TableJoinTransactions people;
    private final TableCallTransactions calls;
    private final TableOrderService visits;
    private final TableOrderWindows windows;

    public TableCompanyController(
            TableJoinTransactions people, TableCallTransactions calls, TableOrderService visits, TableOrderWindows windows) {
        this.people = people;
        this.calls = calls;
        this.visits = visits;
        this.windows = windows;
    }

    @PostMapping("/join-requests/{requestId}/accept")
    public TableVisitResponse accept(@PathVariable UUID visitId, @PathVariable UUID requestId) {
        people.answer(currentCustomerId(), visitId, requestId, true);
        return current(visitId);
    }

    @PostMapping("/join-requests/{requestId}/refuse")
    public TableVisitResponse refuse(@PathVariable UUID visitId, @PathVariable UUID requestId) {
        people.answer(currentCustomerId(), visitId, requestId, false);
        return current(visitId);
    }

    @PostMapping("/leave")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void leave(@PathVariable UUID visitId) {
        people.leave(currentCustomerId(), visitId);
    }

    @PostMapping("/calls")
    public TableVisitResponse call(@PathVariable UUID visitId, @Valid @RequestBody CallWaiterRequest request) {
        calls.call(currentCustomerId(), visitId, request.reason());
        return current(visitId);
    }

    private TableVisitResponse current(UUID visitId) {
        return TableVisitResponse.from(visits.get(currentCustomerId(), visitId), windows, currentCustomerId());
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
