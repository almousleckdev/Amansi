package com.amansi.calls.interfaces;

import com.amansi.calls.CallTestBase;
import org.junit.jupiter.api.Test;
import org.springframework.test.context.TestPropertySource;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@TestPropertySource(properties = "amansi.calls.enabled=false")
class CallsDisabledIntegrationTests extends CallTestBase {

    @Test
    void switchedOffMeansUnavailable() throws Exception {
        pickUp();

        startAs(customer, UUID.randomUUID()).andExpect(status().isServiceUnavailable())
            .andExpect(jsonPath("$.code").value("CALLS_UNAVAILABLE"));

        assertThat(jdbc.queryForObject(
            "select count(*) from calls.voice_call where conversation_id = ?", Long.class, conversation)).isZero();
    }
}
