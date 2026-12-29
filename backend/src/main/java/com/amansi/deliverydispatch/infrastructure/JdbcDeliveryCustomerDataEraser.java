package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.DeliveryCustomerDataEraser;
import com.amansi.platform.storage.StoredFileRemover;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcDeliveryCustomerDataEraser implements DeliveryCustomerDataEraser {

    private static final String PROOFS_OF_CUSTOMER = """
        from deliverydispatch.arrival_proof
        where delivery_task_id in (select id from deliverydispatch.delivery_task where customer_id = ?)
        """;

    private final JdbcTemplate jdbc;
    private final StoredFileRemover fileRemover;

    JdbcDeliveryCustomerDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc, StoredFileRemover fileRemover) {
        this.jdbc = jdbc;
        this.fileRemover = fileRemover;
    }

    @Override
    public void eraseFor(UUID customerId) {
        jdbc.queryForList("select photo_reference " + PROOFS_OF_CUSTOMER, String.class, customerId)
            .forEach(fileRemover::remove);
        jdbc.update("delete " + PROOFS_OF_CUSTOMER, customerId);
        jdbc.update(
            "update deliverydispatch.delivery_task set recipient_name = null, recipient_phone = null, dropoff_street = null, dropoff_note = null, dropoff_landmark = '', dropoff_latitude = 0, dropoff_longitude = 0 where customer_id = ?",
            customerId);
    }
}
