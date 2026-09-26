create table addressesgeo.customer_address (
    id uuid primary key,
    customer_id uuid not null,
    label text not null,
    latitude double precision not null,
    longitude double precision not null,
    landmark text not null,
    delivery_note text,
    is_default boolean not null,
    created_at timestamptz not null,
    updated_at timestamptz not null
);

create index customer_address_customer_id_idx on addressesgeo.customer_address (customer_id);

create unique index customer_address_one_default_idx
    on addressesgeo.customer_address (customer_id)
    where is_default;

grant select, insert, update, delete on addressesgeo.customer_address to amansi_app;
