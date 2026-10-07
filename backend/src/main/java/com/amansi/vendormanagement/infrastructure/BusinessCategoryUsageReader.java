package com.amansi.vendormanagement.infrastructure;

import com.amansi.platformadmin.application.BusinessCategoryLink;
import com.amansi.platformadmin.application.CategoryUsageReader;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.UUID;

@Component
class BusinessCategoryUsageReader implements CategoryUsageReader {

    private final JdbcTemplate adminJdbcTemplate;

    BusinessCategoryUsageReader(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbcTemplate) {
        this.adminJdbcTemplate = adminJdbcTemplate;
    }

    @Override
    public List<BusinessCategoryLink> businessLinks() {
        return adminJdbcTemplate.query(
            "select business_id, category_id from vendormanagement.business_category",
            (rs, rowNum) -> new BusinessCategoryLink((UUID) rs.getObject("business_id"), (UUID) rs.getObject("category_id")));
    }
}
