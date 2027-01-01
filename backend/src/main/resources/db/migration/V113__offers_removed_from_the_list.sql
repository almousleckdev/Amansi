alter table promotions.promotion add column removed_at timestamptz;
alter table promotions.coupon add column removed_at timestamptz;
alter table promotions.campaign add column removed_at timestamptz;

alter table promotions.promotion add constraint promotion_removed_once_ended check (removed_at is null or status = 'ENDED');
alter table promotions.coupon add constraint coupon_removed_once_ended check (removed_at is null or status = 'ENDED');
alter table promotions.campaign add constraint campaign_removed_once_ended check (removed_at is null or status = 'ENDED');
