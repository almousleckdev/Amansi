package com.amansi.catalog.application;

import com.amansi.catalog.domain.MenuGroup;
import com.amansi.catalog.domain.MenuGroupRepository;
import com.amansi.catalog.domain.ProductRepository;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import com.amansi.sharedkernel.TenantId;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.UUID;

@Service
public class MenuGroupService {

    private final MenuGroupRepository repository;
    private final ProductRepository productRepository;
    private final Clock clock;

    public MenuGroupService(MenuGroupRepository repository, ProductRepository productRepository, Clock clock) {
        this.repository = repository;
        this.productRepository = productRepository;
        this.clock = clock;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public MenuGroup create(TenantId businessId, String name, int displayOrder) {
        var menuGroup = MenuGroup.create(businessId, name, displayOrder, clock.instant());
        repository.save(menuGroup);
        return menuGroup;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void rename(UUID menuGroupId, String newName) {
        var menuGroup = findOrThrow(menuGroupId);
        menuGroup.rename(newName);
        repository.save(menuGroup);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void reorder(UUID menuGroupId, int newDisplayOrder) {
        var menuGroup = findOrThrow(menuGroupId);
        menuGroup.reorder(newDisplayOrder);
        repository.save(menuGroup);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void addProduct(UUID menuGroupId, UUID productId) {
        var menuGroup = findOrThrow(menuGroupId);
        var product = productRepository.findById(productId)
            .orElseThrow(() -> new ResourceNotFoundException("product not found: " + productId));
        if (!product.businessId().equals(menuGroup.businessId())) {
            throw new DomainException("product " + productId + " does not belong to the same business as menu group " + menuGroupId);
        }
        menuGroup.addProduct(productId);
        repository.save(menuGroup);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void removeProduct(UUID menuGroupId, UUID productId) {
        var menuGroup = findOrThrow(menuGroupId);
        menuGroup.removeProduct(productId);
        repository.save(menuGroup);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_READ)
    public MenuGroup findById(UUID menuGroupId) {
        return findOrThrow(menuGroupId);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_READ)
    public List<MenuGroup> listByBusiness(TenantId businessId) {
        return repository.findByBusinessId(businessId);
    }

    private MenuGroup findOrThrow(UUID menuGroupId) {
        return repository.findById(menuGroupId)
            .orElseThrow(() -> new ResourceNotFoundException("menu group not found: " + menuGroupId));
    }
}
