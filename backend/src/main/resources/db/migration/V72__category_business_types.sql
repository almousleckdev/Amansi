create table platformadmin.category_business_type (
    category_id uuid not null references platformadmin.category(id) on delete cascade,
    business_type text not null,
    primary key (category_id, business_type)
);

grant select, insert, update, delete on platformadmin.category_business_type to amansi_app;
grant select, insert, update, delete on platformadmin.category_business_type to amansi_admin;

insert into platformadmin.category_business_type (category_id, business_type)
select c.id, m.business_type
from platformadmin.category c
join (values
    ('food-and-dining', 'RESTAURANT'),
    ('food-and-dining', 'FAST_FOOD'),
    ('food-and-dining', 'FOOD_TRUCK'),
    ('food-and-dining', 'DESSERT_SHOP'),
    ('coffee-and-tea', 'COFFEE_SHOP'),
    ('coffee-and-tea', 'DESSERT_SHOP'),
    ('bakery-and-pastries', 'BAKERY_PATISSERIE'),
    ('bakery-and-pastries', 'COFFEE_SHOP')
) as m(slug, business_type) on m.slug = c.slug;
