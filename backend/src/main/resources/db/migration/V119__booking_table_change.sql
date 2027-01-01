alter table booking.booking_table add column moved_at timestamptz;

alter table chat.message drop constraint message_kind_check;
alter table chat.message add constraint message_kind_check
    check (kind in ('TEXT', 'IMAGE', 'VOICE', 'CALL', 'TABLE_CHANGED'));

grant select on vendormanagement.dining_table to amansi_admin;
