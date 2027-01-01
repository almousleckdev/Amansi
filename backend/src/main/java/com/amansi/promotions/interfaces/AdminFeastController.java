package com.amansi.promotions.interfaces;

import com.amansi.promotions.application.AdminFeastService;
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
@RequestMapping("/api/v1/admin/feasts")
public class AdminFeastController {

    private final AdminFeastService service;

    public AdminFeastController(AdminFeastService service) {
        this.service = service;
    }

    @GetMapping
    public List<FeastResponse> list() {
        return service.all().stream().map(FeastResponse::from).toList();
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public FeastResponse add(@Valid @RequestBody FeastRequest request) {
        return FeastResponse.from(service.add(request.name(), request.startsOn(), request.endsOn()));
    }

    @PutMapping("/{id}")
    public FeastResponse change(@PathVariable UUID id, @Valid @RequestBody FeastRequest request) {
        return FeastResponse.from(service.change(id, request.name(), request.startsOn(), request.endsOn()));
    }
}
