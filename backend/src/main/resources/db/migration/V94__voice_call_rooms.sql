alter table calls.voice_call add column absent_since timestamptz;
alter table calls.voice_call add column room_close_due_at timestamptz;

create index voice_call_absent_idx on calls.voice_call (absent_since) where absent_since is not null;
create index voice_call_room_close_idx on calls.voice_call (room_close_due_at) where room_close_due_at is not null;
