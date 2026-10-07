alter table cartordering.orders add column preparation_minutes integer;
alter table cartordering.orders add constraint orders_preparation_minutes_range
    check (preparation_minutes is null or preparation_minutes between 5 and 120);
