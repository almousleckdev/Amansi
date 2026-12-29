create table deliverydispatch.arrival_proof (
    delivery_task_id uuid primary key references deliverydispatch.delivery_task (id),
    business_id uuid not null,
    driver_id uuid not null,
    photo_reference text not null,
    distance_meters bigint,
    recorded_at timestamptz not null
);

grant select, insert on deliverydispatch.arrival_proof to amansi_app;
grant select, delete on deliverydispatch.arrival_proof to amansi_admin;

create index driver_profile_national_id_idx
    on driveridentity.driver_profile (upper(regexp_replace(national_id_number, '[^[:alnum:]]', '', 'g')));
create index driver_profile_plate_idx
    on driveridentity.driver_profile (upper(regexp_replace(vehicle_plate_number, '[^[:alnum:]]', '', 'g')));
create index business_phone_number_idx on vendormanagement.business (business_phone_number);
