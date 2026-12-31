package com.amansi.notifications.domain;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public interface ProgressActivityRepository {

    void saveDevice(IphoneActivityDevice device);

    Optional<IphoneActivityDevice> deviceOf(UUID accountId);

    boolean claimStart(ProgressActivity activity);

    void save(ProgressActivity activity);

    Optional<ProgressActivity> find(UUID subjectId);

    void delete(UUID subjectId);

    void deleteByToken(String token);

    void deleteByAccountId(UUID accountId);

    void deleteOlderThan(Instant moment);
}
