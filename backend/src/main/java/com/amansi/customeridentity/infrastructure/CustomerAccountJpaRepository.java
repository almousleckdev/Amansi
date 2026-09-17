package com.amansi.customeridentity.infrastructure;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

interface CustomerAccountJpaRepository extends JpaRepository<CustomerAccountJpaEntity, UUID> {

    Optional<CustomerAccountJpaEntity> findByPhoneNumber(String phoneNumber);

    Optional<CustomerAccountJpaEntity> findByGoogleSubject(String googleSubject);

    Optional<CustomerAccountJpaEntity> findByAppleSubject(String appleSubject);
}
