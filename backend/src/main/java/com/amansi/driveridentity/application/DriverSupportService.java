package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverSupportRequest;
import com.amansi.driveridentity.domain.DriverSupportRequestRepository;
import com.amansi.driveridentity.domain.SupportCategory;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
public class DriverSupportService {

    private final DriverSupportRequestRepository requests;
    private final SupportContacts contacts;
    private final Clock clock;

    public DriverSupportService(DriverSupportRequestRepository requests, SupportContacts contacts, Clock clock) {
        this.requests = requests;
        this.contacts = contacts;
        this.clock = clock;
    }

    public SupportContacts contacts() {
        return contacts;
    }

    @Transactional
    public DriverSupportRequest open(UUID driverId, SupportCategory category, @Nullable UUID deliveryId, String message) {
        var request = DriverSupportRequest.open(driverId, category, deliveryId, message, clock.instant());
        requests.insert(request);
        return request;
    }

    @Transactional(readOnly = true)
    public Page<DriverSupportRequest> historyOf(UUID driverId, PageRequest pageRequest) {
        return requests.findByDriver(driverId, pageRequest);
    }
}
