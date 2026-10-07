insert into platformadmin.category_business_type (category_id, business_type)
select c.id, m.business_type
from platformadmin.category c
join (values
    ('groceries', 'GROCERY_STORE'),
    ('fresh-food', 'FRESH_MARKET'),
    ('flowers-and-gifts', 'FLORIST_GIFT_SHOP')
) as m(slug, business_type) on m.slug = c.slug
on conflict do nothing;
