package com.amansi.platformadmin.domain;

import java.util.List;

public record CategoryTreeNode(Category category, List<CategoryTreeNode> children) {
}
