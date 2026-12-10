CREATE TABLE customers (
  id  PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  created_at TIMESTAMP DEFAULT NOW()
                     );

CREATE TABLE recipients (
  id  PRIMARY KEY,
  customer_id INT NOT NULL REFERENCES customers(id),
  full_name VARCHAR(100)   NOT NULL,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE transfers (
  id  PRIMARY KEY,
  customer_id INT NOT NULL REFERENCES customers(id),
  recipient_id INT NOT NULL REFERENCES recipients(id),
  amount NUMERIC(10,2) NOT NULL CHECK (amount BETWEEN 10 AND 1000),
  fee NUMERIC(10,2) NOT NULL,
  total NUMERIC(10,2) NOT NULL,
  status VARCHAR(20) NOT NULL CHECK (status IN ('PENDING','PAID','FAILED','CANCELLED')),
  created_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO customers (full_name, email) VALUES
('Tino Moyo', 'tino@example.com'),
('Chipo Ncube', 'chipo@example.com'),
('Tawanda Dube', 'tawanda@example.com');

INSERT INTO recipients (customer_id, full_name) VALUES
(1, 'Chipo Moyo'),
(1, 'Tawanda Moyo'),
(2, 'Tino Ncube'),
(3, 'Rudo Dube');

INSERT INTO transfers (customer_id, recipient_id, amount, fee, total, status, created_at) VALUES
(1, 1, 100.00, 3.00, 103.00, 'PENDING', NOW() - INTERVAL '2 hours'),
(1, 2, 50.00, 2.00, 52.00, 'PENDING', NOW() - INTERVAL '30 minutes'),
(1, 1, 200.00, 6.00, 206.00, 'PAID', NOW() - INTERVAL '1 day'),
(2, 3, 1000.00, 30.00, 1030.00, 'PAID', NOW()),
(2, 3, 10.00, 2.00, 12.00, 'FAILED', NOW() - INTERVAL '3 hours'),
(2, 3, 66.67, 2.00, 68.67, 'PENDING', NOW() - INTERVAL '5 hours'),
(1, 1, 75.00, 2.25, 77.25, 'CANCELLED', NOW()),
(2, 3, 120.00, 3.60, 123.60, 'PAID', NOW() - INTERVAL '2 days'),
(1, 2, 90.00, 2.70, 92.70, 'PENDING', NOW() - INTERVAL '2 hours'),
(2, 3, 250.00, 7.50, 257.50, 'PAID', NOW());
