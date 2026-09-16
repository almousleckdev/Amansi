alter table event_publication alter column listener_id type text;
alter table event_publication alter column event_type type text;
alter table event_publication alter column serialized_event type text;

grant select, insert, update, delete on event_publication to amansi_app;
grant select, insert, update, delete on event_publication to amansi_admin;
