-- --Unfulfilled / Cancelled Orders with Payments Collected (Direct Revenue Leakage Risk)

SELECT 
    order_status,
    COUNT(*) AS total_orders,
    ROUND(SUM(expected_total)::numeric, 2) AS total_expected_value,
    ROUND(SUM(paid_total)::numeric, 2) AS total_paid_collected,
    ROUND(SUM(paid_minus_expected_diff)::numeric, 2) AS net_discrepancy
FROM order_reconciliation
GROUP BY order_status
ORDER BY total_orders DESC;

--TOP PRODUCT CATEGORIES WITH HIGHEST LOST REVENUE (CANCELED & UNAVAILABLE)
	
	WITH
	LOST_ORDERS AS (
		SELECT
			OI.PRODUCT_ID,
			OI.PRICE,
			OI.FREIGHT_VALUE,
			O.ORDER_STATUS
		FROM
			ORDER_ITEMS OI
			JOIN ORDERS O ON OI.ORDER_ID = O.ORDER_ID
		WHERE
			O.ORDER_STATUS IN ('canceled', 'unavailable')
	)
SELECT
	COALESCE(
		C.PRODUCT_CATEGORY_NAME_ENGLISH,
		P.PRODUCT_CATEGORY_NAME
	) AS CATEGORY_ENGLISH,
	COUNT(*) AS LOST_ITEM_COUNT,
	ROUND(SUM(LO.PRICE)::NUMERIC, 2) AS LOST_PRODUCT_REVENUE,
	ROUND(SUM(LO.FREIGHT_VALUE)::NUMERIC, 2) AS LOST_FREIGHT_VALUE,
	ROUND(SUM(LO.PRICE + LO.FREIGHT_VALUE)::NUMERIC, 2) AS TOTAL_LOST_VALUE
FROM
	LOST_ORDERS LO
	JOIN PRODUCTS P ON LO.PRODUCT_ID = P.PRODUCT_ID
	LEFT JOIN CATEGORIES C ON P.PRODUCT_CATEGORY_NAME = C.PRODUCT_CATEGORY_NAME
GROUP BY
	1
ORDER BY
	TOTAL_LOST_VALUE DESC
LIMIT
	10;

-- --Late Delivery & High Freight Leakage By Seller State (Window Function)
WITH seller_perf AS (
    SELECT 
        s.seller_state,
        COUNT(DISTINCT o.order_id) AS delivered_orders,
        SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
        ROUND(AVG(oi.freight_value / NULLIF(oi.price, 0) * 100)::numeric, 2) AS avg_freight_to_price_pct
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN sellers s ON oi.seller_id = s.seller_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
    GROUP BY s.seller_state
    HAVING COUNT(DISTINCT o.order_id) >= 100
)
SELECT 
    seller_state,
    delivered_orders,
    late_orders,
    ROUND((late_orders::numeric / delivered_orders) * 100, 2) AS late_delivery_rate_pct,
    avg_freight_to_price_pct,
    RANK() OVER (ORDER BY (late_orders::numeric / delivered_orders) DESC) AS delay_risk_rank
FROM seller_perf
ORDER BY delay_risk_rank;