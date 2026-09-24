alter table customeridentity.customer_account
    add column status varchar(20) not null default 'ACTIVE',
    add column status_reason text,
    add column status_changed_at timestamptz;

alter table customeridentity.customer_account
    add constraint customer_account_status_check check (status in ('ACTIVE', 'BLOCKED', 'DELETED'));

create index customer_account_status_idx on customeridentity.customer_account (status);
