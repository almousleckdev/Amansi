alter table vendormanagement.location
    add column booking_capacity_per_slot integer not null default 0 check (booking_capacity_per_slot between 0 and 500);
