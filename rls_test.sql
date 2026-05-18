-- The "Before" Test (Unindexed RLS)
SET app.current_tenant = '42';
EXPLAIN ANALYZE SELECT * FROM marketing_events;

-- The Fix: Composite Index
CREATE INDEX CONCURRENTLY idx_tenant_campaign 
ON marketing_events (tenant_id, campaign_id);

--  The "After" Test (Indexed RLS)
EXPLAIN ANALYZE SELECT * FROM marketing_events;


-- RLS multi-tenant performance lab – composite index impact (5M rows)