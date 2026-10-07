package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.VendorDeliveryService;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/vendor/deliveries")
public class VendorDeliveryController {

    private static final int MAX_PAGE_SIZE = 50;

    private final VendorDeliveryService service;

    public VendorDeliveryController(VendorDeliveryService service) {
        this.service = service;
    }

    @GetMapping
    public Page<VendorDeliveryResponse> list(
            @RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return service.list(PageRequest.of(page, size, MAX_PAGE_SIZE)).map(VendorDeliveryResponse::from);
    }
}
