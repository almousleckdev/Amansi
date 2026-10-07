alter table driveridentity.driver_account
    add column resubmission_allowed boolean not null default true,
    add column resubmission_count integer not null default 0;

update driveridentity.driver_profile profile
set submitted = false, submitted_at = null
from driveridentity.driver_account account
where account.id = profile.driver_account_id
  and account.status = 'REJECTED';
