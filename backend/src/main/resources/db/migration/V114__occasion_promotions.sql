alter table promotions.promotion no force row level security;
alter table promotions.coupon no force row level security;

update promotions.promotion set status = 'DRAFT', updated_at = now() where status = 'PENDING_APPROVAL';
update promotions.coupon set status = 'DRAFT', updated_at = now() where status = 'PENDING_APPROVAL';

alter table promotions.promotion force row level security;
alter table promotions.coupon force row level security;

alter table promotions.promotion
    add column pause_reason text check (pause_reason is null or char_length(pause_reason) <= 500),
    add column occasion text not null default 'OTHER' check (occasion in (
        'OPENING', 'NEW_DISH', 'NEW_ADDRESS', 'ANNIVERSARY', 'FEAST', 'QUIET_HOURS', 'MATCH_NIGHT', 'FESTIVAL', 'OTHER')),
    add column selection text not null default 'MENU' check (selection in ('MENU', 'GROUPS', 'DISHES')),
    add column active_days text[] check (active_days is null or (cardinality(active_days) between 1 and 7 and active_days <@ array[
        'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'])),
    add column active_from time,
    add column active_until time,
    add constraint promotion_dishes_by_restaurant check (selection = 'MENU' or owner = 'VENDOR'),
    add constraint promotion_dishes_without_cap check (selection = 'MENU' or max_discount_minor_units is null),
    add constraint promotion_hours_complete check (
        (active_from is null) = (active_until is null)
        and (active_from is null or active_from <> active_until)
        and (active_from is null or active_days is not null));

alter table promotions.coupon
    add column pause_reason text check (pause_reason is null or char_length(pause_reason) <= 500);

create table promotions.promotion_item (
    promotion_id uuid not null references promotions.promotion (id) on delete cascade,
    business_id uuid not null,
    item_id uuid not null,
    primary key (promotion_id, item_id)
);

create index promotion_item_business_idx on promotions.promotion_item (business_id);

alter table promotions.promotion_item enable row level security;
alter table promotions.promotion_item force row level security;

create policy promotion_item_tenant_isolation on promotions.promotion_item
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

grant select, insert, delete on promotions.promotion_item to amansi_app, amansi_admin;

alter table promotions.promotion_application
    add column food_subtotal_minor_units bigint check (food_subtotal_minor_units is null or food_subtotal_minor_units >= 0),
    add column first_at_restaurant boolean;

alter table cartordering.order_line
    add column discount_minor_units bigint not null default 0,
    add column promotion_id uuid,
    add constraint order_line_discount_fits check (discount_minor_units between 0 and line_total_minor_units),
    add constraint order_line_discount_has_a_promotion check ((discount_minor_units = 0) = (promotion_id is null));

alter table catalog.product add column price_raised_at timestamptz;
