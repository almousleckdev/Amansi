create schema if not exists referrals authorization amansi_app;
grant usage on schema referrals to amansi_app, amansi_admin;

alter table promotions.coupon drop constraint coupon_source_check;
alter table promotions.coupon
    add constraint coupon_source_check check (source in ('MANUAL', 'CAMPAIGN', 'REFERRAL')),
    add column holder_customer_id uuid,
    add column referral_id uuid,
    add constraint coupon_referral_holder_check check (
        (source = 'REFERRAL') = (holder_customer_id is not null and referral_id is not null)),
    add constraint coupon_referral_platform_check check (source <> 'REFERRAL' or owner = 'PLATFORM');

create index coupon_holder_idx on promotions.coupon (holder_customer_id) where holder_customer_id is not null;
create unique index coupon_referral_holder_idx on promotions.coupon (referral_id, holder_customer_id) where referral_id is not null;

create table referrals.invitation (
    id uuid primary key,
    inviter_customer_id uuid not null,
    status text not null check (status in ('ACTIVE', 'EXHAUSTED', 'EXPIRED', 'REVOKED')),
    max_referrals integer not null check (max_referrals > 0),
    created_at timestamptz not null,
    expires_at timestamptz not null,
    revoked_at timestamptz,
    revoked_by uuid,
    revoked_reason text,
    check (expires_at > created_at)
);

create index invitation_inviter_idx on referrals.invitation (inviter_customer_id, created_at desc);
create unique index invitation_one_active_idx on referrals.invitation (inviter_customer_id) where status = 'ACTIVE';
create index invitation_expiry_idx on referrals.invitation (expires_at) where status = 'ACTIVE';

create table referrals.referral (
    id uuid primary key,
    invitation_id uuid not null references referrals.invitation (id),
    inviter_customer_id uuid not null,
    referred_customer_id uuid not null,
    status text not null check (status in ('PENDING', 'REGISTERED', 'QUALIFIED', 'REWARDED', 'REJECTED', 'EXPIRED')),
    attached_at timestamptz not null,
    registered_at timestamptz,
    qualifying_order_id uuid,
    qualified_at timestamptz,
    rewarded_at timestamptz,
    rejection_reason text,
    updated_at timestamptz not null,
    unique (referred_customer_id),
    check (referred_customer_id <> inviter_customer_id),
    check (status not in ('QUALIFIED', 'REWARDED') or (qualifying_order_id is not null and qualified_at is not null)),
    check (status <> 'REWARDED' or rewarded_at is not null),
    check (status <> 'REJECTED' or rejection_reason is not null)
);

create unique index referral_qualifying_order_idx on referrals.referral (qualifying_order_id) where qualifying_order_id is not null;
create index referral_invitation_idx on referrals.referral (invitation_id, status);
create index referral_inviter_idx on referrals.referral (inviter_customer_id, attached_at desc);
create index referral_open_idx on referrals.referral (status, attached_at) where status in ('PENDING', 'REGISTERED', 'QUALIFIED');

create table referrals.reward_policy (
    id uuid primary key,
    side text not null check (side in ('INVITER', 'INVITEE')),
    version integer not null check (version > 0),
    enabled boolean not null,
    kind text not null check (kind in ('PERCENTAGE', 'FIXED')),
    value bigint not null check (value > 0),
    max_discount_minor_units bigint check (max_discount_minor_units is null or max_discount_minor_units > 0),
    minimum_order_minor_units bigint check (minimum_order_minor_units is null or minimum_order_minor_units > 0),
    valid_days integer not null check (valid_days between 1 and 365),
    funding text not null check (funding = 'PLATFORM'),
    created_by uuid not null,
    created_at timestamptz not null,
    unique (side, version),
    check (kind <> 'PERCENTAGE' or value between 1 and 10000)
);

create table referrals.reward (
    id uuid primary key,
    referral_id uuid not null references referrals.referral (id),
    side text not null check (side in ('INVITER', 'INVITEE')),
    beneficiary_customer_id uuid not null,
    coupon_id uuid not null references promotions.coupon (id),
    policy_id uuid not null references referrals.reward_policy (id),
    issued_at timestamptz not null,
    unique (referral_id, side),
    unique (coupon_id)
);

create index reward_beneficiary_idx on referrals.reward (beneficiary_customer_id, issued_at desc);

create table referrals.unlock (
    customer_id uuid primary key,
    unlocked_at timestamptz not null
);

create table referrals.event (
    id uuid primary key,
    invitation_id uuid references referrals.invitation (id),
    referral_id uuid references referrals.referral (id),
    type text not null,
    actor_type text not null check (actor_type in ('CUSTOMER', 'ADMIN', 'SYSTEM')),
    actor_id uuid,
    detail text,
    created_at timestamptz not null
);

create index event_referral_idx on referrals.event (referral_id, created_at);
create index event_invitation_idx on referrals.event (invitation_id, created_at);

grant select, insert, update on all tables in schema referrals to amansi_app;
grant select, insert, update on all tables in schema referrals to amansi_admin;
