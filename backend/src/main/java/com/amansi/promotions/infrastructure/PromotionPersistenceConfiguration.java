package com.amansi.promotions.infrastructure;

import com.amansi.promotions.domain.CampaignRepository;
import com.amansi.promotions.domain.CouponRepository;
import com.amansi.promotions.domain.PromotionRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;

@Configuration
class PromotionPersistenceConfiguration {

    @Bean
    PromotionRepository adminPromotionRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        return new PromotionJdbcRepository(new NamedParameterJdbcTemplate(adminJdbc));
    }

    @Bean
    PromotionRepository tenantPromotionRepository(JdbcTemplate jdbc) {
        return new PromotionJdbcRepository(new NamedParameterJdbcTemplate(jdbc));
    }

    @Bean
    CouponRepository adminCouponRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        return new CouponJdbcRepository(new NamedParameterJdbcTemplate(adminJdbc));
    }

    @Bean
    CouponRepository tenantCouponRepository(JdbcTemplate jdbc) {
        return new CouponJdbcRepository(new NamedParameterJdbcTemplate(jdbc));
    }

    @Bean
    CampaignRepository adminCampaignRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbc) {
        return new CampaignJdbcRepository(new NamedParameterJdbcTemplate(adminJdbc));
    }

    @Bean
    CampaignRepository tenantCampaignRepository(JdbcTemplate jdbc) {
        return new CampaignJdbcRepository(new NamedParameterJdbcTemplate(jdbc));
    }
}
