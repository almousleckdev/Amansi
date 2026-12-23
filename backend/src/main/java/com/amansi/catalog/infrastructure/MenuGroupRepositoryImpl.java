package com.amansi.catalog.infrastructure;

import com.amansi.catalog.domain.MenuGroup;
import com.amansi.catalog.domain.MenuGroupRepository;
import com.amansi.sharedkernel.TenantId;
import org.springframework.stereotype.Repository;

import java.util.LinkedHashSet;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

@Repository
class MenuGroupRepositoryImpl implements MenuGroupRepository {

    private final MenuGroupJpaRepository jpaRepository;

    MenuGroupRepositoryImpl(MenuGroupJpaRepository jpaRepository) {
        this.jpaRepository = jpaRepository;
    }

    @Override
    public Optional<MenuGroup> findById(UUID id) {
        return jpaRepository.findById(id).map(this::toDomain);
    }

    @Override
    public List<MenuGroup> findByBusinessId(TenantId businessId) {
        return jpaRepository.findByBusinessId(businessId.value()).stream().map(this::toDomain).toList();
    }

    @Override
    public void save(MenuGroup menuGroup) {
        var existingOpt = jpaRepository.findById(menuGroup.id());
        MenuGroupJpaEntity entity;
        if (existingOpt.isPresent()) {
            entity = existingOpt.get();
            entity.setName(menuGroup.name());
            entity.setDisplayOrder(menuGroup.displayOrder());
            entity.retainProductsWithIds(menuGroup.productIds());
        } else {
            entity = new MenuGroupJpaEntity(
                menuGroup.id(), menuGroup.businessId().value(), menuGroup.name(), menuGroup.displayOrder(),
                menuGroup.createdAt());
        }
        var persistedProductIds = entity.productIds();
        for (var productId : menuGroup.productIds()) {
            if (!persistedProductIds.contains(productId)) {
                entity.addProduct(new MenuGroupProductJpaEntity(UUID.randomUUID(), menuGroup.businessId().value(), productId));
            }
        }
        jpaRepository.save(entity);
    }

    private MenuGroup toDomain(MenuGroupJpaEntity entity) {
        var productIds = entity.getProducts().stream().map(MenuGroupProductJpaEntity::getProductId)
            .collect(Collectors.toCollection(LinkedHashSet::new));
        return MenuGroup.reconstitute(
            entity.getId(), TenantId.of(entity.getBusinessId()), entity.getName(), entity.getDisplayOrder(),
            productIds, entity.getCreatedAt());
    }
}
