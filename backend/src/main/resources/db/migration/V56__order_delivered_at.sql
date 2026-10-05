alter table cartordering.orders add column delivered_at timestamptz;

update cartordering.orders set delivered_at = updated_at where status = 'DELIVERED';
