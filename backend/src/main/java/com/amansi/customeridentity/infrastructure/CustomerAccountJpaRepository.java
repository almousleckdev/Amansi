package com.amansi.customeridentity.infrastructure;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;
import java.util.UUID;

interface CustomerAccountJpaRepository extends JpaRepository<CustomerAccountJpaEntity, UUID> {

    Optional<CustomerAccountJpaEntity> findByPhoneNumber(String phoneNumber);

    Optional<CustomerAccountJpaEntity> findByGoogleSubject(String googleSubject);

    Optional<CustomerAccountJpaEntity> findByAppleSubject(String appleSubject);

    @Query("""
        select c from CustomerAccountJpaEntity c
        where (:phoneFragment = '' or c.phoneNumber like concat('%', :phoneFragment, '%'))
          and ((:status = 'NOT_DELETED' and c.status <> 'DELETED') or c.status = :status)
          and (:method = 'ALL'
               or (:method = 'PHONE' and c.phoneNumber is not null and c.phoneVerified = true)
               or (:method = 'GOOGLE' and c.googleSubject is not null)
               or (:method = 'APPLE' and c.appleSubject is not null))
        order by c.createdAt desc
        """)
    Page<CustomerAccountJpaEntity> search(
        @Param("phoneFragment") String phoneFragment, @Param("method") String method, @Param("status") String status,
        Pageable pageable);
}
