package com.amansi.catalog.infrastructure;

import com.amansi.catalog.domain.Option;
import com.amansi.catalog.domain.OptionGroup;
import com.amansi.catalog.domain.Product;
import com.amansi.catalog.domain.ProductImage;
import com.amansi.catalog.domain.ProductRepository;
import com.amansi.catalog.domain.ProductStatus;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.TenantId;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class ProductRepositoryImpl implements ProductRepository {

    private final ProductJpaRepository jpaRepository;

    ProductRepositoryImpl(ProductJpaRepository jpaRepository) {
        this.jpaRepository = jpaRepository;
    }

    @Override
    public Optional<Product> findById(UUID id) {
        return jpaRepository.findById(id).map(this::toDomain);
    }

    @Override
    public Optional<Product> findByIdForUpdate(UUID id) {
        return jpaRepository.findByIdForUpdate(id).map(this::toDomain);
    }

    @Override
    public List<Product> findByBusinessId(TenantId businessId) {
        return jpaRepository.findByBusinessId(businessId.value()).stream().map(this::toDomain).toList();
    }

    @Override
    public void save(Product product) {
        var existingOpt = jpaRepository.findById(product.id());
        ProductJpaEntity entity;
        if (existingOpt.isPresent()) {
            entity = existingOpt.get();
            entity.setCategoryId(product.categoryId());
            entity.setName(product.name());
            entity.setDescription(product.description());
            entity.setBasePriceMinorUnits(product.basePrice().amountMinorUnits());
            entity.setBasePriceCurrency(product.basePrice().currency().name());
            entity.setPriceRaisedAt(product.priceRaisedAt());
            entity.setStatus(product.status().name());
            entity.clearOptionGroups();
            entity.clearImages();
        } else {
            entity = new ProductJpaEntity(
                product.id(), product.businessId().value(), product.categoryId(), product.name(),
                product.description(), product.basePrice().amountMinorUnits(), product.basePrice().currency().name(),
                product.status().name(), product.createdAt());
        }
        var images = product.images();
        for (int position = 0; position < images.size(); position++) {
            var image = images.get(position);
            entity.addImage(new ProductImageJpaEntity(image.id(), product.businessId().value(), image.url(), position));
        }
        for (var optionGroup : product.optionGroups()) {
            entity.addOptionGroup(toEntity(optionGroup, product.businessId().value()));
        }
        jpaRepository.save(entity);
    }

    private OptionGroupJpaEntity toEntity(OptionGroup optionGroup, UUID businessId) {
        var entity = new OptionGroupJpaEntity(
            optionGroup.id(), businessId, optionGroup.name(), optionGroup.required(),
            optionGroup.minSelections(), optionGroup.maxSelections(), optionGroup.displayOrder());
        for (var option : optionGroup.options()) {
            entity.addOption(toEntity(option, businessId));
        }
        return entity;
    }

    private OptionJpaEntity toEntity(Option option, UUID businessId) {
        return new OptionJpaEntity(
            option.id(), businessId, option.name(), option.priceDelta().amountMinorUnits(),
            option.priceDelta().currency().name(), option.displayOrder());
    }

    private Product toDomain(ProductJpaEntity entity) {
        var optionGroups = entity.getOptionGroups().stream().map(this::toDomain).toList();
        return Product.reconstitute(
            entity.getId(), TenantId.of(entity.getBusinessId()), entity.getCategoryId(), entity.getName(),
            entity.getDescription(),
            Money.of(entity.getBasePriceMinorUnits(), CurrencyCode.valueOf(entity.getBasePriceCurrency())),
            ProductStatus.valueOf(entity.getStatus()),
            entity.getImages().stream().map(image -> new ProductImage(image.getId(), image.getUrl())).toList(),
            optionGroups, entity.getCreatedAt(), entity.getPriceRaisedAt());
    }

    private OptionGroup toDomain(OptionGroupJpaEntity entity) {
        var options = entity.getOptions().stream().map(this::toDomain).toList();
        return OptionGroup.reconstitute(
            entity.getId(), entity.getName(), entity.isRequired(), entity.getMinSelections(),
            entity.getMaxSelections(), entity.getDisplayOrder(), options);
    }

    private Option toDomain(OptionJpaEntity entity) {
        return Option.reconstitute(
            entity.getId(), entity.getName(),
            Money.of(entity.getPriceDeltaMinorUnits(), CurrencyCode.valueOf(entity.getPriceDeltaCurrency())),
            entity.getDisplayOrder());
    }
}
