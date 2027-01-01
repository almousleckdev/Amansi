alter table promotions.promotion drop constraint promotion_kind_check;

alter table promotions.promotion
    add constraint promotion_kind_check check (kind in ('PERCENTAGE', 'FIXED', 'ONE_FREE', 'SET_PRICE')),
    add constraint promotion_one_free check (kind <> 'ONE_FREE' or (value = 1 and selection <> 'MENU')),
    add constraint promotion_set_menu check (kind <> 'SET_PRICE' or selection = 'DISHES');
