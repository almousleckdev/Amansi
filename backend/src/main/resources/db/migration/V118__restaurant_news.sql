create schema if not exists storefront authorization amansi_app;
grant usage on schema storefront to amansi_app;

create table storefront.sent_news (
    customer_id uuid not null,
    subject_id uuid not null,
    kind text not null check (kind in ('OPENING', 'PROMOTION')),
    sent_at timestamptz not null,
    primary key (customer_id, subject_id)
);

create table storefront.news_switched_off (
    customer_id uuid primary key,
    switched_off_at timestamptz not null
);

create table storefront.news_round (
    only_one boolean primary key default true check (only_one),
    started_at timestamptz not null,
    last_customer_id uuid not null,
    finished boolean not null
);

insert into storefront.news_round (started_at, last_customer_id, finished)
values ('2027-01-01T00:00:00Z', '00000000-0000-0000-0000-000000000000', true);

grant select, insert, delete on storefront.sent_news, storefront.news_switched_off to amansi_app;
grant select, update on storefront.news_round to amansi_app;

grant usage on schema storefront to amansi_admin;
grant select, delete on storefront.sent_news, storefront.news_switched_off to amansi_admin;
