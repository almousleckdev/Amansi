alter table vendormanagement.business rename column vertical to business_type;

create table platformadmin.category_recommended_business_type (
    category_id uuid not null references platformadmin.category(id),
    business_type text not null,
    primary key (category_id, business_type)
);

grant select, insert, update, delete on platformadmin.category_recommended_business_type to amansi_app;

create table platformadmin.category_suggestion (
    id uuid primary key,
    kind text not null,
    suggested_name text not null,
    business_id uuid not null,
    status text not null,
    resulting_category_id uuid references platformadmin.category(id),
    review_note text,
    created_at timestamptz not null,
    reviewed_at timestamptz
);

create index category_suggestion_status_idx on platformadmin.category_suggestion (status);

grant select, insert, update, delete on platformadmin.category_suggestion to amansi_app;

drop table if exists vendormanagement.category_suggestion;
