package com.amansi.platformadmin.domain;

import com.amansi.platform.api.DomainException;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public class CategoryHierarchy {

    private static final Comparator<Category> SIBLING_ORDER =
        Comparator.comparingInt(Category::displayOrder).thenComparing(Category::name, String.CASE_INSENSITIVE_ORDER);

    private final Map<UUID, Category> byId = new HashMap<>();
    private final Map<UUID, List<Category>> childrenByParent = new HashMap<>();
    private final List<Category> roots = new ArrayList<>();

    public CategoryHierarchy(List<Category> categories) {
        categories.forEach(category -> byId.put(category.id(), category));
        for (Category category : categories) {
            var parentId = category.parentId();
            if (parentId == null || !byId.containsKey(parentId)) {
                roots.add(category);
            } else {
                childrenByParent.computeIfAbsent(parentId, key -> new ArrayList<>()).add(category);
            }
        }
        roots.sort(SIBLING_ORDER);
        childrenByParent.values().forEach(children -> children.sort(SIBLING_ORDER));
    }

    public Optional<Category> find(UUID categoryId) {
        return Optional.ofNullable(byId.get(categoryId));
    }

    public List<Category> roots() {
        return List.copyOf(roots);
    }

    public List<Category> depthFirst() {
        var ordered = new ArrayList<Category>();
        roots.forEach(root -> appendSubtree(root, ordered));
        return ordered;
    }

    public List<Category> childrenOf(UUID parentId) {
        return List.copyOf(childrenByParent.getOrDefault(parentId, List.of()));
    }

    public boolean hasChildren(UUID categoryId) {
        return !childrenByParent.getOrDefault(categoryId, List.of()).isEmpty();
    }

    public Set<UUID> descendantIdsOf(UUID categoryId) {
        var descendants = new LinkedHashSet<UUID>();
        collectDescendants(categoryId, descendants);
        return descendants;
    }

    public Set<UUID> subtreeIdsOf(UUID categoryId) {
        var subtree = new LinkedHashSet<UUID>();
        subtree.add(categoryId);
        collectDescendants(categoryId, subtree);
        return subtree;
    }

    public int depthOf(UUID categoryId) {
        int depth = 0;
        var current = byId.get(categoryId);
        while (current != null && current.parentId() != null && byId.containsKey(current.parentId())) {
            current = byId.get(current.parentId());
            depth++;
        }
        return depth;
    }

    public void requireCanHaveChild(UUID parentId) {
        var parent = byId.get(parentId);
        if (parent == null) {
            throw new DomainException("the parent category does not exist");
        }
        if (!parent.isActive()) {
            throw new DomainException("a category cannot be created under the deprecated category \"" + parent.name() + "\"");
        }
    }

    public void requireCanMove(UUID categoryId, UUID newParentId) {
        if (categoryId.equals(newParentId)) {
            throw new DomainException("a category cannot be its own parent");
        }
        if (descendantIdsOf(categoryId).contains(newParentId)) {
            throw new DomainException("a category cannot be moved under one of its own subcategories");
        }
        requireCanHaveChild(newParentId);
    }

    public void requireCanReactivate(UUID categoryId) {
        var category = byId.get(categoryId);
        var parentId = category == null ? null : category.parentId();
        var parent = parentId == null ? null : byId.get(parentId);
        if (parent != null && !parent.isActive()) {
            throw new DomainException("reactivate \"" + parent.name() + "\" first, because this category sits under it");
        }
    }

    public List<Category> deprecateSubtree(UUID categoryId, Instant now) {
        var changed = new ArrayList<Category>();
        for (UUID id : subtreeIdsOf(categoryId)) {
            var category = byId.get(id);
            if (category.isActive()) {
                category.deprecate(now);
                changed.add(category);
            }
        }
        return changed;
    }

    public boolean isPubliclyVisible(UUID categoryId) {
        var current = byId.get(categoryId);
        var seen = new HashSet<UUID>();
        while (current != null) {
            if (!current.isActive() || !seen.add(current.id())) {
                return false;
            }
            current = current.parentId() == null ? null : byId.get(current.parentId());
        }
        return byId.containsKey(categoryId);
    }

    public List<CategoryTreeNode> activeTree() {
        return roots.stream().filter(Category::isActive).map(this::activeNodeOf).toList();
    }

    public List<Category> reorderChildren(@Nullable UUID parentId, List<UUID> orderedIds, Instant now) {
        var siblings = parentId == null ? roots : childrenByParent.getOrDefault(parentId, List.of());
        var siblingIds = new HashSet<UUID>();
        siblings.forEach(sibling -> siblingIds.add(sibling.id()));
        if (orderedIds.size() != siblingIds.size() || !siblingIds.equals(new HashSet<>(orderedIds))) {
            throw new DomainException("the new order must list every sibling category exactly once");
        }
        var changed = new ArrayList<Category>();
        int position = 1;
        for (UUID id : orderedIds) {
            var category = byId.get(id);
            if (category.displayOrder() != position) {
                category.reorder(position, now);
                changed.add(category);
            }
            position++;
        }
        return changed;
    }

    private void appendSubtree(Category category, List<Category> into) {
        into.add(category);
        childrenOf(category.id()).forEach(child -> appendSubtree(child, into));
    }

    private CategoryTreeNode activeNodeOf(Category category) {
        var children = childrenOf(category.id()).stream().filter(Category::isActive).map(this::activeNodeOf).toList();
        return new CategoryTreeNode(category, children);
    }

    private void collectDescendants(UUID categoryId, Set<UUID> into) {
        for (Category child : childrenByParent.getOrDefault(categoryId, List.of())) {
            if (into.add(child.id())) {
                collectDescendants(child.id(), into);
            }
        }
    }
}
