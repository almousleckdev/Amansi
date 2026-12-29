alter table driveridentity.driver_profile
    add column date_of_birth date,
    add column work_type varchar(20),
    add column gender varchar(20),
    add column health_certificate_url text;
