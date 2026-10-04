package com.amansi.addressesgeo.interfaces;

import com.amansi.addressesgeo.application.AddressService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.GeoPoint;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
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
@RequestMapping("/api/v1/customer/addresses")
public class AddressController {

    private final AddressService service;

    public AddressController(AddressService service) {
        this.service = service;
    }

    @GetMapping
    public List<AddressResponse> list() {
        return service.list(currentCustomerId()).stream().map(AddressResponse::from).toList();
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public AddressResponse create(@Valid @RequestBody SaveAddressRequest request) {
        return AddressResponse.from(service.create(
            currentCustomerId(), request.label(), pinOf(request), request.landmark(), request.deliveryNote(),
            request.recipientName(), request.recipientPhone(), request.recipientGender(), request.street(),
            request.neighborhood(),
            request.city(), request.buildingDetails()));
    }

    @GetMapping("/{addressId}")
    public AddressResponse get(@PathVariable UUID addressId) {
        return AddressResponse.from(service.get(currentCustomerId(), addressId));
    }

    @PutMapping("/{addressId}")
    public AddressResponse update(@PathVariable UUID addressId, @Valid @RequestBody SaveAddressRequest request) {
        return AddressResponse.from(service.update(
            currentCustomerId(), addressId, request.label(), pinOf(request), request.landmark(), request.deliveryNote(),
            request.recipientName(), request.recipientPhone(), request.recipientGender(), request.street(),
            request.neighborhood(),
            request.city(), request.buildingDetails()));
    }

    @PostMapping("/{addressId}/default")
    public AddressResponse makeDefault(@PathVariable UUID addressId) {
        return AddressResponse.from(service.makeDefault(currentCustomerId(), addressId));
    }

    @DeleteMapping("/{addressId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable UUID addressId) {
        service.delete(currentCustomerId(), addressId);
    }

    private static UUID currentCustomerId() {
        return AuthenticatedActorContext.current().orElseThrow().accountId();
    }

    private static GeoPoint pinOf(SaveAddressRequest request) {
        return GeoPoint.of(request.latitude(), request.longitude());
    }
}
