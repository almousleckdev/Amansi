create table driveridentity.driver_document_expiry (
    driver_id uuid not null,
    document_type text not null,
    expires_on date not null,
    updated_at timestamptz not null,
    primary key (driver_id, document_type)
);

grant select, insert, update, delete on driveridentity.driver_document_expiry to amansi_app;
grant select, delete on driveridentity.driver_document_expiry to amansi_admin;
