package com.amansi.platformadmin.application;

import org.springframework.modulith.NamedInterface;

import java.util.List;

@NamedInterface
public interface CategoryUsageReader {
    List<BusinessCategoryLink> businessLinks();
}
