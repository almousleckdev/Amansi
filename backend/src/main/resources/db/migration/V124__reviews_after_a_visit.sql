create table reviews.restaurant_visit (
    id uuid primary key,
    customer_id uuid not null,
    business_id uuid not null,
    location_id uuid not null,
    business_name text not null,
    table_visit_id uuid,
    booking_id uuid,
    started_at timestamptz not null,
    ended_at timestamptz not null,
    left_unpaid boolean not null default false,
    asked_at timestamptz,
    reminded_at timestamptz,
    constraint restaurant_visit_has_a_source check (table_visit_id is not null or booking_id is not null),
    constraint restaurant_visit_times check (ended_at >= started_at),
    constraint restaurant_visit_reminder check (reminded_at is null or asked_at is not null)
);

create unique index restaurant_visit_once_per_table_visit
    on reviews.restaurant_visit (table_visit_id, customer_id) where table_visit_id is not null;
create unique index restaurant_visit_once_per_booking
    on reviews.restaurant_visit (booking_id) where booking_id is not null;
create index restaurant_visit_customer_idx on reviews.restaurant_visit (customer_id, ended_at desc);
create index restaurant_visit_to_ask_idx
    on reviews.restaurant_visit (ended_at) where asked_at is null and not left_unpaid;
create index restaurant_visit_to_remind_idx
    on reviews.restaurant_visit (asked_at) where reminded_at is null and asked_at is not null and not left_unpaid;

alter table reviews.restaurant_visit enable row level security;
alter table reviews.restaurant_visit force row level security;

create policy restaurant_visit_tenant_isolation on reviews.restaurant_visit
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

grant select, insert, update, delete on reviews.restaurant_visit to amansi_admin;

alter table reviews.review
    alter column order_id drop not null,
    add column visit_id uuid unique references reviews.restaurant_visit (id),
    add column food_rating smallint check (food_rating between 1 and 5),
    add column service_rating smallint check (service_rating between 1 and 5),
    add column atmosphere_rating smallint check (atmosphere_rating between 1 and 5),
    add constraint review_has_one_subject check ((order_id is null) <> (visit_id is null)),
    add constraint review_marks_belong_to_a_visit check (
        visit_id is not null or (food_rating is null and service_rating is null and atmosphere_rating is null)),
    add constraint review_of_a_visit_has_no_driver check (visit_id is null or driver_id is null);
