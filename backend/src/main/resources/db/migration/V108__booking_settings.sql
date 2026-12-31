create table vendormanagement.booking_settings (
    location_id uuid primary key references vendormanagement.location (id),
    business_id uuid not null,
    accepts_bookings boolean not null,
    visit_minutes integer not null check (visit_minutes between 60 and 240 and visit_minutes % 30 = 0),
    min_notice_hours integer not null check (min_notice_hours between 2 and 48),
    largest_party integer not null check (largest_party between 1 and 20)
);

create index booking_settings_business_id_idx on vendormanagement.booking_settings (business_id);

create table vendormanagement.booking_closed_day (
    location_id uuid not null references vendormanagement.location (id),
    business_id uuid not null,
    closed_on date not null,
    primary key (location_id, closed_on)
);

create index booking_closed_day_business_id_idx on vendormanagement.booking_closed_day (business_id);

alter table vendormanagement.booking_settings enable row level security;
alter table vendormanagement.booking_settings force row level security;
alter table vendormanagement.booking_closed_day enable row level security;
alter table vendormanagement.booking_closed_day force row level security;

create policy booking_settings_isolation on vendormanagement.booking_settings
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy booking_closed_day_isolation on vendormanagement.booking_closed_day
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy booking_settings_storefront_read on vendormanagement.booking_settings
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from vendormanagement.location l
            where l.id = booking_settings.location_id and l.business_id = booking_settings.business_id)
    );

create policy booking_closed_day_storefront_read on vendormanagement.booking_closed_day
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from vendormanagement.location l
            where l.id = booking_closed_day.location_id and l.business_id = booking_closed_day.business_id)
    );

grant select, insert, update, delete on vendormanagement.booking_settings, vendormanagement.booking_closed_day to amansi_app;
