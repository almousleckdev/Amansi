package com.amansi.storefront.domain;

import java.util.Optional;

public interface NewsRoundRepository {

    Optional<NewsRound> lockUnlessTaken();

    void save(NewsRound round);
}
