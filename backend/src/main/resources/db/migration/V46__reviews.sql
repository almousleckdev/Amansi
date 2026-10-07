create table reviews.review (
    id uuid primary key,
    business_id uuid not null,
    location_id uuid not null,
    customer_id uuid not null,
    order_id uuid not null unique,
    reviewer_name text not null,
    rating smallint not null check (rating between 1 and 5),
    comment text check (comment is null or char_length(comment) <= 1000),
    driver_id uuid,
    driver_rating smallint check (driver_rating between 1 and 5),
    driver_comment text check (driver_comment is null or char_length(driver_comment) <= 1000),
    created_at timestamptz not null,
    check ((driver_id is null) = (driver_rating is null)),
    check (driver_comment is null or driver_rating is not null)
);

create index review_location_created_idx on reviews.review (location_id, created_at desc, id);
create index review_business_idx on reviews.review (business_id);
create index review_driver_idx on reviews.review (driver_id) where driver_id is not null;

alter table reviews.review enable row level security;
alter table reviews.review force row level security;

create policy review_tenant_isolation on reviews.review
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy review_storefront_read on reviews.review
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from vendormanagement.business b
            where b.id = review.business_id and b.status = 'ACTIVE')
    );

grant select, insert, update, delete on reviews.review to amansi_app;

grant usage on schema reviews to amansi_admin;
grant select, insert on reviews.review to amansi_admin;
