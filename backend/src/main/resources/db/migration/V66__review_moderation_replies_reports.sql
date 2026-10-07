alter table reviews.review
    add column hidden_at timestamptz,
    add column hidden_by uuid,
    add column hidden_reason text check (hidden_reason is null or char_length(hidden_reason) between 1 and 500),
    add constraint review_hidden_consistent check ((hidden_at is null) = (hidden_reason is null));

create index review_hidden_idx on reviews.review (hidden_at) where hidden_at is not null;

create table reviews.review_reply (
    review_id uuid primary key references reviews.review (id),
    business_id uuid not null,
    body text not null check (char_length(body) between 1 and 1000),
    replied_by uuid not null,
    replied_at timestamptz not null,
    updated_at timestamptz not null
);

create index review_reply_business_idx on reviews.review_reply (business_id);

create table reviews.review_report (
    id uuid primary key,
    review_id uuid not null references reviews.review (id),
    business_id uuid not null,
    reporter_type text not null check (reporter_type in ('VENDOR', 'CUSTOMER')),
    reporter_id uuid not null,
    reason text not null check (reason in ('SPAM', 'OFFENSIVE', 'FAKE', 'PRIVACY', 'OTHER')),
    details text check (details is null or char_length(details) <= 500),
    status text not null check (status in ('OPEN', 'RESOLVED', 'DISMISSED')),
    created_at timestamptz not null,
    resolved_at timestamptz,
    resolved_by uuid,
    resolution_note text check (resolution_note is null or char_length(resolution_note) <= 500),
    unique (review_id, reporter_type, reporter_id),
    check ((status = 'OPEN') = (resolved_at is null))
);

create index review_report_status_idx on reviews.review_report (status, created_at);
create index review_report_business_idx on reviews.review_report (business_id);

alter table reviews.review_reply enable row level security;
alter table reviews.review_reply force row level security;
alter table reviews.review_report enable row level security;
alter table reviews.review_report force row level security;

create policy review_reply_tenant_isolation on reviews.review_reply
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

create policy review_reply_storefront_read on reviews.review_reply
    for select
    using (current_setting('app.storefront', true) = 'on');

create policy review_report_tenant_isolation on reviews.review_report
    using (
        case
            when current_setting('app.current_business_id', true) = '' then false
            else business_id = current_setting('app.current_business_id', true)::uuid
        end
    );

grant select, insert, update on reviews.review_reply to amansi_app;
grant select, insert on reviews.review_report to amansi_app;
grant select on reviews.review_reply to amansi_admin;
grant select, update on reviews.review_report to amansi_admin;
grant select, insert, update on reviews.review_reply to amansi_admin;
grant insert on reviews.review_report to amansi_admin;
grant update on reviews.review to amansi_admin;
