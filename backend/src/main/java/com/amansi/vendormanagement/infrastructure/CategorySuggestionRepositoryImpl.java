package com.amansi.vendormanagement.infrastructure;

import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.CategorySuggestionRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

@Repository
class CategorySuggestionRepositoryImpl implements CategorySuggestionRepository {

    private final JdbcTemplate adminJdbcTemplate;

    CategorySuggestionRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbcTemplate) {
        this.adminJdbcTemplate = adminJdbcTemplate;
    }

    @Override
    public void save(TenantId businessId, String suggestedText, Instant now) {
        adminJdbcTemplate.update(
            "insert into vendormanagement.category_suggestion (id, business_id, suggested_text, created_at) values (?, ?, ?, ?)",
            UUID.randomUUID(), businessId.value(), suggestedText, Timestamp.from(now));
    }
}
