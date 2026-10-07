alter table platformadmin.category_suggestion drop constraint category_suggestion_resulting_category_id_fkey;

create table platformadmin.product_category (
    id uuid primary key,
    name text not null,
    display_order integer not null,
    status text not null,
    created_at timestamptz not null,
    logo_url text
);

insert into platformadmin.product_category (id, name, display_order, status, created_at, logo_url)
select id, name, display_order, status, created_at, logo_url
from platformadmin.category
where kind = 'MENU';

grant select, insert, update on platformadmin.product_category to amansi_app;
grant select, insert, update on platformadmin.product_category to amansi_admin;

delete from platformadmin.category where kind = 'MENU';

update platformadmin.category_suggestion
set resulting_category_id = null
where resulting_category_id in (select id from platformadmin.category where kind in ('DIETARY', 'TAG'));

delete from vendormanagement.business_category
where category_id in (select id from platformadmin.category where kind in ('DIETARY', 'TAG'));

delete from platformadmin.category where kind in ('DIETARY', 'TAG');

delete from platformadmin.category_suggestion where kind in ('DIETARY', 'TAG');
update platformadmin.category_suggestion set kind = 'BUSINESS' where kind = 'CUISINE';
update platformadmin.category_suggestion set kind = 'PRODUCT' where kind = 'MENU';

drop table platformadmin.category_recommended_business_type;

alter table platformadmin.category rename column logo_url to icon_url;

alter table platformadmin.category
    add column parent_id uuid references platformadmin.category(id),
    add column slug text,
    add column description text,
    add column image_url text,
    add column updated_at timestamptz;

update platformadmin.category set updated_at = created_at;

update platformadmin.category
set slug = trim(both '-' from regexp_replace(lower(replace(name, '&', 'and')), '[^a-z0-9]+', '-', 'g'));

alter table platformadmin.category
    alter column slug set not null,
    alter column updated_at set not null,
    add constraint category_not_own_parent check (parent_id is null or parent_id <> id);

alter table platformadmin.category drop column kind;

create unique index category_slug_uq on platformadmin.category (slug);
create index category_parent_idx on platformadmin.category (parent_id);

insert into platformadmin.category (id, parent_id, name, slug, display_order, status, created_at, updated_at)
select gen_random_uuid(), null, v.name, v.slug, v.display_order, 'ACTIVE', now(), now()
from (values
    ('Food & Dining', 'food-and-dining', 1),
    ('Coffee & Tea', 'coffee-and-tea', 2),
    ('Groceries', 'groceries', 3),
    ('Fresh Food', 'fresh-food', 4),
    ('Bakery & Pastries', 'bakery-and-pastries', 5),
    ('Flowers & Gifts', 'flowers-and-gifts', 6),
    ('Convenience', 'convenience', 7),
    ('Pharmacy & Health', 'pharmacy-and-health', 8)
) as v(name, slug, display_order)
where not exists (select 1 from platformadmin.category c where c.slug = v.slug);

update platformadmin.category
set display_order = 2
where slug = 'coffee-and-tea';

update platformadmin.category child
set parent_id = parent.id
from platformadmin.category parent
where child.parent_id is null
  and parent.parent_id is null
  and parent.slug = 'food-and-dining'
  and child.slug in (
      'fast-food', 'african-food', 'asian-food', 'middle-eastern-food', 'european-food', 'healthy-food', 'desserts');

update platformadmin.category child
set parent_id = parent.id
from platformadmin.category parent
where child.parent_id is null
  and parent.parent_id is null
  and parent.slug = 'coffee-and-tea'
  and child.slug = 'drinks';

update platformadmin.category child
set parent_id = parent.id
from platformadmin.category parent
where child.parent_id is null
  and parent.parent_id is null
  and parent.slug = 'bakery-and-pastries'
  and child.slug = 'breakfast-and-bakery';

update platformadmin.category child
set parent_id = parent.id
from platformadmin.category parent
where child.parent_id is null
  and parent.parent_id is null
  and parent.slug = 'food-and-dining'
  and child.slug not in (
      'food-and-dining', 'coffee-and-tea', 'groceries', 'fresh-food', 'bakery-and-pastries', 'flowers-and-gifts',
      'convenience', 'pharmacy-and-health');

insert into platformadmin.category (id, parent_id, name, slug, display_order, status, created_at, updated_at)
select gen_random_uuid(), parent.id, v.name, v.slug, v.display_order, 'ACTIVE', now(), now()
from (values
    ('food-and-dining', 'Restaurant', 'restaurant', 20),
    ('food-and-dining', 'Fast Food', 'fast-food', 21),
    ('food-and-dining', 'African Food', 'african-food', 22),
    ('food-and-dining', 'Pizza', 'pizza', 23),
    ('food-and-dining', 'Local Cuisine', 'local-cuisine', 24),
    ('food-and-dining', 'Grill & BBQ', 'grill-and-bbq', 25),
    ('food-and-dining', 'Breakfast', 'breakfast', 26),
    ('food-and-dining', 'Healthy Food', 'healthy-food', 27),
    ('food-and-dining', 'Desserts', 'desserts', 28),
    ('food-and-dining', 'Asian Food', 'asian-food', 29),
    ('food-and-dining', 'Middle Eastern Food', 'middle-eastern-food', 30),
    ('food-and-dining', 'European Food', 'european-food', 31),
    ('pharmacy-and-health', 'Pharmacy', 'pharmacy', 1),
    ('pharmacy-and-health', 'Personal Care', 'personal-care', 2),
    ('pharmacy-and-health', 'Baby Care', 'baby-care', 3),
    ('coffee-and-tea', 'Coffee', 'coffee', 1),
    ('coffee-and-tea', 'Tea', 'tea', 2),
    ('coffee-and-tea', 'Bubble Tea', 'bubble-tea', 3),
    ('coffee-and-tea', 'Juice', 'juice', 4),
    ('coffee-and-tea', 'Smoothies', 'smoothies', 5),
    ('groceries', 'Supermarket', 'supermarket', 1),
    ('groceries', 'Mini Market', 'mini-market', 2),
    ('groceries', 'Beverages', 'beverages', 3),
    ('groceries', 'Snacks', 'snacks', 4),
    ('groceries', 'Household', 'household', 5),
    ('fresh-food', 'Meat', 'meat', 1),
    ('fresh-food', 'Fish', 'fish', 2),
    ('fresh-food', 'Fruits', 'fruits', 3),
    ('fresh-food', 'Vegetables', 'vegetables', 4),
    ('bakery-and-pastries', 'Cakes', 'cakes', 1),
    ('bakery-and-pastries', 'Bread', 'bread', 2),
    ('bakery-and-pastries', 'Croissants', 'croissants', 3),
    ('bakery-and-pastries', 'Pastries', 'pastries', 4),
    ('flowers-and-gifts', 'Flowers', 'flowers', 1),
    ('flowers-and-gifts', 'Bouquets', 'bouquets', 2),
    ('flowers-and-gifts', 'Gifts', 'gifts', 3),
    ('flowers-and-gifts', 'Occasions', 'occasions', 4)
) as v(parent_slug, name, slug, display_order)
join platformadmin.category parent on parent.slug = v.parent_slug and parent.parent_id is null
where not exists (select 1 from platformadmin.category c where c.slug = v.slug);

alter table vendormanagement.business_category add column is_primary boolean not null default false;

create unique index business_category_one_primary_uq
    on vendormanagement.business_category (business_id) where is_primary;

grant delete on platformadmin.category to amansi_app;
grant delete on platformadmin.category to amansi_admin;
