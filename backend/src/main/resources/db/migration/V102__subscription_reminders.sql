alter table vendormanagement.business_subscription
    add column due_soon_reminded_for timestamptz,
    add column overdue_reminded_for timestamptz;
