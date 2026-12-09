```text
██████╗ ███╗   ██╗██╗  ██╗
██╔══██╗████╗  ██║██║  ██║
██║  ██║██╔██╗ ██║███████║
██║  ██║██║╚██╗██║██╔══██║
██████╔╝██║ ╚████║██║  ██║
╚═════╝ ╚═╝  ╚═══╝╚═╝  ╚═╝

R E L A T I O N A L   D A T A B A S E   P R O J E C T
```

# GYM MANAGEMENT DATABASE

**A relational database for gym memberships, fitness classes, bookings, and payments.**

---
<table>
  <tr>
    <td width="75%" valign="middle">
      <h1>GYM MANAGEMENT DATABASE</h1>
      <b>A relational database for gym memberships, fitness classes, bookings, and payments.</b>
    </td>
    <td width="25%" align="right" valign="middle">
      <img src="SIMON.png" width="150" alt="SIMON">
    </td>
  </tr>
</table>

---

## 1. Project Overview

This project was developed for the Relational Database Final Project. It focuses on designing and implementing a relational database for a gym management system.

| Property | Details |
|---|---|
| Course | Relational Database Final Project |
| Theme | 07 - Gym |
| Database | `final_gym` |
| DBMS | MySQL-compatible |
| Environment | XAMPP / phpMyAdmin |
| Storage engine | InnoDB |
| Currency | Indonesian Rupiah (IDR) |

## 2. Group Members

- Denis Prayoga De Grazia
- Nathanael Sondakh
- Handy Kristianto

## 3. Repository Structure

```text
RDB-Final-Project/
├── README.md
└── sql/
    └── gym_database.sql
```

## 4. Database Structure

The database consists of **8 related tables**.

| Table | Description |
|---|---|
| `membership_plans` | Stores membership plan names and monthly fees. |
| `payment_statuses` | Stores unpaid, paid, and refunded statuses. |
| `trainers` | Stores gym trainer information. |
| `members` | Stores member details and selected plans. |
| `fitness_classes` | Stores class schedules, capacity, and assigned trainers. |
| `bookings` | Connects members to fitness classes and stores booking details. |
| `membership_invoices` | Stores monthly membership invoices. |
| `membership_payments` | Stores payment records linked to invoices. |

### Relationships and Constraints

- **Many-to-many:** Members and fitness classes are connected through `bookings`.
- **Relationship attributes:** Each booking stores a booking date and status.
- **Optional relationship:** An invoice can have zero or one associated payment.
- **Referential integrity:** Foreign keys maintain relationships between tables.
- **Data validation:** CHECK constraints validate fees, amounts, and class capacity.
- **Uniqueness:** UNIQUE constraints prevent duplicate records and duplicate live bookings.
- **Data types:** Monetary values use `DECIMAL(12,2)`.

## 5. Sample Data

The database includes:

- 8 members
- 3 trainers
- 4 fitness classes
- 2 membership plans
- 16 booking records, including one cancelled booking

The sample data includes these test cases:

| Test case | Expected condition |
|---|---|
| Member with no bookings | Gilang |
| Class with no bookings | Pilates Sabtu |
| Cancelled booking | Cakra's Yoga Senin booking |
| Unpaid membership | Eka |
| Invoice without a payment record | Gilang |

## 6. Views and Index

### Views

| View | Purpose |
|---|---|
| `v_live_bookings` | Displays live bookings with member, class, and trainer details. |
| `v_membership_payment_status` | Displays members' December invoices and payment statuses. |

### Index

`idx_bookings_status_class` is created on booking status and class ID to support queries that filter bookings using these columns.

## 7. Business Queries

The SQL file contains six business queries:

1. Display live bookings with member, class, and trainer details.
2. Find members who have never booked a class.
3. Find classes that have no bookings.
4. Find classes with at least three live bookings.
5. Find members whose booking count is above the average.
6. Display every member's payment status, including unpaid or missing payments.

**SQL concepts demonstrated:** `INNER JOIN`, `LEFT JOIN`, `GROUP BY`, `HAVING`, subqueries, and `UNION ALL`.

## 8. Installation and Execution

### Requirements

- [XAMPP](https://www.apachefriends.org/)
- Web browser
- phpMyAdmin

### Setup

1. Open the XAMPP Control Panel.
2. Start **Apache** and **MySQL**.
3. Open [phpMyAdmin](http://localhost/phpmyadmin).
4. Select the **SQL** tab.
5. Open `sql/gym_database.sql` from this repository.
6. Copy the SQL script into the phpMyAdmin editor.
7. Click **Go** to execute the script.
8. Select the `final_gym` database to browse its tables and views.

> **Warning:** The setup script drops and recreates the project tables before inserting sample data. Running it again resets the existing project data. Back up any data you need before rerunning the script.

## 9. Transaction Demonstration

The final section of the SQL script demonstrates transaction control:

```sql
START TRANSACTION;

UPDATE membership_plans
SET monthly_fee = monthly_fee + 10000
WHERE plan_name = 'Student';

ROLLBACK;
```

The Student plan fee is temporarily increased by Rp10,000. The `ROLLBACK` command undoes the update and restores the original value.

## 10. Project File

The complete database implementation is available here:

[`sql/gym_database.sql`](sql/gym_database.sql)
