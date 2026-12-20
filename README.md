# Revenue Leakage & Automated Operations — Olist E-Commerce Audit

##  Executive Summary
This project audits **99,441 e-commerce orders** from the Olist Brazilian marketplace to identify revenue leakage, payment reconciliation gaps, product-level cancellation losses, and regional seller delivery risks. An automated **Python-to-PostgreSQL ETL pipeline** feeds three analytical SQL views, surfaced through an interactive **Tableau Public Executive Dashboard**.

**Live Dashboard:** `[Apna Tableau Public Link Yahan Paste Karein]`

---

## Business Problem
Fast-growing marketplaces often lose margin silently through:
- Unreconciled differences between expected order totals (`price + freight`) and collected payments.
- Canceled or unavailable orders where revenue is lost or payments remain tied up.
- Late deliveries and disproportionate shipping-to-price ratios concentrated in specific seller states.

---

##  Tech Stack & Architecture
1. **Data Engineering (Python / Pandas / SQLAlchemy):** Built an automated ETL pipeline to ingest, clean timestamps/missing categories, reconcile order-level payments, and load 7 relational tables into PostgreSQL (`olist_revenue_db`).
2. **Database & Audit Layer (PostgreSQL):** Authored CTEs and window functions (`RANK()`) to create 3 production-ready SQL views:
   - `vw_reconciliation_by_status` — Order-level payment vs. expected value audit.
   - `vw_lost_revenue_by_category` — Lost product and freight revenue on canceled/unavailable orders.
   - `vw_seller_state_risk` — Late delivery rates and freight-to-price percentages by seller state (100+ delivered orders threshold).
3. **Visualization (Tableau Public):** Connected the 3 exported SQL views as independent data sources to avoid join duplication and built an executive dashboard tracking reconciliation variance, top lost categories, and seller delay risk.

---

##  Key Findings
- **99,441 Total Orders Audited** across all fulfillment statuses.
- **1,033 Discrepant Orders Flagged** (payment vs. expected difference greater than `0.05`).
- **+165,318.88 Net Positive Variance** identified in reconciliation totals, highlighting areas requiring automated finance/refund review.
- **Category & Regional Risk Visibility:** Isolated top product categories driving lost revenue and ranked seller states by late delivery rate alongside freight burden.

---

##  Actionable Recommendations
1. **Automate Payment Reconciliation Alerts:** Flag any order with a payment variance `> 0.05` before settlement to reduce manual finance review.
2. **Stockout & Cancellation Controls:** Prioritize inventory sync checks on the top lost-revenue categories to cut `unavailable` order cancellations.
3. **Logistics SLA Review:** Target high-risk seller states with elevated late delivery rates and negotiate carrier rates where freight-to-price ratios spike.
