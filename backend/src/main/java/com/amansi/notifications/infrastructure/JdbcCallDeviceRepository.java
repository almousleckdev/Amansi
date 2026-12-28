package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.ApplePushEnvironment;
import com.amansi.notifications.domain.CallApp;
import com.amansi.notifications.domain.CallDevice;
import com.amansi.notifications.domain.CallDeviceRepository;
import com.amansi.notifications.domain.PushPlatform;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcCallDeviceRepository implements CallDeviceRepository {

    private final JdbcTemplate jdbc;

    JdbcCallDeviceRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void replace(CallDevice device) {
        jdbc.update(
            "delete from notifications.call_device where token = ? and account_id <> ?", device.token(), device.accountId());
        jdbc.update("""
            insert into notifications.call_device (account_id, app, platform, token, apple_environment, session_id, updated_at)
            values (?, ?, ?, ?, ?, ?, ?)
            on conflict (account_id) do update
            set app = excluded.app, platform = excluded.platform, token = excluded.token,
                apple_environment = excluded.apple_environment, session_id = excluded.session_id,
                updated_at = excluded.updated_at
            """,
            device.accountId(), device.app().name(), device.platform().name(), device.token(),
            device.appleEnvironment() == null ? null : device.appleEnvironment().name(), device.sessionId(),
            Timestamp.from(device.updatedAt()));
    }

    @Override
    public Optional<CallDevice> findByAccountId(UUID accountId) {
        return jdbc.query("""
            select account_id, app, platform, token, apple_environment, session_id, updated_at
            from notifications.call_device where account_id = ?
            """,
            (rs, rowNum) -> {
                var environment = rs.getString("apple_environment");
                return new CallDevice(
                    rs.getObject("account_id", UUID.class), CallApp.valueOf(rs.getString("app")),
                    PushPlatform.valueOf(rs.getString("platform")), rs.getString("token"),
                    environment == null ? null : ApplePushEnvironment.valueOf(environment), rs.getString("session_id"),
                    rs.getTimestamp("updated_at").toInstant());
            },
            accountId).stream().findFirst();
    }

    @Override
    public void deleteByAccountId(UUID accountId) {
        jdbc.update("delete from notifications.call_device where account_id = ?", accountId);
    }

    @Override
    public void deleteByToken(String token) {
        jdbc.update("delete from notifications.call_device where token = ?", token);
    }
}
