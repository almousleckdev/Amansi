create schema if not exists calls authorization amansi_app;
grant usage on schema calls to amansi_app, amansi_admin;

create table calls.voice_call (
    id uuid primary key,
    conversation_id uuid not null,
    order_reference text not null,
    caller_role text not null check (caller_role in ('CUSTOMER', 'RIDER')),
    caller_id uuid not null,
    callee_role text not null check (callee_role in ('CUSTOMER', 'RIDER')),
    callee_id uuid not null,
    client_call_id uuid not null,
    status text not null check (status in ('RINGING', 'CONNECTING', 'CONNECTED', 'ENDED')),
    end_reason text check (end_reason in (
        'REJECTED', 'MISSED', 'CANCELLED', 'FAILED', 'HUNG_UP', 'TIME_LIMIT', 'ORDER_ENDED', 'CONNECTION_LOST')),
    created_at timestamptz not null,
    answered_at timestamptz,
    connected_at timestamptz,
    ended_at timestamptz,
    deadline_at timestamptz,
    unique (caller_role, caller_id, client_call_id),
    check (caller_role <> callee_role),
    check ((status = 'ENDED') = (end_reason is not null)),
    check ((status = 'ENDED') = (ended_at is not null)),
    check ((status = 'ENDED') = (deadline_at is null))
);

create index voice_call_deadline_idx on calls.voice_call (deadline_at) where deadline_at is not null;
create index voice_call_live_order_idx on calls.voice_call (order_reference) where status <> 'ENDED';
create index voice_call_callee_idx on calls.voice_call (callee_role, callee_id);

create table calls.active_party (
    party_role text not null,
    party_id uuid not null,
    call_id uuid not null references calls.voice_call (id) on delete cascade,
    primary key (party_role, party_id)
);

create index active_party_call_idx on calls.active_party (call_id);

grant select, insert, update on calls.voice_call to amansi_app;
grant select, insert, delete on calls.active_party to amansi_app;
grant select, delete on calls.voice_call, calls.active_party to amansi_admin;
