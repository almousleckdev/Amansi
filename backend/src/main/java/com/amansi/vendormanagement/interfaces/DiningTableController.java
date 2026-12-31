package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.application.DiningTableService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/locations/{locationId}/tables")
public class DiningTableController {

    private final DiningTableService service;

    public DiningTableController(DiningTableService service) {
        this.service = service;
    }

    @GetMapping
    public List<DiningTableResponse> list(@PathVariable UUID locationId) {
        return service.list(locationId).stream().map(DiningTableResponse::from).toList();
    }

    @PostMapping("/start")
    @ResponseStatus(HttpStatus.CREATED)
    public List<DiningTableResponse> start(@PathVariable UUID locationId, @Valid @RequestBody StartTablesRequest request) {
        return service.start(locationId, request.toFirstTables()).stream().map(DiningTableResponse::from).toList();
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public DiningTableResponse add(@PathVariable UUID locationId, @Valid @RequestBody SaveDiningTableRequest request) {
        return DiningTableResponse.from(service.add(locationId, request.number(), request.seats(), request.area()));
    }

    @PutMapping("/{tableId}")
    public DiningTableResponse change(
            @PathVariable UUID locationId, @PathVariable UUID tableId, @Valid @RequestBody SaveDiningTableRequest request) {
        return DiningTableResponse.from(
            service.change(locationId, tableId, request.number(), request.seats(), request.area()));
    }

    @PostMapping("/{tableId}/switch-on")
    public DiningTableResponse switchOn(@PathVariable UUID locationId, @PathVariable UUID tableId) {
        return DiningTableResponse.from(service.switchOn(locationId, tableId));
    }

    @PostMapping("/{tableId}/switch-off")
    public DiningTableResponse switchOff(@PathVariable UUID locationId, @PathVariable UUID tableId) {
        return DiningTableResponse.from(service.switchOff(locationId, tableId));
    }
}
