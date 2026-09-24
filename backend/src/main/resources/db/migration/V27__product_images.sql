create table catalog.product_image (
    id uuid primary key,
    business_id uuid not null,
    product_id uuid not null references catalog.product (id),
    url text not null,
    position integer not null
);

create index product_image_business_id_idx on catalog.product_image (business_id);
create index product_image_product_id_idx on catalog.product_image (product_id);

alter table catalog.product_image enable row level security;
alter table catalog.product_image force row level security;

create policy product_image_isolation on catalog.product_image
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

grant select, insert, update, delete on catalog.product_image to amansi_app;
grant select, insert, update, delete on catalog.product_image to amansi_admin;

insert into catalog.product_image (id, business_id, product_id, url, position)
select gen_random_uuid(), business_id, id, image_url, 0
from catalog.product
where image_url is not null;

alter table catalog.product drop column image_url;
