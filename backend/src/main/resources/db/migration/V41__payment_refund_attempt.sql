alter table paymentscommission.payment add column refund_attempt integer not null default 0;

drop policy payment_tenant_isolation on paymentscommission.payment;

create policy payment_tenant_isolation on paymentscommission.payment
    for select
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );
