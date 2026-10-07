create table paymentscommission.driver_earning (
    id uuid primary key,
    driver_id uuid not null,
    delivery_task_id uuid not null unique,
    order_reference text not null,
    amount_minor_units bigint not null check (amount_minor_units >= 0),
    currency text not null,
    earned_at timestamptz not null
);

create index driver_earning_driver_earned_idx on paymentscommission.driver_earning (driver_id, earned_at desc);

create table paymentscommission.driver_payout_account (
    driver_id uuid primary key,
    provider text not null check (provider in ('STRIPE_TEST')),
    account_reference text not null,
    updated_at timestamptz not null
);

create table paymentscommission.driver_withdrawal (
    id uuid primary key,
    driver_id uuid not null,
    amount_minor_units bigint not null check (amount_minor_units > 0),
    currency text not null,
    status text not null check (status in ('REQUESTED', 'PAID', 'REJECTED')),
    provider text not null,
    account_reference text not null,
    requested_at timestamptz not null,
    resolved_at timestamptz,
    resolved_by uuid,
    reject_reason text,
    check ((status = 'REQUESTED') = (resolved_at is null)),
    check (status <> 'REJECTED' or reject_reason is not null)
);

create index driver_withdrawal_driver_requested_idx on paymentscommission.driver_withdrawal (driver_id, requested_at desc);
create index driver_withdrawal_status_requested_idx on paymentscommission.driver_withdrawal (status, requested_at);

grant select, insert, update on
    paymentscommission.driver_earning, paymentscommission.driver_payout_account, paymentscommission.driver_withdrawal
    to amansi_app;
grant select on
    paymentscommission.driver_earning, paymentscommission.driver_payout_account, paymentscommission.driver_withdrawal
    to amansi_admin;
