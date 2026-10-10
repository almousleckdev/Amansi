create table wishlist.item (
    customer_id uuid not null,
    business_id uuid not null,
    created_at timestamptz not null,
    primary key (customer_id, business_id)
);

create index wishlist_item_customer_idx on wishlist.item (customer_id, created_at desc);

grant select, insert, delete on wishlist.item to amansi_app;
