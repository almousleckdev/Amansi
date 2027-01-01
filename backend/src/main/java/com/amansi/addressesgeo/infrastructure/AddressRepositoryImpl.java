package com.amansi.addressesgeo.infrastructure;

import com.amansi.addressesgeo.domain.Address;
import com.amansi.addressesgeo.domain.Gender;
import com.amansi.addressesgeo.domain.AddressRepository;
import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class AddressRepositoryImpl implements AddressRepository {

    private static final String COLUMNS = """
        id, customer_id, label, latitude, longitude, landmark, delivery_note, recipient_name, recipient_phone,
        recipient_gender, street, neighborhood, city, building_details, is_default, created_at, updated_at
        """;

    private static @Nullable Gender genderOf(@Nullable String value) {
        return value == null ? null : Gender.valueOf(value);
    }

    private static final RowMapper<Address> ROW_MAPPER = (rs, rowNum) -> Address.reconstitute(
        (UUID) rs.getObject("id"),
        (UUID) rs.getObject("customer_id"),
        rs.getString("label"),
        GeoPoint.of(rs.getDouble("latitude"), rs.getDouble("longitude")),
        rs.getString("landmark"),
        rs.getString("delivery_note"),
        rs.getString("recipient_name"),
        rs.getString("recipient_phone"),
        genderOf(rs.getString("recipient_gender")),
        rs.getString("street"),
        rs.getString("neighborhood"),
        rs.getString("city"),
        rs.getString("building_details"),
        rs.getBoolean("is_default"),
        rs.getTimestamp("created_at").toInstant(),
        rs.getTimestamp("updated_at").toInstant());

    private final JdbcTemplate jdbc;

    AddressRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Optional<Address> findByIdAndCustomerId(UUID addressId, UUID customerId) {
        return jdbc.query(
                "select " + COLUMNS + " from addressesgeo.customer_address where id = ? and customer_id = ?",
                ROW_MAPPER, addressId, customerId)
            .stream().findFirst();
    }

    @Override
    public List<Address> findByCustomerId(UUID customerId) {
        return jdbc.query(
            "select " + COLUMNS + " from addressesgeo.customer_address where customer_id = ? "
                + "order by is_default desc, updated_at desc, id",
            ROW_MAPPER, customerId);
    }

    @Override
    public List<Address> findDefaultsAfter(UUID customerId, int limit) {
        return jdbc.query(
            "select " + COLUMNS + " from addressesgeo.customer_address where is_default and customer_id > ? order by customer_id limit ?",
            ROW_MAPPER, customerId, limit);
    }

    @Override
    public int countByCustomerId(UUID customerId) {
        var count = jdbc.queryForObject(
            "select count(*) from addressesgeo.customer_address where customer_id = ?", Integer.class, customerId);
        return count == null ? 0 : count;
    }

    @Override
    public void save(Address address) {
        var affected = jdbc.update("""
            insert into addressesgeo.customer_address
                (id, customer_id, label, latitude, longitude, landmark, delivery_note, recipient_name,
                 recipient_phone, recipient_gender, street, neighborhood, city, building_details, is_default,
                 created_at, updated_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict (id) do update set
                label = excluded.label,
                latitude = excluded.latitude,
                longitude = excluded.longitude,
                landmark = excluded.landmark,
                delivery_note = excluded.delivery_note,
                recipient_name = excluded.recipient_name,
                recipient_phone = excluded.recipient_phone,
                recipient_gender = excluded.recipient_gender,
                street = excluded.street,
                neighborhood = excluded.neighborhood,
                city = excluded.city,
                building_details = excluded.building_details,
                is_default = excluded.is_default,
                updated_at = excluded.updated_at
            where addressesgeo.customer_address.customer_id = excluded.customer_id
            """,
            address.id(), address.customerId(), address.label(), address.pin().latitude(), address.pin().longitude(),
            address.landmark(), address.deliveryNote(), address.recipientName(), address.recipientPhone(),
            address.recipientGender() == null ? null : address.recipientGender().name(), address.street(), address.neighborhood(), address.city(), address.buildingDetails(), address.isDefault(),
            Timestamp.from(address.createdAt()), Timestamp.from(address.updatedAt()));
        if (affected != 1) {
            throw new IllegalStateException("address was not saved because it belongs to another customer");
        }
    }

    @Override
    public void delete(UUID addressId, UUID customerId) {
        jdbc.update("delete from addressesgeo.customer_address where id = ? and customer_id = ?", addressId, customerId);
    }

    @Override
    public void lockAddressesOf(UUID customerId) {
        jdbc.query(
            "select pg_advisory_xact_lock(hashtextextended(?, 0))",
            (RowCallbackHandler) rs -> { },
            customerId.toString());
    }
}
