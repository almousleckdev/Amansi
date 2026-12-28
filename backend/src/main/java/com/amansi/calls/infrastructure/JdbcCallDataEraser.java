package com.amansi.calls.infrastructure;

import com.amansi.calls.domain.CallDataEraser;
import com.amansi.calls.domain.CallParty;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
class JdbcCallDataEraser implements CallDataEraser {

    private final JdbcTemplate jdbc;

    JdbcCallDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(CallParty party) {
        var role = party.role().name();
        jdbc.update(
            "delete from calls.voice_call where (caller_role = ? and caller_id = ?) or (callee_role = ? and callee_id = ?)",
            role, party.id(), role, party.id());
    }
}
