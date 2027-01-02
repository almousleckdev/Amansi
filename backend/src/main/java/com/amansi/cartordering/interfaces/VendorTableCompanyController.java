package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.TableOrderWindows;
import com.amansi.cartordering.application.VendorTableCompanyService;
import com.amansi.cartordering.application.VendorTableService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/table-visits/{visitId}")
public class VendorTableCompanyController {

    private final VendorTableCompanyService company;
    private final VendorTableService visits;
    private final TableOrderWindows windows;

    public VendorTableCompanyController(
            VendorTableCompanyService company, VendorTableService visits, TableOrderWindows windows) {
        this.company = company;
        this.visits = visits;
        this.windows = windows;
    }

    @PostMapping("/join-requests/{requestId}/accept")
    public VendorTableVisitResponse accept(@PathVariable UUID visitId, @PathVariable UUID requestId) {
        company.answerRequest(currentStaff(), visitId, requestId, true);
        return current(visitId);
    }

    @PostMapping("/join-requests/{requestId}/refuse")
    public VendorTableVisitResponse refuse(@PathVariable UUID visitId, @PathVariable UUID requestId) {
        company.answerRequest(currentStaff(), visitId, requestId, false);
        return current(visitId);
    }

    @PostMapping("/people/{personId}/remove")
    public VendorTableVisitResponse remove(@PathVariable UUID visitId, @PathVariable UUID personId) {
        company.remove(visitId, personId);
        return current(visitId);
    }

    @PostMapping("/calls/{callId}/answer")
    public VendorTableVisitResponse answerCall(@PathVariable UUID visitId, @PathVariable UUID callId) {
        company.answerCall(currentStaff(), visitId, callId);
        return current(visitId);
    }

    private VendorTableVisitResponse current(UUID visitId) {
        return VendorTableVisitResponse.from(visits.get(visitId), windows);
    }

    private static UUID currentStaff() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }
}
