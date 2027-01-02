package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableOrderService;
import com.amansi.cartordering.application.TableOrderWindows;
import com.amansi.cartordering.application.TableVisitView;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer")
public class TableOrderController {

    private static final int MAX_PAGE_SIZE = 50;

    private final TableOrderService service;
    private final TableOrderWindows windows;

    public TableOrderController(TableOrderService service, TableOrderWindows windows) {
        this.service = service;
        this.windows = windows;
    }

    @PostMapping("/table-visits")
    @ResponseStatus(HttpStatus.CREATED)
    public TableVisitResponse orderAtTable(@Valid @RequestBody FirstTableOrderBody request) {
        return respond(service.orderAt(
            currentCustomerId(), request.tableCode(), request.partySize(), request.order().toRequest()));
    }

    @PostMapping("/table-visits/{visitId}/orders")
    @ResponseStatus(HttpStatus.CREATED)
    public TableVisitResponse addOrder(@PathVariable UUID visitId, @Valid @RequestBody TableOrderBody request) {
        return respond(service.add(currentCustomerId(), visitId, request.toRequest()));
    }

    @GetMapping("/table-visits/open")
    public List<TableVisitResponse> open() {
        return service.open(currentCustomerId()).stream().map(this::respond).toList();
    }

    @GetMapping("/table-visits")
    public Page<TableVisitResponse> list(
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.list(currentCustomerId(), PageRequest.of(page, size, MAX_PAGE_SIZE)).map(this::respond);
    }

    @GetMapping("/table-visits/{visitId}")
    public TableVisitResponse get(@PathVariable UUID visitId) {
        return respond(service.get(currentCustomerId(), visitId));
    }

    @PostMapping("/table-orders/{orderId}/cancel")
    public TableVisitResponse cancel(@PathVariable UUID orderId) {
        return respond(service.cancel(currentCustomerId(), orderId));
    }

    private TableVisitResponse respond(TableVisitView view) {
        return TableVisitResponse.from(view, windows, currentCustomerId());
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
