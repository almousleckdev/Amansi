package com.amansi.reviews.application;

import com.amansi.platform.storage.DocumentStorageService;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class ReviewImageUploadServiceTests {

    private final DocumentStorageService storage = mock(DocumentStorageService.class);
    private final ReviewImageUploadService service = new ReviewImageUploadService(storage);
    private final UUID customer = UUID.randomUUID();

    private MockMultipartFile file(String type, int bytes) {
        return new MockMultipartFile("file", "photo", type, new byte[bytes]);
    }

    @Test
    void storesAJpegPngOrWebpPhotoUnderTheCustomerAndReturnsItsAddress() {
        for (var type : new String[] {"image/jpeg", "image/png", "image/webp", "IMAGE/JPEG"}) {
            var upload = file(type, 1000);
            when(storage.upload(customer, "review_image", upload)).thenReturn("https://cdn/" + customer + "/photo.jpg");

            assertThat(service.upload(customer, upload)).isEqualTo("https://cdn/" + customer + "/photo.jpg");
        }
    }

    @Test
    void refusesAnythingThatIsNotAnImage() {
        assertThatThrownBy(() -> service.upload(customer, file("application/pdf", 100)))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> service.upload(customer, file("image/svg+xml", 100)))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> service.upload(customer, file(null, 100)))
            .isInstanceOf(IllegalArgumentException.class);
        verify(storage, never()).upload(any(), any(), any());
    }

    @Test
    void refusesAnEmptyOrOversizedPhoto() {
        assertThatThrownBy(() -> service.upload(customer, file("image/png", 0)))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> service.upload(customer, file("image/png", (int) ReviewImageUploadService.MAX_BYTES + 1)))
            .isInstanceOf(IllegalArgumentException.class);
        verify(storage, never()).upload(any(), any(), any());
    }
}
