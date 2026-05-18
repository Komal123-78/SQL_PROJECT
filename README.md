# RBI-Banking-Management-System-.SQL_PROJECT
MySQL-based banking management system using triggers, stored procedures, audit logging, and advanced SQL queries.
# RBI Banking Management System

## Project Overview

The RBI Banking Management System is a MySQL-based database project designed to simulate real-world banking operations and management systems.

This project manages:

- Customer Management
- Branch Management
- Accounts Management
- Transaction Management
- Trigger-Based Balance Updates
- Stored Procedures
- Audit Logging
- SQL Reports using JOIN Queries and Aggregate Functions

The project demonstrates relational database concepts and advanced SQL functionalities.

---

# Features

## Customer Management
- Add new customers
- Update customer details
- View customer records

## Branch Management
- Manage multiple bank branches
- Store branch IFSC codes and addresses

## Account Management
- Savings and Current Accounts
- Balance validation
- Account status handling

## Transaction Management
- Deposit transactions
- Withdraw transactions
- Transfer transactions

## Trigger-Based Automation
- Automatic balance updates
- Minimum balance validation
- Transfer processing automation

## Stored Procedure
- Retrieve customer account details
- Display branch and account information using JOIN operations

## Audit Logging
- Tracks account balance updates
- Stores old and new balance records

## SQL Reports
- JOIN Queries
- Aggregate Functions
- GROUP BY analysis
- ORDER BY and LIMIT queries

---

# Technologies Used

- MySQL
- SQL
- MySQL Workbench

---

# Database Tables

## CUSTOMER
Stores customer details.

## BRANCHES
Stores branch details and IFSC codes.

## ACCOUNTS
Stores customer account information and balances.

## TRANSACTIONS
Handles banking transactions.

## AUDIT_LOG
Stores account balance update history.

---

# SQL Concepts Used

- Primary Key
- Foreign Key
- AUTO_INCREMENT
- CHECK Constraints
- Triggers
- Stored Procedures
- JOIN Queries
- Aggregate Functions
- GROUP BY
- ORDER BY
- LIMIT
- Audit Logging

---

# Trigger Functionality

## Transaction Trigger
Automatically updates account balances during:

- Deposit
- Withdraw
- Transfer

Also validates minimum balance requirements.

## Audit Trigger
Automatically stores old and new balances whenever account balances are updated.

---

# Stored Procedure

## GetCustomerAccountDetails

This stored procedure retrieves complete customer,
account, and branch details using JOIN operations.

### Procedure Example

```sql
CALL GetCustomerAccountDetails(1);
