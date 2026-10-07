package com.amansi.catalog.application;

import com.amansi.catalog.domain.OptionGroup;
import com.amansi.catalog.domain.Product;
import com.amansi.catalog.domain.ProductImage;
import com.amansi.catalog.domain.ProductRepository;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import com.amansi.platformadmin.application.ProductCategoryService;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.TenantId;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.util.List;
import java.util.Set;
import java.util.UUID;

@Service
public class ProductService {

    private static final String PRODUCT_IMAGE_DOCUMENT_TYPE = "PRODUCT_IMAGE";
    private static final Set<String> ACCEPTED_IMAGE_TYPES = Set.of("image/jpeg", "image/png", "image/webp");

    private final ProductRepository repository;
    private final ProductCategoryService productCategoryService;
    private final DocumentStorageService storageService;
    private final Clock clock;

    public ProductService(
            ProductRepository repository,
            ProductCategoryService productCategoryService,
            DocumentStorageService storageService,
            Clock clock) {
        this.repository = repository;
        this.productCategoryService = productCategoryService;
        this.storageService = storageService;
        this.clock = clock;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public Product create(TenantId businessId, UUID categoryId, String name, @Nullable String description, Money basePrice) {
        requireActiveMenuCategory(categoryId);
        var product = Product.create(businessId, categoryId, name, description, basePrice, clock.instant());
        repository.save(product);
        return product;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void rename(UUID productId, String newName) {
        var product = findOrThrow(productId);
        product.rename(newName);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void updateDescription(UUID productId, @Nullable String newDescription) {
        var product = findOrThrow(productId);
        product.updateDescription(newDescription);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void updatePrice(UUID productId, Money newPrice) {
        var product = findOrThrow(productId);
        product.updatePrice(newPrice);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void changeCategory(UUID productId, UUID newCategoryId) {
        requireActiveMenuCategory(newCategoryId);
        var product = findOrThrow(productId);
        product.changeCategory(newCategoryId);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public ProductImage addImage(UUID productId, MultipartFile file) {
        var product = findOrThrow(productId);
        if (file.isEmpty() || file.getContentType() == null || !ACCEPTED_IMAGE_TYPES.contains(file.getContentType())) {
            throw new DomainException("the product image must be a JPG, PNG or WebP file");
        }
        var image = product.addImage(storageService.upload(product.id(), PRODUCT_IMAGE_DOCUMENT_TYPE, file));
        repository.save(product);
        return image;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void removeImage(UUID productId, UUID imageId) {
        var product = findOrThrow(productId);
        product.removeImage(imageId);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void replaceOptionGroup(UUID productId, UUID optionGroupId, OptionGroup replacement) {
        var product = findOrThrow(productId);
        product.replaceOptionGroup(optionGroupId, replacement);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void activate(UUID productId) {
        var product = findOrThrow(productId);
        product.activate();
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void deactivate(UUID productId) {
        var product = findOrThrow(productId);
        product.deactivate();
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void addOptionGroup(UUID productId, OptionGroup optionGroup) {
        var product = findOrThrow(productId);
        product.addOptionGroup(optionGroup);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void removeOptionGroup(UUID productId, UUID optionGroupId) {
        var product = findOrThrow(productId);
        product.removeOptionGroup(optionGroupId);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_READ)
    public Product findById(UUID productId) {
        return findOrThrow(productId);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_READ)
    public List<Product> listByBusiness(TenantId businessId) {
        return repository.findByBusinessId(businessId);
    }

    private void requireActiveMenuCategory(UUID categoryId) {
        productCategoryService.findActive(categoryId)
            .orElseThrow(() -> new ResourceNotFoundException("active menu category not found: " + categoryId));
    }

    private Product findOrThrow(UUID productId) {
        return repository.findById(productId)
            .orElseThrow(() -> new ResourceNotFoundException("product not found: " + productId));
    }
}
