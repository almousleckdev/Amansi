create schema if not exists customeridentity authorization amansi_app;
create schema if not exists driveridentity authorization amansi_app;
create schema if not exists tenancy authorization amansi_app;
create schema if not exists platformadmin authorization amansi_admin;
create schema if not exists catalog authorization amansi_app;
create schema if not exists cartordering authorization amansi_app;
create schema if not exists paymentscommission authorization amansi_app;
create schema if not exists deliverydispatch authorization amansi_app;
create schema if not exists promotions authorization amansi_app;
create schema if not exists reviews authorization amansi_app;
create schema if not exists notifications authorization amansi_app;
create schema if not exists chat authorization amansi_app;
create schema if not exists addressesgeo authorization amansi_app;

grant usage on schema customeridentity, driveridentity, tenancy, catalog, cartordering,
    paymentscommission, deliverydispatch, promotions, reviews, notifications, chat, addressesgeo,
    platformadmin
    to amansi_app;
grant usage on schema platformadmin to amansi_admin;
