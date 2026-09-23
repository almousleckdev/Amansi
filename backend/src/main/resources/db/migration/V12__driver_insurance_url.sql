-- Add insurance_url column to driver_profile
ALTER TABLE driveridentity.driver_profile
    ADD COLUMN IF NOT EXISTS insurance_url TEXT;
