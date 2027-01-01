package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.application.TableOrderingSettingsService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/locations/{locationId}/table-ordering")
public class TableOrderingSettingsController {

    private final TableOrderingSettingsService service;

    public TableOrderingSettingsController(TableOrderingSettingsService service) {
        this.service = service;
    }

    @GetMapping
    public TableOrderingSettings get(@PathVariable UUID locationId) {
        return new TableOrderingSettings(service.isEnabled(locationId));
    }

    @PutMapping
    public TableOrderingSettings change(
            @PathVariable UUID locationId, @Valid @RequestBody TableOrderingSettings request) {
        return new TableOrderingSettings(service.change(locationId, request.enabled()));
    }
}
