alter table vendormanagement.location add column address text not null;

alter table vendormanagement.business add column logo_url text;

create table vendormanagement.location_opening_hours (
    location_id uuid not null,
    business_id uuid not null,
    day_of_week text not null,
    opens_at time not null,
    closes_at time not null,
    primary key (location_id, day_of_week)
);

create index location_opening_hours_business_id_idx on vendormanagement.location_opening_hours (business_id);

alter table vendormanagement.location_opening_hours enable row level security;
alter table vendormanagement.location_opening_hours force row level security;

create policy location_opening_hours_isolation on vendormanagement.location_opening_hours
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

grant select, insert, update, delete on vendormanagement.location_opening_hours to amansi_app;
grant select, insert, update, delete on vendormanagement.location_opening_hours to amansi_admin;

insert into platformadmin.category_recommended_business_type (category_id, business_type)
select c.id, 'RESTAURANT'
from platformadmin.category c
where c.kind = 'CUISINE'
  and c.name in ('Fast Food', 'Breakfast & Bakery', 'Coffee & Tea')
on conflict do nothing;
