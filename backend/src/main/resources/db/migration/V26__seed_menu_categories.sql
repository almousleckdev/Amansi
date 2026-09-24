insert into platformadmin.category (id, kind, name, display_order, status, created_at)
select gen_random_uuid(), 'MENU', v.name, v.display_order, 'ACTIVE', now()
from (values
    ('Starters', 1),
    ('Main Dishes', 2),
    ('Sides', 3),
    ('Salads', 4),
    ('Sandwiches & Burgers', 5),
    ('Pizza', 6),
    ('Grills', 7),
    ('Desserts', 8),
    ('Beverages', 9)
) as v(name, display_order)
where not exists (
    select 1 from platformadmin.category c where c.kind = 'MENU' and c.name = v.name
);
