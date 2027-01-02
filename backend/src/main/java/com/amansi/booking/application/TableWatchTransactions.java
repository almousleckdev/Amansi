package com.amansi.booking.application;

import com.amansi.booking.domain.BookingRuleViolation;
import com.amansi.booking.domain.BookingRuleViolationReason;
import com.amansi.booking.domain.TableWatch;
import com.amansi.booking.domain.TableWatchRepository;
import com.amansi.customeridentity.application.CustomerScoped;
import com.amansi.platform.api.ResourceNotFoundException;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Component
public class TableWatchTransactions {

    private final TableWatchRepository watches;

    TableWatchTransactions(TableWatchRepository watches) {
        this.watches = watches;
    }

    @Transactional
    @CustomerScoped
    public TableWatch save(TableWatch watch, LocalDate today) {
        watches.lockCustomer(watch.customerId());
        if (watches.countBesides(watch.locationId(), watch.day(), today) >= TableWatch.MOST_OPEN) {
            throw new BookingRuleViolation(
                BookingRuleViolationReason.TOO_MANY_WATCHES, "a customer waits for " + TableWatch.MOST_OPEN + " tables at most");
        }
        return watches.save(watch);
    }

    @Transactional(readOnly = true)
    @CustomerScoped
    public List<TableWatch> comingFrom(LocalDate today) {
        return watches.comingFrom(today);
    }

    @Transactional
    @CustomerScoped
    public void remove(UUID watchId) {
        if (!watches.remove(watchId)) {
            throw new ResourceNotFoundException("table request not found");
        }
    }
}
