alter table vendormanagement.business
    add column business_phone_number text not null,
    add column business_email text not null,
    add column certificate_document_url text;

alter table vendormanagement.vendor_staff_account
    alter column business_id drop not null,
    add column password_hash text,
    add column owner_full_name text,
    add column owner_id_document_type text,
    add column owner_id_front_url text,
    add column owner_id_back_url text;

create table vendormanagement.category_suggestion (
    id uuid primary key,
    business_id uuid not null,
    suggested_text text not null,
    created_at timestamptz not null
);

create index category_suggestion_business_id_idx on vendormanagement.category_suggestion (business_id);

alter table vendormanagement.category_suggestion enable row level security;
alter table vendormanagement.category_suggestion force row level security;

create policy category_suggestion_isolation on vendormanagement.category_suggestion
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

grant select, insert, update, delete on vendormanagement.category_suggestion to amansi_app;
grant select, insert, update, delete on vendormanagement.category_suggestion to amansi_admin;
