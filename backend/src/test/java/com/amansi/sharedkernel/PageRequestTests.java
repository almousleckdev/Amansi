package com.amansi.sharedkernel;

import org.junit.jupiter.api.Test;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PageRequestTests {

    @Test
    void sizeIsClampedToTheMaximum() {
        assertThat(PageRequest.of(0, 1000, 50).size()).isEqualTo(50);
    }

    @Test
    void offsetIsPageTimesSize() {
        assertThat(new PageRequest(3, 20).offset()).isEqualTo(60L);
    }

    @Test
    void negativePageIsRejected() {
        assertThatThrownBy(() -> PageRequest.of(-1, 20, 50)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void sizeBelowOneIsRejected() {
        assertThatThrownBy(() -> PageRequest.of(0, 0, 50)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void mapKeepsPagingMetadata() {
        var page = new Page<>(List.of(1, 2), 1, 2, 5).map(n -> "n" + n);

        assertThat(page.items()).containsExactly("n1", "n2");
        assertThat(page.page()).isEqualTo(1);
        assertThat(page.size()).isEqualTo(2);
        assertThat(page.totalItems()).isEqualTo(5);
    }
}
