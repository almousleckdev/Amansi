package com.amansi.calls.application;

import com.amansi.calls.domain.VoiceCall;
import com.amansi.chat.application.CallCounterpart;

public record CallView(VoiceCall call, boolean outgoing, CallCounterpart counterpart) {
}
