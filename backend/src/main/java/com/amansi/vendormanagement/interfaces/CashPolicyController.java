package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.application.CashPolicyService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/vendor/cash-policy")
public class CashPolicyController {

    private final CashPolicyService service;

    public CashPolicyController(CashPolicyService service) {
        this.service = service;
    }

    @GetMapping
    public CashPolicySettings get() {
        return new CashPolicySettings(service.staffMayCollect());
    }

    @PutMapping
    public CashPolicySettings change(@Valid @RequestBody CashPolicySettings request) {
        return new CashPolicySettings(service.allowStaff(request.staffMayCollect()));
    }
}
