create table chat.conversation (
    id uuid primary key,
    kind text not null check (kind in ('CUSTOMER_VENDOR', 'VENDOR_RIDER', 'CUSTOMER_RIDER', 'SUPPORT')),
    order_id uuid,
    order_reference text,
    business_id uuid,
    party_a_role text not null check (party_a_role in ('CUSTOMER', 'VENDOR', 'RIDER')),
    party_a_id uuid not null,
    party_b_role text not null check (party_b_role in ('VENDOR', 'RIDER', 'SUPPORT')),
    party_b_id uuid not null,
    status text not null check (status in ('ACTIVE', 'SUSPENDED')),
    last_sequence bigint not null default 0,
    last_message_at timestamptz,
    created_at timestamptz not null,
    suspended_at timestamptz,
    check ((kind = 'SUPPORT') = (order_id is null))
);

create unique index conversation_order_pair_idx
    on chat.conversation (order_id, kind, party_a_id, party_b_id) where order_id is not null;
create unique index conversation_support_idx
    on chat.conversation (party_a_role, party_a_id) where kind = 'SUPPORT';
create index conversation_party_a_idx on chat.conversation (party_a_role, party_a_id, last_message_at desc);
create index conversation_party_b_idx on chat.conversation (party_b_role, party_b_id, last_message_at desc);
create index conversation_order_idx on chat.conversation (order_id) where order_id is not null;
create index conversation_order_reference_idx on chat.conversation (order_reference) where order_reference is not null;
create index conversation_support_activity_idx on chat.conversation (last_message_at desc) where kind = 'SUPPORT';

create table chat.message (
    id uuid primary key,
    conversation_id uuid not null references chat.conversation (id),
    sequence bigint not null,
    sender_role text not null check (sender_role in ('CUSTOMER', 'VENDOR', 'RIDER', 'SUPPORT')),
    sender_id uuid not null,
    sender_account_id uuid not null,
    client_message_id uuid not null,
    kind text not null check (kind in ('TEXT', 'IMAGE')),
    body text check (body is null or char_length(body) <= 2000),
    image_url text,
    created_at timestamptz not null,
    check (kind <> 'TEXT' or (body is not null and char_length(btrim(body)) > 0)),
    check (kind <> 'IMAGE' or image_url is not null),
    unique (conversation_id, sequence),
    unique (conversation_id, sender_role, sender_id, client_message_id)
);

create table chat.participant_state (
    conversation_id uuid not null references chat.conversation (id),
    party_role text not null,
    party_id uuid not null,
    last_read_sequence bigint not null default 0,
    last_delivered_sequence bigint not null default 0,
    updated_at timestamptz not null,
    primary key (conversation_id, party_role, party_id)
);

create index participant_state_party_idx on chat.participant_state (party_role, party_id);

create table chat.image_upload (
    id uuid primary key,
    conversation_id uuid not null references chat.conversation (id),
    uploader_role text not null,
    uploader_id uuid not null,
    uploader_account_id uuid not null,
    url text not null,
    created_at timestamptz not null,
    used_at timestamptz
);

create table chat.conversation_event (
    id uuid primary key,
    conversation_id uuid not null references chat.conversation (id),
    type text not null check (type in ('CREATED', 'SUSPENDED')),
    reason text,
    created_at timestamptz not null
);

create index conversation_event_conversation_idx on chat.conversation_event (conversation_id, created_at);

grant usage on schema chat to amansi_app, amansi_admin;
grant select, insert, update on chat.conversation, chat.participant_state, chat.image_upload to amansi_app;
grant select, insert on chat.message, chat.conversation_event to amansi_app;
grant select on chat.conversation, chat.message, chat.participant_state, chat.conversation_event to amansi_admin;
