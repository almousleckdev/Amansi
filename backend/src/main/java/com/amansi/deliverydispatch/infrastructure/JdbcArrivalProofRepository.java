package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.ArrivalProof;
import com.amansi.deliverydispatch.domain.ArrivalProofRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcArrivalProofRepository implements ArrivalProofRepository {

    private final JdbcTemplate jdbc;

    JdbcArrivalProofRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void save(ArrivalProof proof) {
        jdbc.update("""
            insert into deliverydispatch.arrival_proof
                (delivery_task_id, business_id, driver_id, photo_reference, distance_meters, recorded_at)
            values (?, ?, ?, ?, ?, ?)
            """, proof.deliveryTaskId(), proof.businessId(), proof.driverId(), proof.photoReference(),
            proof.distanceMeters(), Timestamp.from(proof.recordedAt()));
    }

    @Override
    public Optional<ArrivalProof> findByTaskId(UUID deliveryTaskId) {
        return jdbc.query(
            "select * from deliverydispatch.arrival_proof where delivery_task_id = ?",
            (rs, row) -> new ArrivalProof(
                rs.getObject("delivery_task_id", UUID.class), rs.getObject("business_id", UUID.class),
                rs.getObject("driver_id", UUID.class), rs.getString("photo_reference"),
                rs.getObject("distance_meters", Long.class), rs.getTimestamp("recorded_at").toInstant()),
            deliveryTaskId).stream().findFirst();
    }
}
