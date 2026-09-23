package com.amansi.catalog.interfaces;

import com.amansi.catalog.application.MenuGroupService;
import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.sharedkernel.TenantId;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/catalog/menu-groups")
public class MenuGroupController {

    private final MenuGroupService service;

    public MenuGroupController(MenuGroupService service) {
        this.service = service;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public MenuGroupResponse create(@Valid @RequestBody CreateMenuGroupRequest request) {
        var menuGroup = service.create(currentBusinessId(), request.name(), request.displayOrder());
        return MenuGroupResponse.from(menuGroup);
    }

    @GetMapping
    public List<MenuGroupResponse> list() {
        return service.listByBusiness(currentBusinessId()).stream().map(MenuGroupResponse::from).toList();
    }

    @GetMapping("/{menuGroupId}")
    public MenuGroupResponse get(@PathVariable UUID menuGroupId) {
        return MenuGroupResponse.from(service.findById(menuGroupId));
    }

    @PutMapping("/{menuGroupId}/name")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void rename(@PathVariable UUID menuGroupId, @Valid @RequestBody RenameMenuGroupRequest request) {
        service.rename(menuGroupId, request.name());
    }

    @PutMapping("/{menuGroupId}/display-order")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void reorder(@PathVariable UUID menuGroupId, @Valid @RequestBody ReorderMenuGroupRequest request) {
        service.reorder(menuGroupId, request.displayOrder());
    }

    @PostMapping("/{menuGroupId}/products/{productId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void addProduct(@PathVariable UUID menuGroupId, @PathVariable UUID productId) {
        service.addProduct(menuGroupId, productId);
    }

    @DeleteMapping("/{menuGroupId}/products/{productId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void removeProduct(@PathVariable UUID menuGroupId, @PathVariable UUID productId) {
        service.removeProduct(menuGroupId, productId);
    }

    private TenantId currentBusinessId() {
        return TenantContext.current().orElseThrow(MissingTenantContextException::new);
    }
}
