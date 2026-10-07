create table reviews.platform_feedback (
    id uuid primary key,
    author_type text not null check (author_type in ('CUSTOMER', 'VENDOR', 'DRIVER')),
    author_id uuid not null,
    business_id uuid,
    author_label text,
    kind text not null check (kind in ('REVIEW', 'ISSUE', 'IMPROVEMENT')),
    topic text not null check (topic in ('APP', 'ORDERS', 'DELIVERY', 'PAYMENTS', 'ACCOUNT', 'OTHER')),
    rating smallint check (rating between 1 and 5),
    message text check (message is null or char_length(message) between 1 and 1000),
    status text not null check (status in ('OPEN', 'RESOLVED', 'DISMISSED')),
    created_at timestamptz not null,
    resolved_at timestamptz,
    resolved_by uuid,
    resolution_note text check (resolution_note is null or char_length(resolution_note) <= 500),
    check ((kind = 'REVIEW') = (rating is not null)),
    check (kind = 'REVIEW' or message is not null),
    check ((author_type = 'VENDOR') = (business_id is not null)),
    check ((status = 'OPEN') = (resolved_at is null))
);

create index platform_feedback_queue_idx on reviews.platform_feedback (kind, status, created_at desc);
create index platform_feedback_author_idx on reviews.platform_feedback (author_type, author_id);

grant select, insert on reviews.platform_feedback to amansi_app;
grant select, insert, update on reviews.platform_feedback to amansi_admin;
