alter table chat.message drop constraint message_kind_check;
alter table chat.message add constraint message_kind_check check (kind in ('TEXT', 'IMAGE', 'VOICE', 'CALL'));
alter table chat.message add column call_outcome text
    check (call_outcome in ('ANSWERED', 'REJECTED', 'MISSED', 'FAILED'));
alter table chat.message add column call_duration_ms integer check (call_duration_ms >= 0);
alter table chat.message add constraint message_call_check check (
    (kind = 'CALL') = (call_outcome is not null)
    and (coalesce(call_outcome, '') = 'ANSWERED') = (call_duration_ms is not null));
