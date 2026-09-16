create table event_publication (
    id uuid primary key,
    aggregate_type varchar(255) not null,
    aggregate_id varchar(255) not null,
    event_type varchar(255) not null,
    serialized_event text not null,
    publication_date timestamp not null,
    completion_date timestamp
);

create index idx_event_publication_aggregate on event_publication(aggregate_type, aggregate_id);
create index idx_event_publication_completion on event_publication(completion_date);
