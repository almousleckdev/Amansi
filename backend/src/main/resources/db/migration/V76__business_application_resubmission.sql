alter table vendormanagement.business
    add column resubmission_allowed boolean not null default true,
    add column resubmission_count integer not null default 0;
