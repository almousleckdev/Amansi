alter table driveridentity.driver_account
    add column availability text not null default 'OFFLINE'
        check (availability in ('OFFLINE', 'ONLINE_AVAILABLE', 'ON_DELIVERY'));

alter table driveridentity.driver_account
    add constraint driver_account_online_requires_approval
        check (availability <> 'ONLINE_AVAILABLE' or status = 'APPROVED');
