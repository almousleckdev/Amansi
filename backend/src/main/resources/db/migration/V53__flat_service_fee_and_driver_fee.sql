alter table cartordering.orders add column driver_fee_minor_units bigint not null default 0;
alter table cartordering.orders drop column commission_rate_basis_points;
