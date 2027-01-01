package com.amansi.catalog.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.TenantId;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class ProductTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");
    private static final Money BASE_PRICE = Money.of(2500, CurrencyCode.XOF);

    private Product newProduct() {
        return Product.create(TenantId.generate(), UUID.randomUUID(), "Jollof Rice", "Spicy rice dish", BASE_PRICE, NOW);
    }

    @Test
    void creatingAProductStartsActive() {
        var product = newProduct();

        assertThat(product.status()).isEqualTo(ProductStatus.ACTIVE);
        assertThat(product.basePrice()).isEqualTo(BASE_PRICE);
    }

    @Test
    void creatingAProductWithABlankNameThrows() {
        assertThatThrownBy(() -> Product.create(TenantId.generate(), UUID.randomUUID(), " ", null, BASE_PRICE, NOW))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void renamingUpdatesTheName() {
        var product = newProduct();

        product.rename("Jollof Rice Special");

        assertThat(product.name()).isEqualTo("Jollof Rice Special");
    }

    @Test
    void updatingPriceReplacesTheBasePrice() {
        var product = newProduct();
        var newPrice = Money.of(3000, CurrencyCode.XOF);

        product.updatePrice(newPrice, NOW);

        assertThat(product.basePrice()).isEqualTo(newPrice);
    }

    @Test
    void changingCategoryUpdatesTheCategoryId() {
        var product = newProduct();
        var newCategoryId = UUID.randomUUID();

        product.changeCategory(newCategoryId);

        assertThat(product.categoryId()).isEqualTo(newCategoryId);
    }

    @Test
    void deactivatingThenActivatingRestoresActiveStatus() {
        var product = newProduct();

        product.deactivate();
        assertThat(product.status()).isEqualTo(ProductStatus.INACTIVE);

        product.activate();
        assertThat(product.status()).isEqualTo(ProductStatus.ACTIVE);
    }

    @Test
    void addingAnOptionGroupMakesItVisible() {
        var product = newProduct();
        var optionGroup = OptionGroup.create("Spice Level", true, 1, 1, 0);

        product.addOptionGroup(optionGroup);

        assertThat(product.optionGroups()).containsExactly(optionGroup);
    }

    @Test
    void removingAnUnknownOptionGroupThrows() {
        var product = newProduct();

        assertThatThrownBy(() -> product.removeOptionGroup(UUID.randomUUID()))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void removingAKnownOptionGroupRemovesIt() {
        var product = newProduct();
        var optionGroup = OptionGroup.create("Spice Level", true, 1, 1, 0);
        product.addOptionGroup(optionGroup);

        product.removeOptionGroup(optionGroup.id());

        assertThat(product.optionGroups()).isEmpty();
    }

    @Test
    void aProductHoldsAtMostSixImagesAndImagesCanBeRemoved() {
        var product = newProduct();
        var first = product.addImage("https://img/1");
        for (int count = 1; count < Product.MAX_IMAGES; count++) {
            product.addImage("https://img/" + (count + 1));
        }

        assertThatThrownBy(() -> product.addImage("https://img/7")).isInstanceOf(DomainException.class);

        product.removeImage(first.id());
        assertThat(product.images()).hasSize(Product.MAX_IMAGES - 1);
        assertThatThrownBy(() -> product.removeImage(first.id())).isInstanceOf(DomainException.class);
    }

    @Test
    void onlyARaiseOfThePriceIsRemembered() {
        var dish = newProduct();
        var later = NOW.plusSeconds(60);

        dish.updatePrice(BASE_PRICE, later);
        dish.updatePrice(Money.of(2000, CurrencyCode.XOF), later);
        assertThat(dish.priceRaisedAt()).isNull();

        dish.updatePrice(Money.of(2100, CurrencyCode.XOF), later);
        assertThat(dish.priceRaisedAt()).isEqualTo(later);
    }
}
