package com.amansi.regulars.interfaces;

import com.amansi.regulars.application.RestaurantCustomerService;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/customers")
public class RestaurantCustomerController {

    private static final int MAX_PAGE_SIZE = 50;

    private final RestaurantCustomerService customers;

    RestaurantCustomerController(RestaurantCustomerService customers) {
        this.customers = customers;
    }

    @GetMapping
    public Page<RestaurantCustomerResponse> list(
            @RequestParam(defaultValue = "true") boolean regularsOnly, @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return customers.list(regularsOnly, PageRequest.of(page, size, MAX_PAGE_SIZE))
            .map(RestaurantCustomerResponse::from);
    }

    @GetMapping("/{customerId}")
    public RestaurantCustomerDetailResponse get(@PathVariable UUID customerId) {
        return RestaurantCustomerDetailResponse.from(customers.get(customerId));
    }
}
