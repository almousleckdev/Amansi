alter table booking.booking
    alter column customer_id drop not null,
    add column added_by uuid,
    add column guest_name text check (guest_name is null or char_length(guest_name) between 1 and 80),
    add column request_id uuid,
    add constraint booking_comes_from_a_customer_or_the_restaurant check (
        (customer_id is null) = (added_by is not null)
        and (added_by is null) = (request_id is null)
        and (guest_name is null or added_by is not null));

create unique index booking_request_idx on booking.booking (business_id, request_id) where request_id is not null;
create index booking_guest_to_erase_idx on booking.booking (starts_at) where guest_name is not null;
