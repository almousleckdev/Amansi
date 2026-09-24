grant select, insert, update, delete on platformadmin.category_recommended_business_type to amansi_admin;
grant select, insert, update on platformadmin.category_suggestion to amansi_admin;

insert into platformadmin.category (id, kind, name, display_order, status, created_at)
select gen_random_uuid(), 'CUISINE', v.name, v.display_order, 'ACTIVE', now()
from (values
    ('Fast Food', 1),
    ('African Food', 2),
    ('Asian Food', 3),
    ('Middle Eastern Food', 4),
    ('European Food', 5),
    ('Breakfast & Bakery', 6),
    ('Desserts', 7),
    ('Drinks', 8),
    ('Coffee & Tea', 9),
    ('Healthy Food', 10)
) as v(name, display_order);

insert into platformadmin.category_recommended_business_type (category_id, business_type)
select c.id, m.business_type
from platformadmin.category c
join (values
    ('African Food', 'RESTAURANT'),
    ('Asian Food', 'RESTAURANT'),
    ('Middle Eastern Food', 'RESTAURANT'),
    ('European Food', 'RESTAURANT'),
    ('Healthy Food', 'RESTAURANT'),
    ('Drinks', 'RESTAURANT'),
    ('Desserts', 'RESTAURANT'),
    ('Fast Food', 'FAST_FOOD'),
    ('Drinks', 'FAST_FOOD'),
    ('Desserts', 'FAST_FOOD'),
    ('Coffee & Tea', 'COFFEE_SHOP'),
    ('Breakfast & Bakery', 'COFFEE_SHOP'),
    ('Desserts', 'COFFEE_SHOP'),
    ('Drinks', 'COFFEE_SHOP'),
    ('Breakfast & Bakery', 'BAKERY_PATISSERIE'),
    ('Desserts', 'BAKERY_PATISSERIE'),
    ('Coffee & Tea', 'BAKERY_PATISSERIE'),
    ('Drinks', 'BAKERY_PATISSERIE'),
    ('Desserts', 'DESSERT_SHOP'),
    ('Drinks', 'DESSERT_SHOP'),
    ('Coffee & Tea', 'DESSERT_SHOP'),
    ('Fast Food', 'FOOD_TRUCK'),
    ('African Food', 'FOOD_TRUCK'),
    ('Asian Food', 'FOOD_TRUCK'),
    ('Drinks', 'FOOD_TRUCK')
) as m(name, business_type) on m.name = c.name
where c.kind = 'CUISINE';

create table vendormanagement.business_category (
    business_id uuid not null,
    category_id uuid not null,
    primary key (business_id, category_id)
);

alter table vendormanagement.business_category enable row level security;
alter table vendormanagement.business_category force row level security;

create policy business_category_isolation on vendormanagement.business_category
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

grant select, insert, update, delete on vendormanagement.business_category to amansi_app;
grant select, insert, update, delete on vendormanagement.business_category to amansi_admin;
