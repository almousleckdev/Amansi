package com.amansi.storefront.interfaces;

import com.amansi.storefront.application.StorefrontTableService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class StorefrontTableController {

    private final StorefrontTableService tables;

    public StorefrontTableController(StorefrontTableService tables) {
        this.tables = tables;
    }

    @GetMapping("/api/v1/customer/storefront/tables/{code}")
    public StorefrontTableResponse table(@PathVariable String code) {
        return StorefrontTableResponse.from(tables.of(code));
    }
}
