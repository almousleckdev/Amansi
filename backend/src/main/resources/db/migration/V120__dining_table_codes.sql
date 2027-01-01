alter table vendormanagement.dining_table add column code text;

update vendormanagement.dining_table
set code = left(replace(gen_random_uuid()::text, '-', ''), 12) || left(replace(gen_random_uuid()::text, '-', ''), 12);

alter table vendormanagement.dining_table alter column code set not null;
alter table vendormanagement.dining_table
    add constraint dining_table_code_check check (code ~ '^[0-9a-f]{24}$');

create unique index dining_table_code_idx on vendormanagement.dining_table (code);
