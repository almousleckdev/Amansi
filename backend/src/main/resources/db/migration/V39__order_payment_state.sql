alter table cartordering.orders add column paid_at timestamptz;
alter table cartordering.orders add column cancel_reason text;

grant usage on schema cartordering to amansi_admin;
grant select, update on cartordering.orders to amansi_admin;
