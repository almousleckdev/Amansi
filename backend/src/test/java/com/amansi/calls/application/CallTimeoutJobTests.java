package com.amansi.calls.application;

import com.amansi.calls.domain.CallRepository;
import org.junit.jupiter.api.Test;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class CallTimeoutJobTests {

    @Test
    void oneBrokenCallDoesNotBlockTheOthers() {
        var calls = mock(CallRepository.class);
        var expiry = mock(CallExpiryService.class);
        var broken = UUID.randomUUID();
        var healthy = UUID.randomUUID();
        when(calls.dueIds(any(), anyInt())).thenReturn(List.of(broken, healthy));
        doThrow(new IllegalStateException("broken")).when(expiry).expire(broken);

        new CallTimeoutJob(calls, expiry, Clock.fixed(Instant.EPOCH, ZoneOffset.UTC)).runOnce();

        verify(expiry).expire(healthy);
    }
}
