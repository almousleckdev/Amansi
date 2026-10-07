package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;

record ActorTypeAuthenticationFilterRequirement(ActorType actorType, TokenPurpose purpose) {
}
