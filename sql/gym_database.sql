-- ██████╗ ███╗   ██╗██╗  ██╗
-- ██╔══██╗████╗  ██║██║  ██║
-- ██║  ██║██╔██╗ ██║███████║
-- ██║  ██║██║╚██╗██║██╔══██║
-- ██████╔╝██║ ╚████║██║  ██║
-- ╚═════╝ ╚═╝  ╚═══╝╚═╝  ╚═╝
                          

-- =========================================================
-- DNH | RDB FINAL PROJECT
-- Theme 7: Gym Management Database
-- Database: final_gym
--
-- Group members:
-- 1. Denis Prayoga De Grazia
-- 2. Nathanael Sondakh
-- 3. Handy Kristianto
--
-- WHAT THIS FILE DOES
-- 1. Creates the gym database and its tables.
-- 2. Adds sample members, trainers, classes, bookings and fees.
-- 3. Creates two manager views and one useful index.
-- 4. Runs the six required business queries.
-- 5. Demonstrates a transaction using ROLLBACK.
--
-- HOW TO RUN
-- Open phpMyAdmin, select the SQL tab, paste this file,
-- and click Go. It uses MySQL with the InnoDB engine.
--
-- NOTE
-- Running the setup section again resets the project tables
-- and sample data. All money values are in Rupiah.
-- =========================================================

CREATE DATABASE IF NOT EXISTS final_gym;
USE final_gym;

-- Drop in dependency order so this script can be run again.
DROP VIEW IF EXISTS v_live_bookings;
DROP VIEW IF EXISTS v_membership_payment_status;
DROP TABLE IF EXISTS membership_payments;
DROP TABLE IF EXISTS membership_invoices;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS fitness_classes;
DROP TABLE IF EXISTS members;
DROP TABLE IF EXISTS trainers;
DROP TABLE IF EXISTS membership_plans;
DROP TABLE IF EXISTS payment_statuses;

-- 1. Lookup tables
CREATE TABLE membership_plans (
    plan_id INT AUTO_INCREMENT PRIMARY KEY,
    plan_name VARCHAR(30) NOT NULL UNIQUE,
    monthly_fee DECIMAL(12,2) NOT NULL,
    CHECK (monthly_fee > 0)
) ENGINE=InnoDB;

CREATE TABLE payment_statuses (
    status_id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(20) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE trainers (
    trainer_id INT AUTO_INCREMENT PRIMARY KEY,
    trainer_name VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- 2. Main entities
CREATE TABLE members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(80) NOT NULL UNIQUE,
    join_date DATE NOT NULL,
    plan_id INT NOT NULL,
    FOREIGN KEY (plan_id) REFERENCES membership_plans(plan_id)
) ENGINE=InnoDB;

CREATE TABLE fitness_classes (
    class_id INT AUTO_INCREMENT PRIMARY KEY,
    class_name VARCHAR(50) NOT NULL UNIQUE,
    schedule_day VARCHAR(20) NOT NULL,
    start_time TIME NOT NULL,
    capacity INT NOT NULL,
    trainer_id INT NOT NULL,
    CHECK (capacity > 0),
    FOREIGN KEY (trainer_id) REFERENCES trainers(trainer_id)
) ENGINE=InnoDB;

-- 3. Junction table: members can book many classes, and each class
--    can have many members. Booking date/status are extra relationship data.
--    The generated column is NULL for cancelled bookings, allowing a member
--    to book the same class again while preventing two live bookings.
CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    class_id INT NOT NULL,
    booking_date DATETIME NOT NULL,
    booking_status ENUM('booked', 'cancelled') NOT NULL DEFAULT 'booked',
    active_class_id INT GENERATED ALWAYS AS (
        CASE
            WHEN booking_status = 'booked' THEN class_id
            ELSE NULL
        END
    ) STORED,
    UNIQUE KEY uq_member_live_class (member_id, active_class_id),
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (class_id) REFERENCES fitness_classes(class_id)
) ENGINE=InnoDB;

-- 4. One invoice per member per billing month.
--    A payment record is optional: an invoice can exist before payment.
CREATE TABLE membership_invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    billing_month DATE NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    UNIQUE KEY uq_member_billing_month (member_id, billing_month),
    CHECK (amount > 0),
    FOREIGN KEY (member_id) REFERENCES members(member_id)
) ENGINE=InnoDB;

-- UNIQUE(invoice_id) makes the invoice-to-payment relationship 0..1.
CREATE TABLE membership_payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT NOT NULL UNIQUE,
    status_id INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    payment_date DATE NULL,
    CHECK (amount > 0),
    FOREIGN KEY (invoice_id) REFERENCES membership_invoices(invoice_id),
    FOREIGN KEY (status_id) REFERENCES payment_statuses(status_id)
) ENGINE=InnoDB;

