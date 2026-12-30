alter table vendormanagement.subscription_payment
    add column request_id uuid,
    add column reference_key text;

create unique index subscription_payment_request_idx
    on vendormanagement.subscription_payment (business_id, request_id) where request_id is not null;
create unique index subscription_payment_reference_key_idx
    on vendormanagement.subscription_payment (business_id, reference_key) where reference_key is not null;

alter table paymentscommission.driver_withdrawal
    add column request_id uuid;

create unique index driver_withdrawal_request_idx
    on paymentscommission.driver_withdrawal (driver_id, request_id) where request_id is not null;
