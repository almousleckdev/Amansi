alter table promotions.promotion_settings
    add column monthly_coupon_budget_minor_units bigint not null default 100000 check (monthly_coupon_budget_minor_units >= 0);

create table promotions.coupon_gift_rule (
    reason text primary key check (reason in ('WELCOME', 'RETURN')),
    enabled boolean not null default false,
    amount_minor_units bigint check (amount_minor_units > 0),
    minimum_order_minor_units bigint,
    valid_days integer check (valid_days between 1 and 365),
    updated_by uuid,
    updated_at timestamptz,
    constraint coupon_gift_rule_is_complete check (
        (amount_minor_units is null) = (minimum_order_minor_units is null)
        and (amount_minor_units is null) = (valid_days is null)
        and (not enabled or amount_minor_units is not null)),
    constraint coupon_gift_rule_minimum check (minimum_order_minor_units >= amount_minor_units)
);

insert into promotions.coupon_gift_rule (reason) values ('WELCOME'), ('RETURN');

alter table promotions.campaign
    add column coupon_amount_minor_units bigint check (coupon_amount_minor_units > 0),
    add column coupon_minimum_order_minor_units bigint,
    add constraint campaign_coupon_is_complete check ((coupon_amount_minor_units is null) = (coupon_minimum_order_minor_units is null)),
    add constraint campaign_coupon_minimum check (coupon_minimum_order_minor_units >= coupon_amount_minor_units),
    add constraint campaign_coupon_is_from_the_platform check (coupon_amount_minor_units is null or owner = 'PLATFORM');

alter table promotions.coupon drop constraint coupon_source_check;
alter table promotions.coupon drop constraint coupon_referral_holder_check;
alter table promotions.coupon
    add constraint coupon_source_check check (source in ('MANUAL', 'CAMPAIGN', 'REFERRAL', 'GIFT')),
    add constraint coupon_referral_check check ((source = 'REFERRAL') = (referral_id is not null)),
    add constraint coupon_holder_check check ((source in ('REFERRAL', 'GIFT')) = (holder_customer_id is not null)),
    add constraint coupon_gift_is_from_the_platform check (source <> 'GIFT' or owner = 'PLATFORM');

create table promotions.coupon_gift (
    coupon_id uuid primary key references promotions.coupon (id),
    customer_id uuid not null,
    reason text not null check (reason in ('WELCOME', 'RETURN', 'CAMPAIGN')),
    campaign_id uuid references promotions.campaign (id),
    amount_minor_units bigint not null check (amount_minor_units > 0),
    valid_until timestamptz not null,
    given_at timestamptz not null,
    given_on date not null,
    constraint coupon_gift_names_its_campaign check ((reason = 'CAMPAIGN') = (campaign_id is not null))
);

create unique index coupon_gift_one_a_day_idx on promotions.coupon_gift (customer_id, given_on);
create unique index coupon_gift_one_welcome_idx on promotions.coupon_gift (customer_id) where reason = 'WELCOME';
create unique index coupon_gift_one_per_campaign_idx on promotions.coupon_gift (customer_id, campaign_id) where campaign_id is not null;
create index coupon_gift_given_at_idx on promotions.coupon_gift (given_at);
create index coupon_gift_campaign_idx on promotions.coupon_gift (campaign_id) where campaign_id is not null;

grant select, insert on promotions.coupon_gift to amansi_admin;
grant select, update on promotions.coupon_gift_rule to amansi_admin;