-- Seed lookup data
INSERT INTO membership_plans (plan_name, monthly_fee) VALUES
('Student', 150000.00),
('Regular', 250000.00);

INSERT INTO payment_statuses (status_name) VALUES
('unpaid'),
('paid'),
('refunded');

INSERT INTO trainers (trainer_name) VALUES
('Kak Gilang'),
('Bu Ratna'),
('Pak Iwan');

-- Required members from Theme 7. Gilang is intentionally not given bookings.
INSERT INTO members (full_name, join_date, plan_id) VALUES
('Zahra', '2026-01-10', 1),
('Adit',  '2026-01-12', 2),
('Bella', '2026-02-01', 1),
('Cakra', '2026-02-05', 2),
('Dini',  '2026-03-01', 1),
('Eka',   '2026-03-08', 2),
('Fani',  '2026-04-02', 1),
('Gilang','2026-04-10', 1);

INSERT INTO fitness_classes
(class_name, schedule_day, start_time, capacity, trainer_id) VALUES
('Yoga Senin',    'Monday',    '08:00:00', 20, 1),
('HIIT Rabu',     'Wednesday', '17:00:00', 15, 2),
('Spin Jumat',    'Friday',    '16:00:00', 12, 3),
('Pilates Sabtu', 'Saturday',  '10:00:00', 12, 2);

-- 16 booking records (15 live, 1 cancelled).
-- Required holes remain: Gilang has no bookings; Pilates has none;
-- Cakra's Yoga Senin booking is cancelled and remains recorded.
INSERT INTO bookings
(member_id, class_id, booking_date, booking_status) VALUES
(1, 1, '2026-12-01 08:00:00', 'booked'),
(2, 1, '2026-12-01 08:05:00', 'booked'),
(3, 1, '2026-12-01 08:10:00', 'booked'),
(4, 1, '2026-12-01 08:15:00', 'cancelled'),
(5, 1, '2026-12-01 08:20:00', 'booked'),
(6, 1, '2026-12-01 08:25:00', 'booked'),
(7, 1, '2026-12-01 08:30:00', 'booked'),
(1, 2, '2026-12-02 17:00:00', 'booked'),
(2, 2, '2026-12-02 17:05:00', 'booked'),
(3, 2, '2026-12-02 17:10:00', 'booked'),
(4, 2, '2026-12-02 17:15:00', 'booked'),
(5, 2, '2026-12-02 17:20:00', 'booked'),
(6, 2, '2026-12-02 17:25:00', 'booked'),
(7, 3, '2026-12-04 16:00:00', 'booked'),
(1, 3, '2026-12-04 16:05:00', 'booked'),
(2, 3, '2026-12-04 16:10:00', 'booked');

-- One December invoice for each member.
INSERT INTO membership_invoices (member_id, billing_month, amount) VALUES
(1, '2026-12-01', 150000.00),
(2, '2026-12-01', 250000.00),
(3, '2026-12-01', 150000.00),
(4, '2026-12-01', 250000.00),
(5, '2026-12-01', 150000.00),
(6, '2026-12-01', 250000.00),
(7, '2026-12-01', 150000.00),
(8, '2026-12-01', 150000.00);

-- Eka is unpaid (status_id 1). Gilang has no payment record yet,
-- demonstrating the optional 0..1 payment relationship.
INSERT INTO membership_payments
(invoice_id, status_id, amount, payment_date) VALUES
(1, 2, 150000.00, '2026-12-01'),
(2, 2, 250000.00, '2026-12-01'),
(3, 2, 150000.00, '2026-12-02'),
(4, 2, 250000.00, '2026-12-02'),
(5, 3, 150000.00, '2026-12-03'),
(6, 1, 250000.00, NULL),
(7, 2, 150000.00, '2026-12-04');

-- Index: supports queries that filter live bookings by status and class,
-- especially the class booking-count report.
CREATE INDEX idx_bookings_status_class
ON bookings (booking_status, class_id);

-- Manager view 1: live bookings with member, class, and trainer names.
CREATE OR REPLACE VIEW v_live_bookings AS
SELECT
    b.booking_id,
    m.full_name AS member_name,
    c.class_name,
    t.trainer_name,
    b.booking_date
FROM bookings b
INNER JOIN members m ON b.member_id = m.member_id
INNER JOIN fitness_classes c ON b.class_id = c.class_id
INNER JOIN trainers t ON c.trainer_id = t.trainer_id
WHERE b.booking_status = 'booked';

