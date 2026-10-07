package com.amansi.platformadmin.domain;

import com.amansi.platform.api.DomainException;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class CategorySlugTests {

    @Test
    void aSlugIsTheLowercaseHyphenatedName() {
        assertThat(CategorySlug.fromName("Fast Food").value()).isEqualTo("fast-food");
    }

    @Test
    void anAmpersandReadsAsAnd() {
        assertThat(CategorySlug.fromName("Coffee & Tea").value()).isEqualTo("coffee-and-tea");
    }

    @Test
    void accentsAreStripped() {
        assertThat(CategorySlug.fromName("Café de Bamako").value()).isEqualTo("cafe-de-bamako");
    }

    @Test
    void repeatedAndEdgeSeparatorsCollapse() {
        assertThat(CategorySlug.fromName("  --Meat   &&  Fish!! ").value()).isEqualTo("meat-and-and-fish");
    }

    @Test
    void aNameWithNoLettersOrDigitsCannotBecomeASlug() {
        assertThatThrownBy(() -> CategorySlug.fromName("!!!")).isInstanceOf(DomainException.class);
    }

    @Test
    void aSuffixDisambiguatesACollision() {
        assertThat(CategorySlug.fromName("Pizza").withSuffix(2).value()).isEqualTo("pizza-2");
    }
}
