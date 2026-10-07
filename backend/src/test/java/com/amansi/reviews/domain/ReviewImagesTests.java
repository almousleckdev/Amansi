package com.amansi.reviews.domain;

import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class ReviewImagesTests {

    private final UUID customer = UUID.randomUUID();

    private String photo(UUID owner, String name) {
        return "https://res.cloudinary.com/amansi/image/upload/v1/amansi/driver/" + owner + "/" + name + ".jpg";
    }

    @Test
    void noPhotosIsFine() {
        assertThat(ReviewImages.ownedBy(customer, null)).isEmpty();
        assertThat(ReviewImages.ownedBy(customer, List.of())).isEmpty();
    }

    @Test
    void keepsTheCustomersPhotosInOrderAndDropsRepeats() {
        var urls = ReviewImages.ownedBy(customer, List.of(photo(customer, "a"), photo(customer, "b"), photo(customer, "a")));

        assertThat(urls).containsExactly(photo(customer, "a"), photo(customer, "b"));
    }

    @Test
    void acceptsUpToFourPhotos() {
        var four = List.of(photo(customer, "1"), photo(customer, "2"), photo(customer, "3"), photo(customer, "4"));

        assertThat(ReviewImages.ownedBy(customer, four)).hasSize(ReviewImages.MAX_IMAGES);
    }

    @Test
    void refusesFivePhotos() {
        var five = List.of(
            photo(customer, "1"), photo(customer, "2"), photo(customer, "3"), photo(customer, "4"), photo(customer, "5"));

        assertThatThrownBy(() -> ReviewImages.ownedBy(customer, five)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void refusesAPhotoUploadedByAnotherCustomer() {
        assertThatThrownBy(() -> ReviewImages.ownedBy(customer, List.of(photo(UUID.randomUUID(), "x"))))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void refusesAnythingThatIsNotAnHttpsAddressOfTheCustomersUpload() {
        assertThatThrownBy(() -> ReviewImages.ownedBy(customer, List.of("http://evil.example/" + customer + "/x.jpg")))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> ReviewImages.ownedBy(customer, List.of("javascript:alert(1)")))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> ReviewImages.ownedBy(customer, List.of("  ")))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
