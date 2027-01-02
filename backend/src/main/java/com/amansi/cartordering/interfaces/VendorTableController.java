package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableOrderWindows;
import com.amansi.cartordering.application.VendorTableService;
import com.amansi.cartordering.application.VendorTableVisit;
import com.amansi.cartordering.domain.TableVisitOutcome;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.ReasonRequest;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import jakarta.validation.Valid;
import org.jspecify.annotations.Nullable;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor")
public class VendorTableController {

    private static final int MAX_PAGE_SIZE = 50;

    private final VendorTableService service;
    private final TableOrderWindows windows;

    public VendorTableController(VendorTableService service, TableOrderWindows windows) {
        this.service = service;
        this.windows = windows;
    }

    @GetMapping("/table-orders")
    public List<VendorTableOrderResponse> inProgress() {
        return service.inProgress().stream().map(order -> VendorTableOrderResponse.from(order, windows)).toList();
    }

    @PostMapping("/table-orders/{orderId}/accept")
    public VendorTableVisitResponse accept(@PathVariable UUID orderId) {
        return respond(service.accept(orderId));
    }

    @PostMapping("/table-orders/{orderId}/reject")
    public VendorTableVisitResponse reject(@PathVariable UUID orderId, @Valid @RequestBody ReasonRequest request) {
        return respond(service.reject(orderId, request.reason()));
    }

    @PostMapping("/table-orders/{orderId}/prepare")
    public VendorTableVisitResponse prepare(@PathVariable UUID orderId) {
        return respond(service.startPreparing(orderId));
    }

    @PostMapping("/table-orders/{orderId}/serve")
    public VendorTableVisitResponse serve(@PathVariable UUID orderId) {
        return respond(service.serve(orderId));
    }

    @PostMapping("/table-orders/{orderId}/cancel")
    public VendorTableVisitResponse cancel(@PathVariable UUID orderId, @Valid @RequestBody ReasonRequest request) {
        return respond(service.cancel(orderId, request.reason()));
    }

    @GetMapping("/locations/{locationId}/table-visits")
    public List<VendorTableVisitResponse> openAt(@PathVariable UUID locationId) {
        return service.openAt(locationId).stream().map(this::respond).toList();
    }

    @GetMapping("/table-visits/closed")
    public Page<VendorTableVisitResponse> closed(
            @RequestParam(required = false) @Nullable TableVisitOutcome outcome,
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.closed(outcome, PageRequest.of(page, size, MAX_PAGE_SIZE)).map(this::respond);
    }

    @GetMapping("/table-visits/{visitId}")
    public VendorTableVisitResponse get(@PathVariable UUID visitId) {
        return respond(service.get(visitId));
    }

    @PostMapping("/table-visits/{visitId}/free")
    public VendorTableVisitResponse free(@PathVariable UUID visitId) {
        return respond(service.free(currentStaff(), visitId));
    }

    @PostMapping("/table-visits/{visitId}/gifts/{giftId}/give")
    public VendorTableVisitResponse give(@PathVariable UUID visitId, @PathVariable UUID giftId) {
        return respond(service.give(currentStaff(), visitId, giftId));
    }

    @PostMapping("/table-visits/{visitId}/left-unpaid")
    public VendorTableVisitResponse leftUnpaid(@PathVariable UUID visitId, @Valid @RequestBody ReasonRequest request) {
        return respond(service.closeUnpaid(currentStaff(), visitId, request.reason()));
    }

    private VendorTableVisitResponse respond(VendorTableVisit visit) {
        return VendorTableVisitResponse.from(visit, windows);
    }

    private static UUID currentStaff() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
