package com.amansi.loyalty.application;

import com.amansi.loyalty.domain.LoyaltyFigures;
import com.amansi.loyalty.domain.LoyaltyProgramme;
import org.jspecify.annotations.Nullable;

public record ProgrammeView(@Nullable LoyaltyProgramme programme, LoyaltyFigures figures) {
}
