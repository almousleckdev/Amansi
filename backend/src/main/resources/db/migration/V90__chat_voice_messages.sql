alter table chat.message drop constraint message_kind_check;
alter table chat.message add constraint message_kind_check check (kind in ('TEXT', 'IMAGE', 'VOICE'));
alter table chat.message add column voice_url text;
alter table chat.message add column voice_duration_ms integer;
alter table chat.message add constraint message_voice_check check (
    (kind = 'VOICE') = (voice_url is not null) and (kind = 'VOICE') = (voice_duration_ms is not null));

create table chat.voice_upload (
    id uuid primary key,
    conversation_id uuid not null references chat.conversation (id),
    uploader_role text not null,
    uploader_id uuid not null,
    uploader_account_id uuid not null,
    url text not null,
    duration_ms integer not null check (duration_ms between 1 and 120000),
    created_at timestamptz not null,
    used_at timestamptz
);

create index voice_upload_conversation_idx on chat.voice_upload (conversation_id);

grant select, insert, update on chat.voice_upload to amansi_app;
grant select, delete on chat.voice_upload to amansi_admin;
