-- 1. Create the Multi-Tenant Table
CREATE TABLE marketing_events (
    id SERIAL PRIMARY KEY,
    tenant_id INT,
    campaign_id INT,
    created_at TIMESTAMP DEFAULT now()
);