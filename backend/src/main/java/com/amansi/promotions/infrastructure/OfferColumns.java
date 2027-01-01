package com.amansi.promotions.infrastructure;

import com.amansi.promotions.domain.GiftTerms;
import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.DiscountTarget;
import com.amansi.promotions.domain.DiscountTerms;
import com.amansi.promotions.domain.Funding;
import com.amansi.promotions.domain.FundingParty;
import com.amansi.promotions.domain.OfferLifecycle;
import com.amansi.promotions.domain.OfferStatus;
import com.amansi.promotions.domain.OfferWindow;
import com.amansi.promotions.domain.PromotionHours;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalTime;
import java.util.Arrays;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

final class OfferColumns {

    private OfferColumns() {
    }

    static DiscountTerms termsOf(ResultSet rs) throws SQLException {
        var maxDiscount = rs.getLong("max_discount_minor_units");
        var hasMax = !rs.wasNull();
        var minimum = rs.getLong("minimum_order_minor_units");
        var hasMinimum = !rs.wasNull();
        return new DiscountTerms(
            DiscountTarget.valueOf(rs.getString("target")), DiscountKind.valueOf(rs.getString("kind")), rs.getLong("value"),
            hasMax ? maxDiscount : null, hasMinimum ? minimum : null);
    }

    static Funding fundingOf(ResultSet rs) throws SQLException {
        var share = rs.getInt("platform_share_basis_points");
        var hasShare = !rs.wasNull();
        return new Funding(FundingParty.valueOf(rs.getString("funding")), hasShare ? share : null);
    }

    static OfferWindow windowOf(ResultSet rs) throws SQLException {
        return new OfferWindow(rs.getTimestamp("valid_from").toInstant(), rs.getTimestamp("valid_until").toInstant());
    }

    static OfferLifecycle lifecycleOf(ResultSet rs) throws SQLException {
        var approvedAt = rs.getTimestamp("approved_at");
        return OfferLifecycle.restore(
            OfferStatus.valueOf(rs.getString("status")), (UUID) rs.getObject("approved_by"),
            approvedAt == null ? null : approvedAt.toInstant(), rs.getString("rejection_reason"), rs.getBoolean("paused_by_platform"),
            rs.getString("pause_reason"));
    }

    static List<UUID> idsOf(ResultSet rs, String column) throws SQLException {
        return List.of((UUID[]) rs.getArray(column).getArray());
    }

    static @Nullable PromotionHours hoursOf(ResultSet rs) throws SQLException {
        var days = rs.getArray("active_days");
        return days == null ? null : new PromotionHours(
            Arrays.stream((String[]) days.getArray()).map(DayOfWeek::valueOf).collect(Collectors.toSet()),
            rs.getObject("active_from", LocalTime.class), rs.getObject("active_until", LocalTime.class));
    }

    static MapSqlParameterSource hoursParameters(@Nullable PromotionHours hours) {
        return new MapSqlParameterSource()
            .addValue("activeDays", hours == null ? null
                : hours.days().stream().map(DayOfWeek::name).collect(Collectors.joining(",", "{", "}")), Types.VARCHAR)
            .addValue("activeFrom", hours == null ? null : hours.from(), Types.TIME)
            .addValue("activeUntil", hours == null ? null : hours.until(), Types.TIME);
    }

    static Integer intOrNull(ResultSet rs, String column) throws SQLException {
        var value = rs.getInt(column);
        return rs.wasNull() ? null : value;
    }

    static Long longOrNull(ResultSet rs, String column) throws SQLException {
        var value = rs.getLong(column);
        return rs.wasNull() ? null : value;
    }

    static MapSqlParameterSource termsParameters(DiscountTerms terms, Funding funding, OfferWindow window) {
        return new MapSqlParameterSource()
            .addValue("target", terms.target().name()).addValue("kind", terms.kind().name()).addValue("value", terms.value())
            .addValue("maxDiscount", terms.maxDiscount()).addValue("minimumOrder", terms.minimumOrder())
            .addValue("funding", funding.party().name()).addValue("share", funding.platformShareBasisPoints())
            .addValue("validFrom", Timestamp.from(window.from())).addValue("validUntil", Timestamp.from(window.until()));
    }

    static Timestamp timestamp(Instant instant) {
        return Timestamp.from(instant);
    }

    static String escapeLike(String text) {
        return text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }

    static @Nullable GiftTerms giftTermsOf(ResultSet rs, String amountColumn, String minimumColumn) throws SQLException {
        var amount = longOrNull(rs, amountColumn);
        return amount == null ? null : new GiftTerms(amount, rs.getLong(minimumColumn));
    }
}
