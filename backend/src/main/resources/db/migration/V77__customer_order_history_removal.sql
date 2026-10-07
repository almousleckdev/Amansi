alter table cartordering.orders add column removed_from_customer_history_at timestamptz;

create index orders_customer_visible_idx on cartordering.orders (customer_id, placed_at desc)
    where removed_from_customer_history_at is null;
