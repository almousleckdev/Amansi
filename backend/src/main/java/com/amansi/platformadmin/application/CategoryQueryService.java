package com.amansi.platformadmin.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.domain.Category;
import com.amansi.platformadmin.domain.CategoryHierarchy;
import com.amansi.platformadmin.domain.CategoryRepository;
import com.amansi.platformadmin.domain.CategoryTreeNode;
import com.amansi.platformadmin.domain.Permission;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@NamedInterface
@Service
@Transactional(readOnly = true)
public class CategoryQueryService {

    private final CategoryRepository repository;
    private final CategoryUsage usage;

    public CategoryQueryService(CategoryRepository repository, CategoryUsage usage) {
        this.repository = repository;
        this.usage = usage;
    }

    @RequiresPermission(Permission.CATEGORY_READ)
    public List<ManagedCategoryView> listManaged() {
        var hierarchy = hierarchy();
        var snapshot = usage.snapshot();
        return hierarchy.depthFirst().stream()
            .map(category -> new ManagedCategoryView(
                category, hierarchy.depthOf(category.id()), hierarchy.childrenOf(category.id()).size(),
                snapshot.directBusinessCount(category.id()), snapshot.totalBusinessCount(category.id(), hierarchy)))
            .toList();
    }

    public List<CategoryTreeNode> activeTree() {
        return hierarchy().activeTree();
    }

    public List<Category> activeTopLevel() {
        return hierarchy().roots().stream().filter(Category::isActive).toList();
    }

    public List<Category> activeChildrenOf(UUID parentId) {
        var hierarchy = hierarchy();
        if (!hierarchy.isPubliclyVisible(parentId)) {
            throw new ResourceNotFoundException("category not found: " + parentId);
        }
        return hierarchy.childrenOf(parentId).stream().filter(Category::isActive).toList();
    }

    public Set<UUID> activeSubtreeIdsOf(UUID categoryId) {
        var hierarchy = hierarchy();
        if (!hierarchy.isPubliclyVisible(categoryId)) {
            throw new ResourceNotFoundException("category not found: " + categoryId);
        }
        return hierarchy.subtreeIdsOf(categoryId).stream()
            .filter(hierarchy::isPubliclyVisible)
            .collect(Collectors.toSet());
    }

    public Optional<CategoryRef> findActive(UUID categoryId) {
        var hierarchy = hierarchy();
        return hierarchy.find(categoryId)
            .filter(category -> hierarchy.isPubliclyVisible(category.id()))
            .map(CategoryQueryService::refOf);
    }

    public List<CategoryRef> refsOf(Collection<UUID> categoryIds) {
        var hierarchy = hierarchy();
        return categoryIds.stream().map(hierarchy::find).flatMap(Optional::stream).map(CategoryQueryService::refOf).toList();
    }

    private CategoryHierarchy hierarchy() {
        return new CategoryHierarchy(repository.findAll());
    }

    private static CategoryRef refOf(Category category) {
        return new CategoryRef(category.id(), category.name());
    }
}
