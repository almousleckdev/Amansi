package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.AppleActivityToken;
import com.amansi.notifications.domain.ApplePushEnvironment;
import com.amansi.notifications.domain.IphoneActivityDevice;
import com.amansi.notifications.domain.ProgressActivity;
import com.amansi.notifications.domain.ProgressActivityRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcProgressActivityRepository implements ProgressActivityRepository {

    private final JdbcTemplate jdbc;

    JdbcProgressActivityRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void saveDevice(IphoneActivityDevice device) {
        jdbc.update(
            "delete from notifications.activity_device where token = ? and account_id <> ?",
            device.token().value(), device.accountId());
        jdbc.update("""
            insert into notifications.activity_device (account_id, token, apple_environment, session_id, updated_at)
            values (?, ?, ?, ?, ?)
            on conflict (account_id) do update
            set token = excluded.token, apple_environment = excluded.apple_environment,
                session_id = excluded.session_id, updated_at = excluded.updated_at
            """,
            device.accountId(), device.token().value(), device.token().environment().name(), device.sessionId(),
            Timestamp.from(device.updatedAt()));
    }

    @Override
    public Optional<IphoneActivityDevice> deviceOf(UUID accountId) {
        return jdbc.query("""
            select account_id, token, apple_environment, session_id, updated_at
            from notifications.activity_device where account_id = ?
            """,
            (rs, rowNum) -> new IphoneActivityDevice(
                rs.getObject("account_id", UUID.class),
                new AppleActivityToken(
                    rs.getString("token"), ApplePushEnvironment.valueOf(rs.getString("apple_environment"))),
                rs.getString("session_id"), rs.getTimestamp("updated_at").toInstant()),
            accountId).stream().findFirst();
    }

    @Override
    public boolean claimStart(ProgressActivity activity) {
        return jdbc.update("""
            insert into notifications.order_activity (order_id, account_id, session_id, updated_at)
            values (?, ?, ?, ?)
            on conflict (order_id) do update
            set token = null, apple_environment = null, session_id = excluded.session_id, updated_at = excluded.updated_at
            where order_activity.session_id <> excluded.session_id
            """,
            activity.subjectId(), activity.accountId(), activity.sessionId(), Timestamp.from(activity.updatedAt())) == 1;
    }

    @Override
    public void save(ProgressActivity activity) {
        var token = activity.token();
        var value = token == null ? null : token.value();
        jdbc.update("delete from notifications.order_activity where token = ? and order_id <> ?", value, activity.subjectId());
        jdbc.update("""
            insert into notifications.order_activity (order_id, account_id, token, apple_environment, session_id, updated_at)
            values (?, ?, ?, ?, ?, ?)
            on conflict (order_id) do update
            set token = excluded.token, apple_environment = excluded.apple_environment,
                session_id = excluded.session_id, updated_at = excluded.updated_at
            """,
            activity.subjectId(), activity.accountId(), value, token == null ? null : token.environment().name(),
            activity.sessionId(), Timestamp.from(activity.updatedAt()));
    }

    @Override
    public Optional<ProgressActivity> find(UUID subjectId) {
        return jdbc.query("""
            select order_id, account_id, token, apple_environment, session_id, updated_at
            from notifications.order_activity where order_id = ?
            """,
            (rs, rowNum) -> new ProgressActivity(
                rs.getObject("order_id", UUID.class), rs.getObject("account_id", UUID.class), tokenOf(rs),
                rs.getString("session_id"), rs.getTimestamp("updated_at").toInstant()),
            subjectId).stream().findFirst();
    }

    @Override
    public void delete(UUID subjectId) {
        jdbc.update("delete from notifications.order_activity where order_id = ?", subjectId);
    }

    @Override
    public void deleteByToken(String token) {
        jdbc.update("delete from notifications.order_activity where token = ?", token);
        jdbc.update("delete from notifications.activity_device where token = ?", token);
    }

    @Override
    public void deleteByAccountId(UUID accountId) {
        jdbc.update("delete from notifications.order_activity where account_id = ?", accountId);
        jdbc.update("delete from notifications.activity_device where account_id = ?", accountId);
    }

    @Override
    public void deleteOlderThan(Instant moment) {
        jdbc.update("delete from notifications.order_activity where updated_at < ?", Timestamp.from(moment));
    }

    private static @Nullable AppleActivityToken tokenOf(ResultSet rs) throws SQLException {
        var value = rs.getString("token");
        return value == null
            ? null : new AppleActivityToken(value, ApplePushEnvironment.valueOf(rs.getString("apple_environment")));
    }
}
