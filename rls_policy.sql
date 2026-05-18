
--  Enable Row Level Security (RLS)
ALTER TABLE marketing_events ENABLE ROW LEVEL SECURITY;

--  Create the Isolation Policy
CREATE POLICY tenant_isolation_policy ON marketing_events 
FOR ALL 
USING (tenant_id = current_setting('app.current_tenant')::int);