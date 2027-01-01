package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.application.DiningTableService;
import com.amansi.vendormanagement.domain.DiningTable;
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
    private final TableCardLinks links;

    public DiningTableController(DiningTableService service, TableCardLinks links) {
        this.service = service;
        this.links = links;
    }

    @GetMapping
    public List<DiningTableResponse> list(@PathVariable UUID locationId) {
        return described(service.list(locationId));
    }

    @PostMapping("/start")
    @ResponseStatus(HttpStatus.CREATED)
    public List<DiningTableResponse> start(@PathVariable UUID locationId, @Valid @RequestBody StartTablesRequest request) {
        return described(service.start(locationId, request.toFirstTables()));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public DiningTableResponse add(@PathVariable UUID locationId, @Valid @RequestBody SaveDiningTableRequest request) {
        return described(service.add(locationId, request.number(), request.seats(), request.area()));
    }

    @PostMapping("/range")
    @ResponseStatus(HttpStatus.CREATED)
    public List<DiningTableResponse> addRange(
            @PathVariable UUID locationId, @Valid @RequestBody AddTableRangeRequest request) {
        return described(service.addRange(locationId, request.toRange()));
    }

    @PostMapping("/{tableId}/replace-code")
    public DiningTableResponse replaceCode(@PathVariable UUID locationId, @PathVariable UUID tableId) {
        return described(service.replaceCode(locationId, tableId));
    }

    @PutMapping("/{tableId}")
    public DiningTableResponse change(
            @PathVariable UUID locationId, @PathVariable UUID tableId, @Valid @RequestBody SaveDiningTableRequest request) {
        return described(
            service.change(locationId, tableId, request.number(), request.seats(), request.area()));
    }

    @PostMapping("/{tableId}/switch-on")
    public DiningTableResponse switchOn(@PathVariable UUID locationId, @PathVariable UUID tableId) {
        return described(service.switchOn(locationId, tableId));
    }

    @PostMapping("/{tableId}/switch-off")
    public DiningTableResponse switchOff(@PathVariable UUID locationId, @PathVariable UUID tableId) {
        return described(service.switchOff(locationId, tableId));
    }

    private List<DiningTableResponse> described(List<DiningTable> tables) {
        return tables.stream().map(this::described).toList();
    }

    private DiningTableResponse described(DiningTable table) {
        return DiningTableResponse.from(table, links);
    }
}
