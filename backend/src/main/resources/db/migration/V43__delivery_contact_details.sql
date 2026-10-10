alter table addressesgeo.customer_address add column recipient_name text;
alter table addressesgeo.customer_address add column recipient_phone text;
alter table addressesgeo.customer_address add column street text;
alter table addressesgeo.customer_address add column neighborhood text;
alter table addressesgeo.customer_address add column city text;
alter table addressesgeo.customer_address add column building_details text;

alter table cartordering.orders add column delivery_recipient_name text;
alter table cartordering.orders add column delivery_recipient_phone text;
alter table cartordering.orders add column delivery_street text;
alter table cartordering.orders add column delivery_neighborhood text;
alter table cartordering.orders add column delivery_city text;
alter table cartordering.orders add column delivery_building_details text;
