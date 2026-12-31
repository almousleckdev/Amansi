alter table promotions.promotion add column paused_by_platform boolean not null default false;
alter table promotions.coupon add column paused_by_platform boolean not null default false;
