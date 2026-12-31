alter table booking.booking add column confirmed_at timestamptz;

create index booking_accepted_start_idx on booking.booking (starts_at) where status = 'ACCEPTED';

create table booking.booking_reminder (
    booking_id uuid not null references booking.booking (id) on delete cascade,
    reminder text not null,
    starts_at timestamptz not null,
    business_id uuid not null,
    sent_at timestamptz not null,
    primary key (booking_id, reminder, starts_at)
);

create table booking.booking_day_summary (
    location_id uuid not null,
    day date not null,
    business_id uuid not null,
    sent_at timestamptz not null,
    primary key (location_id, day)
);

create table booking.reminders_switched_off (
    customer_id uuid primary key,
    switched_off_at timestamptz not null
);

alter table booking.booking_reminder enable row level security;
alter table booking.booking_reminder force row level security;
create policy booking_reminder_tenant_isolation on booking.booking_reminder
    using (business_id = nullif(current_setting('app.current_business_id', true), '')::uuid)
    with check (business_id = nullif(current_setting('app.current_business_id', true), '')::uuid);

alter table booking.booking_day_summary enable row level security;
alter table booking.booking_day_summary force row level security;
create policy booking_day_summary_tenant_isolation on booking.booking_day_summary
    using (business_id = nullif(current_setting('app.current_business_id', true), '')::uuid)
    with check (business_id = nullif(current_setting('app.current_business_id', true), '')::uuid);

alter table booking.reminders_switched_off enable row level security;
alter table booking.reminders_switched_off force row level security;
create policy reminders_switched_off_customer_isolation on booking.reminders_switched_off
    using (customer_id = nullif(current_setting('app.customer_id', true), '')::uuid)
    with check (customer_id = nullif(current_setting('app.customer_id', true), '')::uuid);

grant select, insert, delete on booking.reminders_switched_off to amansi_app;
grant select, delete on booking.reminders_switched_off to amansi_admin;
grant select, insert on booking.booking_reminder, booking.booking_day_summary to amansi_admin;
