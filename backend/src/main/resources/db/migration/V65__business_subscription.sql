create table vendormanagement.business_subscription (
    business_id uuid primary key references vendormanagement.business (id),
    monthly_fee_minor_units bigint not null check (monthly_fee_minor_units > 0),
    currency text not null,
    due_at timestamptz not null,
    suspended_for_non_payment boolean not null default false,
    created_at timestamptz not null,
    updated_at timestamptz not null,
    version bigint not null default 0
);

create table vendormanagement.subscription_payment (
    id uuid primary key,
    business_id uuid not null references vendormanagement.business (id),
    months integer not null check (months between 1 and 12),
    amount_minor_units bigint not null check (amount_minor_units > 0),
    currency text not null,
    period_start timestamptz not null,
    period_end timestamptz not null,
    paid_at timestamptz not null,
    reference text not null check (char_length(reference) between 1 and 120),
    method text not null check (method in ('MANUAL')),
    recorded_by uuid,
    created_at timestamptz not null,
    check (period_end > period_start)
);

create index subscription_payment_business_paid_idx on vendormanagement.subscription_payment (business_id, paid_at desc);
create index business_subscription_due_idx on vendormanagement.business_subscription (due_at);

alter table vendormanagement.business_subscription enable row level security;
alter table vendormanagement.business_subscription force row level security;
alter table vendormanagement.subscription_payment enable row level security;
alter table vendormanagement.subscription_payment force row level security;

create policy business_subscription_isolation on vendormanagement.business_subscription
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy subscription_payment_isolation on vendormanagement.subscription_payment
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

grant select on vendormanagement.business_subscription, vendormanagement.subscription_payment to amansi_app;
grant select, insert, update on vendormanagement.business_subscription to amansi_admin;
grant select, insert on vendormanagement.subscription_payment to amansi_admin;

insert into vendormanagement.business_subscription
    (business_id, monthly_fee_minor_units, currency, due_at, suspended_for_non_payment, created_at, updated_at)
select id, 10000, 'XOF', now() + interval '1 month', false, now(), now()
from vendormanagement.business
where status in ('ACTIVE', 'SUSPENDED', 'DEACTIVATED');
