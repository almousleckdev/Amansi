package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.TenantId;

import java.time.Instant;

public interface CategorySuggestionRepository {
    void save(TenantId businessId, String suggestedText, Instant now);
}
