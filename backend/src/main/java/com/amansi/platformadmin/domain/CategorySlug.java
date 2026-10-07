package com.amansi.platformadmin.domain;

import com.amansi.platform.api.DomainException;

import java.text.Normalizer;
import java.util.Locale;

public record CategorySlug(String value) {

    public CategorySlug {
        if (value == null || value.isBlank()) {
            throw new DomainException("a category slug must not be blank");
        }
    }

    public static CategorySlug fromName(String name) {
        var withoutAccents = Normalizer.normalize(name, Normalizer.Form.NFD).replaceAll("\\p{M}", "");
        var slug = withoutAccents.toLowerCase(Locale.ROOT)
            .replace("&", " and ")
            .replaceAll("[^a-z0-9]+", "-")
            .replaceAll("^-+|-+$", "");
        if (slug.isEmpty()) {
            throw new DomainException("a category name needs at least one letter or digit");
        }
        return new CategorySlug(slug);
    }

    public CategorySlug withSuffix(int suffix) {
        return new CategorySlug(value + "-" + suffix);
    }
}
