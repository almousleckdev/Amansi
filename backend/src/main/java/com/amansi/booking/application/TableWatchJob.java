package com.amansi.booking.application;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
class TableWatchJob {

    private static final Logger LOG = LoggerFactory.getLogger(TableWatchJob.class);

    private final TableWatchScanService watches;

    TableWatchJob(TableWatchScanService watches) {
        this.watches = watches;
    }

    @Scheduled(fixedDelayString = "${amansi.booking.table-watch-interval:PT30S}")
    void runOnce() {
        try {
            watches.scan();
        } catch (RuntimeException exception) {
            LOG.warn("looking for tables that opened failed", exception);
        }
    }
}