-- Manager view 2: every member's December invoice and payment status.
-- Missing payment rows are shown as unpaid.
CREATE OR REPLACE VIEW v_membership_payment_status AS
SELECT
    m.full_name AS member_name,
    p.plan_name,
    i.billing_month,
    i.amount AS monthly_fee,
    COALESCE(ps.status_name, 'unpaid') AS payment_status
FROM members m
INNER JOIN membership_plans p ON m.plan_id = p.plan_id
INNER JOIN membership_invoices i ON m.member_id = i.member_id
LEFT JOIN membership_payments mp ON i.invoice_id = mp.invoice_id
LEFT JOIN payment_statuses ps ON mp.status_id = ps.status_id
WHERE i.billing_month = '2026-12-01';

-- =========================================================
-- SIX REQUIRED BUSINESS QUERIES
-- =========================================================

-- 1. Live bookings: member, class, and trainer.
--    Demonstrates INNER JOIN.
SELECT
    m.full_name AS member_name,
    c.class_name,
    t.trainer_name,
    b.booking_date
FROM bookings b
INNER JOIN members m ON b.member_id = m.member_id
INNER JOIN fitness_classes c ON b.class_id = c.class_id
INNER JOIN trainers t ON c.trainer_id = t.trainer_id
WHERE b.booking_status = 'booked'
ORDER BY c.class_name, m.full_name;

-- 2. Members who have never booked a class.
--    Demonstrates LEFT JOIN and preserves members with no booking.
SELECT
    m.full_name
FROM members m
LEFT JOIN bookings b
    ON m.member_id = b.member_id
    AND b.booking_status = 'booked'
WHERE b.booking_id IS NULL;

-- 3. Classes that have never had a booking (including cancelled bookings).
--    Pilates Sabtu should appear.
SELECT
    c.class_name
FROM fitness_classes c
LEFT JOIN bookings b ON c.class_id = b.class_id
WHERE b.booking_id IS NULL;

-- 4. Classes with at least three live bookings.
--    Demonstrates GROUP BY and HAVING.
SELECT
    c.class_name,
    COUNT(b.booking_id) AS live_bookings
FROM fitness_classes c
INNER JOIN bookings b ON c.class_id = b.class_id
WHERE b.booking_status = 'booked'
GROUP BY c.class_id, c.class_name
HAVING COUNT(b.booking_id) >= 3;

-- 5. Members who booked more often than the average member.
--    UNION ALL adds members with zero live bookings to the average.
--    The subquery calculates the average across all members.
WITH member_counts AS (
    SELECT
        m.member_id,
        COUNT(b.booking_id) AS total_bookings
    FROM members m
    INNER JOIN bookings b
        ON m.member_id = b.member_id
        AND b.booking_status = 'booked'
    GROUP BY m.member_id

    UNION ALL

    SELECT
        m.member_id,
        0 AS total_bookings
    FROM members m
    WHERE NOT EXISTS (
        SELECT 1
        FROM bookings b
        WHERE b.member_id = m.member_id
          AND b.booking_status = 'booked'
    )
)
SELECT
    m.full_name,
    mc.total_bookings
FROM member_counts mc
INNER JOIN members m ON mc.member_id = m.member_id
WHERE mc.total_bookings > (
    SELECT AVG(total_bookings)
    FROM member_counts
)
ORDER BY mc.total_bookings DESC;

-- 6. Every member and whether the December fee is paid.
--    LEFT JOIN keeps members with no payment row.
--    Eka must appear as unpaid; Gilang also appears as unpaid
--    because his optional payment record has not been created.
SELECT
    m.full_name AS member_name,
    i.amount AS monthly_fee,
    COALESCE(ps.status_name, 'unpaid') AS payment_status
FROM members m
INNER JOIN membership_invoices i ON m.member_id = i.member_id
LEFT JOIN membership_payments mp ON i.invoice_id = mp.invoice_id
LEFT JOIN payment_statuses ps ON mp.status_id = ps.status_id
WHERE i.billing_month = '2026-12-01'
ORDER BY m.full_name;

-- =========================================================
-- VIEWS: managers can query these without writing JOINs.
-- =========================================================
SELECT * FROM v_live_bookings;
SELECT * FROM v_membership_payment_status;

-- =========================================================
-- TRANSACTION / ROLLBACK DEMONSTRATION
-- Run this section in the phpMyAdmin SQL tab.
-- The temporary increase is rolled back, so the original fee remains.
-- =========================================================
START TRANSACTION;

UPDATE membership_plans
SET monthly_fee = monthly_fee + 10000
WHERE plan_name = 'Student';

SELECT plan_name, monthly_fee
FROM membership_plans
WHERE plan_name = 'Student';

ROLLBACK;

SELECT plan_name, monthly_fee
FROM membership_plans
WHERE plan_name = 'Student';
