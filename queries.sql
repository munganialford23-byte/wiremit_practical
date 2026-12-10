--(a) PENDING transfers older than 1 hour, with names

  
SELECT
  transfers.id,
  customers.full_name AS customer_name,
  recipients.full_name AS recipient_name,
  transfers.amount,
  transfers.created_at
FROM transfers
JOIN customers ON transfers.customer_id = customers.id
JOIN recipients ON transfers.recipient_id = recipients.id
WHERE transfers.status = 'PENDING'
  AND transfers.created_at < NOW() - INTERVAL '1 hour';

--(b) Total amount and total fees per customer for THIS month, highest first

  
SELECT
  customers.full_name AS customer_name,
  SUM(transfers.amount) AS total_amount,
  SUM(transfers.fee) AS total_fees
FROM transfers
JOIN customers ON transfers.customer_id = customers.id
WHERE transfers.created_at >= DATE_TRUNC('month', NOW())
GROUP BY customers.full_name
ORDER BY total_amount DESC;

--(c) Customers who have NEVER sent a transfer

  
SELECT
  customers.id,
  customers.full_name
FROM customers
LEFT JOIN transfers ON transfers.customer_id = customers.id
WHERE transfers.id IS NULL;
