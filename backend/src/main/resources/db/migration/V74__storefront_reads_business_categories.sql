create policy business_category_storefront_read on vendormanagement.business_category
    for select
    using (
        current_setting('app.storefront', true) = 'on'
        and exists (
            select 1 from vendormanagement.business b
            where b.id = business_category.business_id and b.status = 'ACTIVE')
    );
