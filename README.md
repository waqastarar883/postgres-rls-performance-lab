# PostgreSQL Row-Level Security (RLS) Performance Lab

## Objective

Demonstrate the performance impact of missing composite indexes in a multi-tenant PostgreSQL system using Row-Level Security (RLS).

This lab simulates a SaaS-style workload (5 million rows across 1,000 tenants) and measures the execution plan and I/O behavior before and after applying a properly aligned composite index.

---

## Background

In multi-tenant SaaS architectures (Supabase-style or custom backends), Row-Level Security (RLS) is commonly used to enforce tenant isolation:

```
tenant_id = current_setting('app.current_tenant')
```

However, if indexing does not align with the RLS predicate, PostgreSQL must scan significantly more data than necessary.

At scale, this results in:

- Excessive disk I/O
- Higher CPU usage
- Increased connection pressure
- Elevated cloud database cost

This lab quantifies that impact.

---

## Environment

- PostgreSQL 15+
- 5,000,000 rows
- 1,000 distinct tenants
- EXPLAIN (ANALYZE, BUFFERS) used for measurement

---

## Dataset Characteristics

- Uniform distribution of `tenant_id`
- Random `campaign_id`
- Timestamp distribution over 1 year

This mimics common SaaS event-style workloads.

---

## Results

![RLS Performance Benchmark](rls-benchmark.png)

---

### 1️⃣ Before Optimization (RLS Without Composite Index)

**Query Plan:** Parallel Sequential Scan  
**Execution Time:** ~777 ms  
**Buffers:** 20,027 shared blocks read  
**Rows Removed by Filter:** ~1.6M  

PostgreSQL was forced to scan large portions of the table because no index aligned with the RLS filter condition.

---

### 2️⃣ After Optimization (Composite Index on tenant_id, campaign_id)

**Query Plan:** Bitmap Heap Scan → Bitmap Index Scan  
**Execution Time:** ~35 ms  
**Buffers:** 3,558 shared blocks read  
**Performance Gain:** ~22x faster  
**I/O Reduction:** ~82% fewer shared reads  

The planner was able to use the composite index aligned with the RLS predicate, dramatically reducing heap access and disk I/O.

---

## Key Technical Takeaways

1. RLS injects tenant filters into every query.
2. Index strategy must explicitly align with RLS predicates.
3. Composite index ordering matters in multi-tenant workloads.
4. Buffer reads are a direct proxy for I/O pressure.
5. At scale, poor indexing translates into real infrastructure cost.

---

## Business Implications

In production SaaS systems, the difference between a sequential scan and an indexed scan under RLS can mean:

- Avoiding connection pool exhaustion during traffic spikes  
- Delaying hardware scaling  
- Reducing AWS RDS I/O billing  
- Improving tail latency under load  

Small architectural decisions compound at scale.

---

## How to Reproduce

1. Run `schema.sql`
2. Run `data_load.sql`
3. Enable RLS using `rls_policy.sql`
4. Execute test query with and without composite index
5. Compare EXPLAIN (ANALYZE, BUFFERS)

---

**Author:**  
Waqas Ahmad  
PostgreSQL Performance & Reliability Specialist