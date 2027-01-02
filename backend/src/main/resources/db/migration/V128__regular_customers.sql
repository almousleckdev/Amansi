create table cartordering.forgotten_customer (
    customer_id uuid primary key,
    forgotten_at timestamptz not null
);

grant select on cartordering.forgotten_customer to amansi_app;
grant select, insert on cartordering.forgotten_customer to amansi_admin;

insert into cartordering.forgotten_customer (customer_id, forgotten_at)
select id, now() from customeridentity.customer_account where status = 'DELETED';

create index orders_business_delivered_idx on cartordering.orders (business_id, delivered_at)
    where kind = 'DELIVERY' and status = 'DELIVERED';
create index orders_business_served_idx on cartordering.orders (business_id, served_at)
    where kind = 'TABLE' and status = 'SERVED';
