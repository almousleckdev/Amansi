package com.amansi.platform.api;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.mock.web.MockHttpServletRequest;

import java.util.HashMap;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

class ConflictExceptionMappingTests {

    private final GlobalExceptionHandler handler = new GlobalExceptionHandler();

    @Test
    void aPlainConflictKeepsTheDefaultCode() {
        var problem = handler.handleConflict(new ConflictException("clash"), new MockHttpServletRequest("POST", "/x"));

        assertThat(problem.getStatus()).isEqualTo(HttpStatus.CONFLICT.value());
        assertThat(problem.getDetail()).isEqualTo("clash");
        assertThat(problem.getProperties()).containsEntry("code", "CONFLICT");
    }

    @Test
    void aConflictWithACodeAndPropertiesCarriesThemInTheBody() {
        var exception = new ConflictException("the total has changed", "TOTAL_CHANGED", Map.of("total", 6890L, "currency", "XOF"));

        var problem = handler.handleConflict(exception, new MockHttpServletRequest("POST", "/x"));

        assertThat(problem.getStatus()).isEqualTo(HttpStatus.CONFLICT.value());
        assertThat(problem.getProperties()).containsEntry("code", "TOTAL_CHANGED");
        assertThat(problem.getProperties()).containsEntry("total", 6890L);
        assertThat(problem.getProperties()).containsEntry("currency", "XOF");
        assertThat(problem.getProperties()).containsKey("timestamp");
    }

    @Test
    void theExceptionExposesItsCodeAndAnImmutableCopyOfItsProperties() {
        var source = new HashMap<String, Object>();
        source.put("a", 1L);
        var exception = new ConflictException("m", "SOME_CODE", source);
        source.put("b", 2L);

        assertThat(exception.code()).isEqualTo("SOME_CODE");
        assertThat(exception.properties()).containsOnlyKeys("a");
    }

    @Test
    void aPropertyCannotOverwriteTheStandardFieldsOfTheErrorBody() {
        var exception = new ConflictException(
            "clash", "REAL_CODE", Map.of("status", "UNASSIGNED", "code", "FAKE", "title", "x", "currentStatus", "UNASSIGNED"));

        var problem = handler.handleConflict(exception, new MockHttpServletRequest("POST", "/x"));

        assertThat(problem.getStatus()).isEqualTo(HttpStatus.CONFLICT.value());
        assertThat(problem.getProperties()).containsEntry("code", "REAL_CODE");
        assertThat(problem.getProperties()).doesNotContainKeys("status", "title");
        assertThat(problem.getProperties()).containsEntry("currentStatus", "UNASSIGNED");
    }
}
