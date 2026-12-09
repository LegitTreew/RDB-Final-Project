<div align="center">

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

[![MySQL](https://img.shields.io/badge/DBMS-MySQL-4479A1?style=flat-square&logo=mysql&logoColor=white)](https://www.mysql.com/)
[![InnoDB](https://img.shields.io/badge/ENGINE-InnoDB-4479A1?style=flat-square)](https://dev.mysql.com/doc/refman/8.0/en/innodb-introduction.html)
[![Project](https://img.shields.io/badge/PROJECT-Academic-555555?style=flat-square)](.)

</div>

---

## 01 / PROJECT OVERVIEW

This project was developed for the Relational Database Final Project. It focuses on designing and implementing a relational database for a gym management system.

| PROPERTY | DETAILS |
|:--|:--|
| Course | Relational Database Final Project |
| Theme | 07 - Gym |
| Database | `final_gym` |
| DBMS | MySQL-compatible |
| Environment | XAMPP / phpMyAdmin |
| Storage engine | InnoDB |
| Currency | Indonesian Rupiah (IDR) |

## 02 / GROUP MEMBERS

| NO. | NAME |
|:--:|:--|
| 01 | Denis Prayoga De Grazia |
| 02 | Nathanael Sondakh |
| 03 | Handy Kristianto |

## 03 / REPOSITORY STRUCTURE

```text
RDB-Final-Project/
|
|-- README.md
|
`-- sql/
    `-- gym_database.sql
```

## 04 / DATABASE STRUCTURE

The database consists of **8 related tables**.

| TABLE | DESCRIPTION |
|:--|:--|
| `membership_plans` | Stores membership plan names and monthly fees. |
| `payment_statuses` | Stores unpaid, paid, and refunded statuses. |
| `trainers` | Stores gym trainer information. |
| `members` | Stores member details and selected plans. |
| `fitness_classes` | Stores class schedules, capacity, and assigned trainers. |
| `bookings` | Connects members to fitness classes and stores booking details. |
| `membership_invoices` | Stores monthly membership invoices. |
| `membership_payments` | Stores payment records linked to invoices. |

### RELATIONSHIPS AND CONSTRAINTS

- **Many-to-many relationship:** Members and fitness classes are connected through the `bookings` table.
- **Relationship attributes:** Each booking stores a booking date and status.
- **Optional relationship:** An invoice can have zero or one associated payment.
- **Referential integrity:** Foreign keys maintain relationships between tables.
- **Data validation:** CHECK constraints validate fees, amounts, and class capacity.
- **Uniqueness:** UNIQUE constraints prevent duplicate records and duplicate live bookings.
- **Data types:** Monetary values use `DECIMAL(12,2)`.

## 05 / SAMPLE DATA

The database includes:

- 8 members
- 3 trainers
- 4 fitness classes
- 2 membership plans
- 16 booking records, including one cancelled booking

The sample data also preserves specific test cases:

| TEST CASE | EXPECTED DATABASE CONDITION |
|:--|:--|
| Member with no bookings | Gilang |
| Class with no bookings | Pilates Sabtu |
| Cancelled booking | Cakra's Yoga Senin booking |
| Unpaid membership | Eka |
| Invoice without payment record | Gilang |

## 06 / VIEWS AND INDEX

### VIEWS

| VIEW | PURPOSE |
|:--|:--|
| `v_live_bookings` | Displays live bookings with member, class, and trainer details. |
| `v_membership_payment_status` | Displays members' December invoices and payment statuses. |

### INDEX

`idx_bookings_status_class` is created on the booking status and class ID to support queries that filter bookings using these columns.

## 07 / BUSINESS QUERIES

The SQL file contains six required business queries:

| NO. | QUERY PURPOSE |
|:--:|:--|
| 01 | Display live bookings with member, class, and trainer details. |
| 02 | Find members who have never booked a class. |
| 03 | Find classes that have no bookings. |
| 04 | Find classes with at least three live bookings. |
| 05 | Find members whose booking count is above the average. |
| 06 | Display every member's payment status, including unpaid or missing payments. |

**SQL concepts demonstrated**

`INNER JOIN` / `LEFT JOIN` / `GROUP BY` / `HAVING` / Subqueries / `UNION ALL`

## 08 / INSTALLATION AND EXECUTION

### REQUIREMENTS

- [XAMPP](https://www.apachefriends.org/)
- Web browser
- phpMyAdmin

### SETUP

1. Open the XAMPP Control Panel.
2. Start **Apache** and **MySQL**.
3. Open [phpMyAdmin](http://localhost/phpmyadmin).
4. Select the **SQL** tab.
5. Open `sql/gym_database.sql` from this repository.
6. Copy the SQL script into the phpMyAdmin editor.
7. Click **Go** to execute the script.
8. Select the `final_gym` database to browse its tables and views.

> [!WARNING]
> The setup script drops and recreates the project tables before inserting sample data. Running it again resets the existing project data. Back up any data you need before rerunning the script.

## 09 / TRANSACTION DEMONSTRATION

The final section of the SQL script demonstrates transaction control:

```sql
START TRANSACTION;

UPDATE membership_plans
SET monthly_fee = monthly_fee + 10000
WHERE plan_name = 'Student';

ROLLBACK;
```

The Student plan fee is temporarily increased by Rp10,000. The `ROLLBACK` command then undoes the update and restores the original value.

## 10 / PROJECT FILE

The complete database implementation is available here:

[`sql/gym_database.sql`](sql/gym_database.sql)

---

<div align="center">

```text
------------------------------------------------------------
          RELATIONAL DATABASE FINAL PROJECT
                     THEME 07 - GYM
------------------------------------------------------------
             DENIS  /  NATHANAEL  /  HANDY
------------------------------------------------------------
```

</div>
