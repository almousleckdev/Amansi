create table cartordering.table_visit_person (
    id uuid primary key,
    visit_id uuid not null references cartordering.table_visit (id),
    business_id uuid not null,
    location_id uuid not null,
    customer_id uuid not null,
    joined_at timestamptz not null,
    left_at timestamptz,
    visit_closed boolean not null default false,
    cash_asked_at timestamptz
);

create unique index table_visit_person_once_per_visit
    on cartordering.table_visit_person (visit_id, customer_id) where left_at is null;
create unique index table_visit_person_one_table_per_location
    on cartordering.table_visit_person (location_id, customer_id) where left_at is null and not visit_closed;
create index table_visit_person_customer_idx on cartordering.table_visit_person (customer_id, joined_at desc);

alter table cartordering.table_visit no force row level security;

insert into cartordering.table_visit_person
    (id, visit_id, business_id, location_id, customer_id, joined_at, visit_closed)
select gen_random_uuid(), id, business_id, location_id, customer_id, opened_at, closed_at is not null
from cartordering.table_visit;

alter table cartordering.table_visit force row level security;

drop index cartordering.table_visit_one_open_per_customer;

create table cartordering.table_join_request (
    id uuid primary key,
    visit_id uuid not null references cartordering.table_visit (id),
    business_id uuid not null,
    customer_id uuid not null,
    asked_at timestamptz not null,
    status text not null check (status in ('WAITING', 'ACCEPTED', 'REFUSED', 'CLOSED')),
    answered_at timestamptz,
    answered_by uuid,
    constraint table_join_request_answer check ((status = 'WAITING') = (answered_at is null))
);

create unique index table_join_request_one_waiting
    on cartordering.table_join_request (visit_id, customer_id) where status = 'WAITING';
create index table_join_request_visit_idx on cartordering.table_join_request (visit_id, asked_at);
create index table_join_request_customer_idx on cartordering.table_join_request (customer_id, asked_at desc);

create table cartordering.table_call (
    id uuid primary key,
    visit_id uuid not null references cartordering.table_visit (id),
    business_id uuid not null,
    customer_id uuid not null,
    reason text not null check (reason in ('QUESTION', 'WATER_OR_CUTLERY', 'PROBLEM_WITH_A_DISH', 'OTHER')),
    called_at timestamptz not null,
    answered_at timestamptz,
    answered_by uuid,
    closed_at timestamptz,
    constraint table_call_answer check ((answered_at is null) = (answered_by is null))
);

create unique index table_call_one_open on cartordering.table_call (visit_id) where answered_at is null and closed_at is null;
create index table_call_visit_idx on cartordering.table_call (visit_id, called_at desc);

alter table cartordering.table_visit_person enable row level security;
alter table cartordering.table_visit_person force row level security;
alter table cartordering.table_join_request enable row level security;
alter table cartordering.table_join_request force row level security;
alter table cartordering.table_call enable row level security;
alter table cartordering.table_call force row level security;

create policy table_visit_person_tenant_isolation on cartordering.table_visit_person
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy table_visit_person_customer_isolation on cartordering.table_visit_person
    using (
        case
            when current_setting('app.customer_id', true) = '' then false
            else customer_id = current_setting('app.customer_id', true)::uuid
        end
    );

create policy table_visit_company_read on cartordering.table_visit for select
    using (
        exists (
            select 1 from cartordering.table_visit_person p
            where p.visit_id = table_visit.id
              and p.customer_id = nullif(current_setting('app.customer_id', true), '')::uuid)
    );

create policy table_visit_company_update on cartordering.table_visit for update
    using (
        exists (
            select 1 from cartordering.table_visit_person p
            where p.visit_id = table_visit.id and p.left_at is null
              and p.customer_id = nullif(current_setting('app.customer_id', true), '')::uuid)
    );

create policy table_visit_person_welcomed on cartordering.table_visit_person for insert
    with check (
        exists (
            select 1 from cartordering.table_join_request r
            where r.visit_id = table_visit_person.visit_id and r.business_id = table_visit_person.business_id
              and r.customer_id = table_visit_person.customer_id and r.status = 'ACCEPTED')
    );

create policy orders_table_company_read on cartordering.orders for select
    using (
        visit_id is not null and exists (
            select 1 from cartordering.table_visit_person p
            where p.visit_id = orders.visit_id and p.left_at is null
              and p.customer_id = nullif(current_setting('app.customer_id', true), '')::uuid)
    );

create policy table_bill_payment_company_read on cartordering.table_bill_payment for select
    using (
        exists (
            select 1 from cartordering.table_visit_person p
            where p.visit_id = table_bill_payment.visit_id and p.left_at is null
              and p.customer_id = nullif(current_setting('app.customer_id', true), '')::uuid)
    );

create policy table_bill_payment_order_company_read on cartordering.table_bill_payment_order for select
    using (
        exists (
            select 1 from cartordering.table_bill_payment b
            where b.id = table_bill_payment_order.bill_id and b.business_id = table_bill_payment_order.business_id)
    );

create policy table_join_request_tenant_isolation on cartordering.table_join_request
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy table_join_request_customer_isolation on cartordering.table_join_request
    using (
        case
            when current_setting('app.customer_id', true) = '' then false
            else customer_id = current_setting('app.customer_id', true)::uuid
        end
    );

create policy table_join_request_company on cartordering.table_join_request
    using (
        exists (
            select 1 from cartordering.table_visit_person p
            where p.visit_id = table_join_request.visit_id and p.left_at is null
              and p.customer_id = nullif(current_setting('app.customer_id', true), '')::uuid)
    );

create policy table_call_tenant_isolation on cartordering.table_call
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy table_call_company on cartordering.table_call
    using (
        exists (
            select 1 from cartordering.table_visit_person p
            where p.visit_id = table_call.visit_id and p.left_at is null
              and p.customer_id = nullif(current_setting('app.customer_id', true), '')::uuid)
    );

grant select, insert, update on
    cartordering.table_visit_person, cartordering.table_join_request, cartordering.table_call to amansi_app;
grant select, update on
    cartordering.table_visit_person, cartordering.table_join_request, cartordering.table_call to amansi_admin;
