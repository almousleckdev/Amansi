delete from platformadmin.category c
where c.slug in ('pharmacy', 'personal-care', 'baby-care')
  and not exists (select 1 from vendormanagement.business_category b where b.category_id = c.id);

delete from platformadmin.category c
where c.slug in ('pharmacy-and-health', 'convenience')
  and not exists (select 1 from platformadmin.category child where child.parent_id = c.id)
  and not exists (select 1 from vendormanagement.business_category b where b.category_id = c.id);

insert into platformadmin.category (id, parent_id, name, slug, display_order, status, created_at, updated_at)
select gen_random_uuid(), parent.id, v.name, v.slug, v.display_order, 'ACTIVE', now(), now()
from (values
    ('food-and-dining', 'Burgers', 'burgers', 40),
    ('food-and-dining', 'Sandwiches & Wraps', 'sandwiches-and-wraps', 41),
    ('food-and-dining', 'Shawarma', 'shawarma', 42),
    ('food-and-dining', 'Seafood', 'seafood', 43),
    ('food-and-dining', 'Salads', 'salads', 44),
    ('food-and-dining', 'Ice Cream', 'ice-cream', 45),
    ('food-and-dining', 'Drinks', 'drinks', 46),
    ('groceries', 'Rice, Oil & Staples', 'rice-oil-and-staples', 40),
    ('groceries', 'Spices & Condiments', 'spices-and-condiments', 41),
    ('fresh-food', 'Dairy & Eggs', 'dairy-and-eggs', 40)
) as v(parent_slug, name, slug, display_order)
join platformadmin.category parent on parent.slug = v.parent_slug and parent.parent_id is null
where not exists (select 1 from platformadmin.category c where c.slug = v.slug);
