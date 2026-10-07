alter table reviews.review
    add column image_urls text[] not null default '{}',
    add constraint review_image_urls_limit check (cardinality(image_urls) <= 4);
