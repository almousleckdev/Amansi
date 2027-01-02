package com.amansi.catalog.application;

import com.amansi.catalog.domain.MenuGroup;
import com.amansi.catalog.domain.MenuGroupRepository;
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
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Service
public class ProductService {

    private static final String PRODUCT_IMAGE_DOCUMENT_TYPE = "PRODUCT_IMAGE";
    private static final Set<String> ACCEPTED_IMAGE_TYPES = Set.of("image/jpeg", "image/png", "image/webp");

    private final ProductRepository repository;
    private final MenuGroupRepository menuGroups;
    private final ProductCategoryService productCategoryService;
    private final DocumentStorageService storageService;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public ProductService(
            ProductRepository repository,
            MenuGroupRepository menuGroups,
            ProductCategoryService productCategoryService,
            DocumentStorageService storageService,
            ApplicationEventPublisher events,
            Clock clock) {
        this.repository = repository;
        this.menuGroups = menuGroups;
        this.productCategoryService = productCategoryService;
        this.storageService = storageService;
        this.events = events;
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
        var product = findForChangeOrThrow(productId);
        product.rename(newName);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void updateDescription(UUID productId, @Nullable String newDescription) {
        var product = findForChangeOrThrow(productId);
        product.updateDescription(newDescription);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void updatePrice(UUID productId, Money newPrice) {
        var product = findForChangeOrThrow(productId);
        if (product.isRaisedBy(newPrice)) {
            events.publishEvent(new DishPriceRaiseRequested(
                product.businessId().value(), productId,
                MenuGroup.idsOfThoseWith(productId, menuGroups.findByBusinessId(product.businessId()))));
        }
        product.updatePrice(newPrice, clock.instant());
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void changeCategory(UUID productId, UUID newCategoryId) {
        requireActiveMenuCategory(newCategoryId);
        var product = findForChangeOrThrow(productId);
        product.changeCategory(newCategoryId);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public ProductImage addImage(UUID productId, MultipartFile file) {
        var product = findForChangeOrThrow(productId);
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
        var product = findForChangeOrThrow(productId);
        product.removeImage(imageId);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void replaceOptionGroup(UUID productId, UUID optionGroupId, OptionGroup replacement) {
        var product = findForChangeOrThrow(productId);
        product.replaceOptionGroup(optionGroupId, replacement);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_AVAILABILITY)
    public void activate(UUID productId) {
        var product = findForChangeOrThrow(productId);
        product.activate();
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_AVAILABILITY)
    public void deactivate(UUID productId) {
        var product = findForChangeOrThrow(productId);
        events.publishEvent(new DishWithdrawalRequested(product.businessId().value(), productId));
        product.deactivate();
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void addOptionGroup(UUID productId, OptionGroup optionGroup) {
        var product = findForChangeOrThrow(productId);
        product.addOptionGroup(optionGroup);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.MENU_UPDATE)
    public void removeOptionGroup(UUID productId, UUID optionGroupId) {
        var product = findForChangeOrThrow(productId);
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

    private Product findForChangeOrThrow(UUID productId) {
        return orThrow(repository.findByIdForUpdate(productId), productId);
    }

    private Product findOrThrow(UUID productId) {
        return orThrow(repository.findById(productId), productId);
    }

    private static Product orThrow(Optional<Product> product, UUID productId) {
        return product.orElseThrow(() -> new ResourceNotFoundException("product not found: " + productId));
    }
}
