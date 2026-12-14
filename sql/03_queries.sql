SET search_path TO brsmv07, public;

SELECT i.name,
       c.name AS category,
       i.price,
       i.keyword_tag
FROM Items i
JOIN Categories c ON c.id = i.category_id
ORDER BY i.price DESC;

SELECT c.name AS category,
       COUNT(s.id) AS sales_count,
       SUM(s.quantity) AS items_sold,
       SUM(s.quantity * i.price) AS revenue
FROM Sales s
JOIN Items i ON i.id = s.item_id
JOIN Categories c ON c.id = i.category_id
WHERE s.sale_date >= date_trunc('month', CURRENT_DATE)::date
  AND s.sale_date < (date_trunc('month', CURRENT_DATE) + INTERVAL '1 month')::date
GROUP BY c.name
ORDER BY revenue DESC;

SELECT st.full_name,
       st.position,
       COUNT(s.id) AS sales_count,
       SUM(s.quantity) AS items_sold,
       SUM(s.quantity * i.price) AS revenue
FROM Staff st
JOIN Sales s ON s.staff_id = st.id
JOIN Items i ON i.id = s.item_id
WHERE split_part(st.full_name, ' ', 1) LIKE '%А%'
  AND s.sale_date >= date_trunc('month', CURRENT_DATE)::date
  AND s.sale_date < (date_trunc('month', CURRENT_DATE) + INTERVAL '1 month')::date
GROUP BY st.id, st.full_name, st.position
ORDER BY revenue DESC;

SELECT i.name,
       SUM(s.quantity) AS items_sold,
       SUM(s.quantity * i.price) AS revenue
FROM Sales s
JOIN Items i ON i.id = s.item_id
GROUP BY i.id, i.name
ORDER BY items_sold DESC
LIMIT 5;

SELECT i.name,
       i.stock
FROM Items i
WHERE i.stock < 10
ORDER BY i.stock;

SELECT st.full_name,
       SUM(s.quantity * i.price) AS revenue
FROM Staff st
JOIN Sales s ON s.staff_id = st.id
JOIN Items i ON i.id = s.item_id
WHERE s.sale_date >= date_trunc('month', CURRENT_DATE)::date
  AND s.sale_date < (date_trunc('month', CURRENT_DATE) + INTERVAL '1 month')::date
GROUP BY st.id, st.full_name
ORDER BY revenue DESC
LIMIT 3;
