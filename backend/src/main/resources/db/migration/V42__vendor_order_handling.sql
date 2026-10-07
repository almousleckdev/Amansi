alter table cartordering.orders add column accepted_at timestamptz;
alter table cartordering.orders add column preparing_at timestamptz;
alter table cartordering.orders add column ready_at timestamptz;
alter table cartordering.orders add column rejected_at timestamptz;
alter table cartordering.orders add column status_reason text;

create index orders_business_status_paid_idx on cartordering.orders (business_id, status, paid_at desc);
create index orders_placed_paid_idx on cartordering.orders (paid_at) where status = 'PLACED';
