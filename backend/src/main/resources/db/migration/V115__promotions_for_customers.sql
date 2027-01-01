alter table vendormanagement.business add column approved_at timestamptz;

create table promotions.feast (
    id uuid primary key,
    code text unique check (code is null or code ~ '^[A-Z_]{2,40}$'),
    name text not null check (char_length(name) between 1 and 60),
    starts_on date,
    ends_on date,
    confirmed_by uuid,
    confirmed_at timestamptz,
    created_at timestamptz not null,
    updated_at timestamptz not null,
    constraint feast_has_both_dates_or_none check ((starts_on is null) = (ends_on is null)),
    constraint feast_ends_after_it_starts check (ends_on is null or ends_on >= starts_on),
    constraint feast_dates_are_confirmed check ((starts_on is null) = (confirmed_at is null) and (confirmed_at is null) = (confirmed_by is null))
);

insert into promotions.feast (id, code, name, created_at, updated_at) values
    (gen_random_uuid(), 'NEW_YEAR', 'Nouvel An', now(), now()),
    (gen_random_uuid(), 'RAMADAN', 'Ramadan', now(), now()),
    (gen_random_uuid(), 'KORITE', 'Korité', now(), now()),
    (gen_random_uuid(), 'TABASKI', 'Tabaski', now(), now()),
    (gen_random_uuid(), 'MAOULOUD', 'Maouloud', now(), now()),
    (gen_random_uuid(), 'INDEPENDENCE', 'Indépendance', now(), now());

grant select on promotions.feast to amansi_app;
grant select, insert, update on promotions.feast to amansi_admin;

alter table promotions.promotion
    add column feast_id uuid references promotions.feast (id),
    add constraint promotion_feast_needs_the_occasion check (feast_id is null or occasion = 'FEAST');

create index promotion_feast_idx on promotions.promotion (feast_id) where feast_id is not null;

alter table promotions.campaign
    add column headline text check (headline is null or char_length(headline) between 1 and 60),
    add column feast_id uuid references promotions.feast (id),
    add constraint campaign_headline_is_from_the_platform check (headline is null or owner = 'PLATFORM'),
    add constraint campaign_headline_needs_a_feast check (headline is null or feast_id is not null);

create index campaign_feast_idx on promotions.campaign (feast_id) where feast_id is not null;

create table promotions.promotion_settings (
    only_row boolean primary key default true check (only_row),
    low_price_limit_minor_units bigint check (low_price_limit_minor_units is null or low_price_limit_minor_units > 0),
    updated_by uuid,
    updated_at timestamptz
);

insert into promotions.promotion_settings (only_row) values (true);

grant select on promotions.promotion_settings to amansi_app;
grant select, update on promotions.promotion_settings to amansi_admin;
