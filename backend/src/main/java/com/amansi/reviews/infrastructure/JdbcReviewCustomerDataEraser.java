package com.amansi.reviews.infrastructure;

import com.amansi.reviews.domain.ReviewCustomerDataEraser;
import com.amansi.platform.storage.StoredFileRemover;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcReviewCustomerDataEraser implements ReviewCustomerDataEraser {

    private final JdbcTemplate jdbc;
    private final StoredFileRemover fileRemover;

    JdbcReviewCustomerDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc, StoredFileRemover fileRemover) {
        this.jdbc = jdbc;
        this.fileRemover = fileRemover;
    }

    @Override
    public void eraseFor(UUID customerId) {
        var urls = jdbc.queryForList(
            "select unnest(image_urls) from reviews.review where customer_id = ?", String.class, customerId);
        urls.forEach(fileRemover::remove);
        jdbc.update(
            "update reviews.review set reviewer_name = 'Utilisateur supprimé', comment = null, image_urls = '{}' where customer_id = ?",
            customerId);
        jdbc.update(
            "delete from reviews.restaurant_visit v where v.customer_id = ? and not exists (select 1 from reviews.review r where r.visit_id = v.id)",
            customerId);
        jdbc.update(
            "delete from reviews.platform_feedback where author_type = 'CUSTOMER' and author_id = ?",
            customerId);
    }
}
