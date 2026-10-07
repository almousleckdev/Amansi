alter table addressesgeo.customer_address
    add column recipient_gender text check (recipient_gender is null or recipient_gender in ('MALE', 'FEMALE'));
