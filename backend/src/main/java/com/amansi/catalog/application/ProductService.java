package com.amansi.catalog.application;

import com.amansi.catalog.domain.OptionGroup;
import com.amansi.catalog.domain.Product;
import com.amansi.catalog.domain.ProductRepository;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.platformadmin.application.CategoryService;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.TenantId;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.UUID;

@Service
public class ProductService {

    private final ProductRepository repository;
    private final CategoryService categoryService;
    private final Clock clock;

    public ProductService(ProductRepository repository, CategoryService categoryService, Clock clock) {
        this.repository = repository;
        this.categoryService = categoryService;
        this.clock = clock;
    }

    @Transactional
    @TenantScoped
    public Product create(
            TenantId businessId, UUID categoryId, String name, @Nullable String description,
            Money basePrice, @Nullable String imageUrl) {
        requireActiveMenuCategory(categoryId);
        var product = Product.create(businessId, categoryId, name, description, basePrice, imageUrl, clock.instant());
        repository.save(product);
        return product;
    }

    @Transactional
    @TenantScoped
    public void rename(UUID productId, String newName) {
        var product = findOrThrow(productId);
        product.rename(newName);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    public void updateDescription(UUID productId, @Nullable String newDescription) {
        var product = findOrThrow(productId);
        product.updateDescription(newDescription);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    public void updatePrice(UUID productId, Money newPrice) {
        var product = findOrThrow(productId);
        product.updatePrice(newPrice);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    public void changeCategory(UUID productId, UUID newCategoryId) {
        requireActiveMenuCategory(newCategoryId);
        var product = findOrThrow(productId);
        product.changeCategory(newCategoryId);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    public void updateImageUrl(UUID productId, @Nullable String newImageUrl) {
        var product = findOrThrow(productId);
        product.updateImageUrl(newImageUrl);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    public void activate(UUID productId) {
        var product = findOrThrow(productId);
        product.activate();
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    public void deactivate(UUID productId) {
        var product = findOrThrow(productId);
        product.deactivate();
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    public void addOptionGroup(UUID productId, OptionGroup optionGroup) {
        var product = findOrThrow(productId);
        product.addOptionGroup(optionGroup);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    public void removeOptionGroup(UUID productId, UUID optionGroupId) {
        var product = findOrThrow(productId);
        product.removeOptionGroup(optionGroupId);
        repository.save(product);
    }

    @Transactional
    @TenantScoped
    public Product findById(UUID productId) {
        return findOrThrow(productId);
    }

    @Transactional
    @TenantScoped
    public List<Product> listByBusiness(TenantId businessId) {
        return repository.findByBusinessId(businessId);
    }

    private void requireActiveMenuCategory(UUID categoryId) {
        categoryService.findActiveMenuCategory(categoryId)
            .orElseThrow(() -> new ResourceNotFoundException("active menu category not found: " + categoryId));
    }

    private Product findOrThrow(UUID productId) {
        return repository.findById(productId)
            .orElseThrow(() -> new ResourceNotFoundException("product not found: " + productId));
    }
}
