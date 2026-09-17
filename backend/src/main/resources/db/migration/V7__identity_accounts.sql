create table customeridentity.customer_account (
    id uuid primary key,
    phone_number varchar(20) unique,
    phone_verified boolean not null default false,
    google_subject varchar(255) unique,
    apple_subject varchar(255) unique,
    created_at timestamptz not null default now()
);

create table driveridentity.driver_account (
    id uuid primary key,
    phone_number varchar(20) unique not null,
    status varchar(20) not null default 'PENDING_APPROVAL',
    created_at timestamptz not null default now()
);

grant select, insert, update, delete on customeridentity.customer_account to amansi_app;
grant select, insert, update, delete on driveridentity.driver_account to amansi_app;
