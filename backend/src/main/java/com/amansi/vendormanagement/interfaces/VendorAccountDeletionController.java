package com.amansi.vendormanagement.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.vendormanagement.application.VendorAccountDeletionService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/vendor")
public class VendorAccountDeletionController {

    private final VendorAccountDeletionService service;

    public VendorAccountDeletionController(VendorAccountDeletionService service) {
        this.service = service;
    }

    @PostMapping("/staff/me/delete")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@RequestBody VendorAccountDeletionRequest request) {
        var staffAccountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.deleteOwnAccount(staffAccountId, request.password());
    }

    @PostMapping("/auth/account/delete")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteUnregistered(@RequestBody VendorAccountDeletionRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.deleteUnregisteredAccount(accountId, request.password());
    }
}
