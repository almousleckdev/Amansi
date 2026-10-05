package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryAssignmentRepository;
import com.amansi.deliverydispatch.domain.OnlineSessionRepository;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.temporal.ChronoUnit;
import java.util.UUID;

@Service
public class DriverDaySummaryService {

    private final DeliveryAssignmentRepository assignments;
    private final OnlineSessionRepository sessions;
    private final Clock clock;

    public DriverDaySummaryService(
            DeliveryAssignmentRepository assignments, OnlineSessionRepository sessions, Clock clock) {
        this.assignments = assignments;
        this.sessions = sessions;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public DriverDaySummaryView today(UUID driverId) {
        var now = clock.instant();
        var startOfDay = now.truncatedTo(ChronoUnit.DAYS);
        var endOfDay = startOfDay.plus(1, ChronoUnit.DAYS);
        var delivered = assignments.deliveredBetween(driverId, startOfDay, endOfDay);
        return new DriverDaySummaryView(
            delivered.deliveries(), Money.of(delivered.earningMinorUnits(), CurrencyCode.XOF),
            sessions.onlineSecondsBetween(driverId, startOfDay, now));
    }
}
