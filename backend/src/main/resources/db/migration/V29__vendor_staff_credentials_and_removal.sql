alter table vendormanagement.vendor_staff_account add column must_change_password boolean not null default false;

alter table vendormanagement.vendor_staff_account add column removed boolean not null default false;

create unique index vendor_staff_account_phone_number_idx
    on vendormanagement.vendor_staff_account (phone_number)
    where not removed;
