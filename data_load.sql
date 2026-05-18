INSERT INTO marketing_events (tenant_id, campaign_id, created_at)
SELECT 
    (random() * 1000)::int + 1, 
    (random() * 50)::int + 1, 
    now() - (random() * interval '365 days')
FROM generate_series(1, 5000000);