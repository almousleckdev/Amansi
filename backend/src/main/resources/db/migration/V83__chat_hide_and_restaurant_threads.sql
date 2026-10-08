alter table chat.participant_state
    add column hidden_at timestamptz,
    add column cleared_through_sequence bigint not null default 0;

alter table chat.message
    add column order_id uuid,
    add column order_reference text;

alter table chat.conversation_event drop constraint conversation_event_type_check;
alter table chat.conversation_event
    add constraint conversation_event_type_check check (type in ('CREATED', 'SUSPENDED', 'HIDDEN'));

alter table chat.conversation drop constraint conversation_check;
alter table chat.conversation
    add constraint conversation_support_has_no_order_check check (kind <> 'SUPPORT' or order_id is null);

create unique index conversation_restaurant_thread_idx
    on chat.conversation (party_a_id, party_b_id) where kind = 'CUSTOMER_VENDOR' and order_id is null;

create index message_order_idx on chat.message (order_id) where order_id is not null;
