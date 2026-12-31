alter table booking.booking
    add column attendance text check (attendance in ('ARRIVED', 'NO_SHOW')),
    add column attendance_marked_at timestamptz,
    add column attendance_marked_by uuid,
    add column left_at timestamptz,
    add column unanswered boolean not null default false,
    add column requested_at timestamptz not null default now(),
    add column restaurant_reminded_at timestamptz,
    add constraint booking_attendance_is_complete check (
        (attendance is null) = (attendance_marked_at is null)
        and (attendance is null) = (attendance_marked_by is null)
        and (left_at is null or attendance = 'ARRIVED')),
    add constraint booking_unanswered_is_declined check (not unanswered or status = 'DECLINED');

create index booking_waiting_idx on booking.booking (requested_at) where status = 'PENDING';

update booking.booking set contact_phone = '+99900000000000' where contact_phone = '';
