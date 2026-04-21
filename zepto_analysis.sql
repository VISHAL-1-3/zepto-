DROP TABLE IF EXISTS zepto;

CREATE TABLE zepto (
    sku_id SERIAL PRIMARY KEY,
    category VARCHAR(120),
    name VARCHAR(150) NOT NULL,
    mrp NUMERIC(10,2),
    discountPercent NUMERIC(5,2),
    availableQuantity INTEGER,
    discountedSellingPrice NUMERIC(10,2),
    weightInGms INTEGER,
    outOfStock BOOLEAN,
    quantity INTEGER
);
-- Remove invalid pricing
DELETE FROM zepto
WHERE mrp = 0 OR discountedSellingPrice = 0;

-- Convert paise to rupees
UPDATE zepto
SET mrp = mrp / 100.0,
    discountedSellingPrice = discountedSellingPrice / 100.0;

-- Handle nulls (optional improvement)
DELETE FROM zepto
WHERE category IS NULL OR name IS NULL;

SELECT category,
SUM(discountedSellingPrice * availableQuantity) AS total_revenue
FROM zepto
GROUP BY category
ORDER BY total_revenue DESC;

SELECT name, category, mrp
FROM zepto
WHERE outOfStock = TRUE AND mrp > 300
ORDER BY mrp DESC;

SELECT category,
ROUND(AVG(discountPercent),2) AS avg_discount,
ROUND(SUM(discountedSellingPrice * availableQuantity),2) AS revenue
FROM zepto
GROUP BY category
ORDER BY avg_discount DESC;

SELECT name, category, mrp, discountPercent
FROM zepto
WHERE mrp > 500 AND discountPercent < 10
ORDER BY mrp DESC;

SELECT name, category, weightInGms,
ROUND(discountedSellingPrice/weightInGms,2) AS price_per_gram
FROM zepto
WHERE weightInGms >= 100
ORDER BY price_per_gram;

SELECT category,
SUM(weightInGms * availableQuantity) AS total_inventory_weight
FROM zepto
GROUP BY category
ORDER BY total_inventory_weight DESC;

SELECT name, category,
CASE 
    WHEN weightInGms < 1000 THEN 'Low Volume'
    WHEN weightInGms < 5000 THEN 'Medium Volume'
    ELSE 'Bulk'
END AS product_segment
FROM zepto;
