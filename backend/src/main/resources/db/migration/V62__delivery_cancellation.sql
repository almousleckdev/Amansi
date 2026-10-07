alter table deliverydispatch.delivery_task add column cancelled_at timestamptz;

alter table deliverydispatch.delivery_task drop constraint delivery_task_status_check;
alter table deliverydispatch.delivery_task add constraint delivery_task_status_check check (status in (
    'UNASSIGNED', 'ASSIGNED', 'EN_ROUTE_TO_VENDOR', 'ARRIVED_AT_VENDOR', 'PICKED_UP',
    'EN_ROUTE_TO_CUSTOMER', 'ARRIVED_AT_CUSTOMER', 'DELIVERED', 'DISPATCH_FAILED', 'CANCELLED'));

alter table deliverydispatch.delivery_task drop constraint delivery_task_check;
alter table deliverydispatch.delivery_task add constraint delivery_task_check
    check ((status in ('UNASSIGNED', 'DISPATCH_FAILED', 'CANCELLED')) = (driver_id is null));
