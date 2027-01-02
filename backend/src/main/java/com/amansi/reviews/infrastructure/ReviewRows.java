package com.amansi.reviews.infrastructure;

import com.amansi.reviews.domain.ReviewKind;
import com.amansi.reviews.domain.ReviewSubject;
import com.amansi.reviews.domain.VisitMarks;
import org.jspecify.annotations.Nullable;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;
import java.util.UUID;

final class ReviewRows {

    private ReviewRows() {
    }

    static ReviewSubject subjectOf(ResultSet rs) throws SQLException {
        return new ReviewSubject(rs.getObject("order_id", UUID.class), rs.getObject("visit_id", UUID.class));
    }

    static ReviewKind kindOf(ResultSet rs) throws SQLException {
        return rs.getObject("visit_id") == null ? ReviewKind.DELIVERY : ReviewKind.ON_SITE;
    }

    static @Nullable VisitMarks marksOf(ResultSet rs) throws SQLException {
        return VisitMarks.of(
            rs.getObject("food_rating", Integer.class), rs.getObject("service_rating", Integer.class),
            rs.getObject("atmosphere_rating", Integer.class));
    }

    static List<String> imageUrlsOf(ResultSet rs) throws SQLException {
        var array = rs.getArray("image_urls");
        return array == null ? List.of() : List.of((String[]) array.getArray());
    }
}
