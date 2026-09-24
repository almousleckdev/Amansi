alter table vendormanagement.business add column description text;

alter table vendormanagement.vendor_staff_account add column active boolean not null default true;
