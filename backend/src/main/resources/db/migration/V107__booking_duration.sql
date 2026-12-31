alter table booking.booking
    add column duration_minutes integer not null default 120
        check (duration_minutes between 60 and 240 and duration_minutes % 30 = 0);

create index booking_location_starts_idx on booking.booking (location_id, starts_at) where status = 'ACCEPTED';
drop index booking.booking_location_slot_idx;
