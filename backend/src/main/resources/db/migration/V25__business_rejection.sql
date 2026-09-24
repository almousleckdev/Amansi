alter table vendormanagement.business add column rejection_reason text;

insert into platformadmin.role_permission (role_id, permission)
select role_id, 'BUSINESS_REJECT'
from platformadmin.role_permission
where permission = 'BUSINESS_APPROVE'
on conflict do nothing;
