package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.DeviceToken;
import com.amansi.notifications.domain.DeviceTokenRepository;
import com.amansi.notifications.domain.PushDeviceKind;
import com.amansi.notifications.domain.PushPlatform;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.List;
import java.util.UUID;

@Repository
class JdbcDeviceTokenRepository implements DeviceTokenRepository {

    private final JdbcTemplate jdbc;

    JdbcDeviceTokenRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void replace(DeviceToken deviceToken) {
        jdbc.update(
            "delete from notifications.device_token where token = ? and account_id <> ?",
            deviceToken.token(), deviceToken.accountId());
        jdbc.update("""
            insert into notifications.device_token (account_id, business_id, session_id, token, platform, locale, updated_at)
            values (?, ?, ?, ?, ?, ?, ?)
            on conflict (account_id, device_kind) do update
            set business_id = excluded.business_id, session_id = excluded.session_id, token = excluded.token, platform = excluded.platform,
                locale = excluded.locale, updated_at = excluded.updated_at
            """,
            deviceToken.accountId(), deviceToken.businessId(), deviceToken.sessionId(), deviceToken.token(),
            deviceToken.platform().name(), deviceToken.locale(), Timestamp.from(deviceToken.updatedAt()));
    }

    @Override
    public List<DeviceToken> findByRecipient(UUID recipientId) {
        return jdbc.query("""
            select account_id, business_id, session_id, token, platform, locale, updated_at
            from notifications.device_token where account_id = ? or business_id = ?
            """,
            (rs, rowNum) -> new DeviceToken(
                rs.getObject("account_id", UUID.class), rs.getObject("business_id", UUID.class),
                rs.getString("session_id"), rs.getString("token"), PushPlatform.valueOf(rs.getString("platform")),
                rs.getString("locale"),
                rs.getTimestamp("updated_at").toInstant()),
            recipientId, recipientId);
    }

    @Override
    public void deleteByAccountId(UUID accountId) {
        jdbc.update("delete from notifications.device_token where account_id = ?", accountId);
    }

    @Override
    public void deleteByAccountIdAndKind(UUID accountId, PushDeviceKind kind) {
        jdbc.update(
            "delete from notifications.device_token where account_id = ? and device_kind = ?", accountId, kind.name());
    }

    @Override
    public void deleteByToken(String token) {
        jdbc.update("delete from notifications.device_token where token = ?", token);
    }
}
