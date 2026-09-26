alter table vendormanagement.location
    add column geo_point geography(Point, 4326)
    generated always as (st_setsrid(st_makepoint(longitude, latitude), 4326)::geography) stored;

create index location_geo_point_idx on vendormanagement.location using gist (geo_point);

create policy business_storefront_read on vendormanagement.business
    for select
    using (current_setting('app.storefront', true) = 'on' and status = 'ACTIVE');

create policy location_storefront_read on vendormanagement.location
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from vendormanagement.business b
            where b.id = location.business_id and b.status = 'ACTIVE')
    );

create policy location_opening_hours_storefront_read on vendormanagement.location_opening_hours
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from vendormanagement.location l
            where l.id = location_opening_hours.location_id and l.business_id = location_opening_hours.business_id)
    );

create policy product_storefront_read on catalog.product
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and status = 'ACTIVE'
        and exists (
            select 1 from vendormanagement.business b
            where b.id = product.business_id and b.status = 'ACTIVE')
    );

create policy option_group_storefront_read on catalog.option_group
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from catalog.product p
            where p.id = option_group.product_id and p.business_id = option_group.business_id)
    );

create policy option_storefront_read on catalog.option
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from catalog.option_group g
            where g.id = option.option_group_id and g.business_id = option.business_id)
    );

create policy product_image_storefront_read on catalog.product_image
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from catalog.product p
            where p.id = product_image.product_id and p.business_id = product_image.business_id)
    );

create policy menu_group_storefront_read on catalog.menu_group
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from vendormanagement.business b
            where b.id = menu_group.business_id and b.status = 'ACTIVE')
    );

create policy menu_group_product_storefront_read on catalog.menu_group_product
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from catalog.menu_group m
            where m.id = menu_group_product.menu_group_id and m.business_id = menu_group_product.business_id)
    );
