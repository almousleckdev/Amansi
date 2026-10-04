alter table booking.booking_item add column image_url text;
alter table booking.booking add column hidden_by_customer boolean not null default false;
create index booking_customer_visible_idx on booking.booking (customer_id, starts_at desc) where not hidden_by_customer;
