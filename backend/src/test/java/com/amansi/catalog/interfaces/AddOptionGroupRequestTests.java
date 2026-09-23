package com.amansi.catalog.interfaces;

import com.amansi.sharedkernel.CurrencyCode;
import org.junit.jupiter.api.Test;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

class AddOptionGroupRequestTests {

    @Test
    void convertsToADomainOptionGroupWithItsOptions() {
        var request = new AddOptionGroupRequest(
            "Spice Level", true, 1, 1, 0,
            List.of(
                new OptionRequest("Mild", new MoneyRequest(0, CurrencyCode.XOF), 0),
                new OptionRequest("Hot", new MoneyRequest(0, CurrencyCode.XOF), 1)));

        var optionGroup = request.toDomain();

        assertThat(optionGroup.name()).isEqualTo("Spice Level");
        assertThat(optionGroup.required()).isTrue();
        assertThat(optionGroup.options()).extracting(o -> o.name()).containsExactly("Mild", "Hot");
    }
}
