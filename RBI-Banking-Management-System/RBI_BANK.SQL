/*
RBI_Banking_Management SQL_PROJECT

#Core 
.Customer Management
.Branches Management
.Accounts Management
.Transaction Management
.Trigger-based balance updates
.Stored Procedures
.JOIN queries for reports
.Audit Logging
.SQL Reports using JOIN Queries and Aggregate Functions



 
*/

#CREATE DATABASE
CREATE DATABASE  RBI_BANK;
USE RBI_BANK;
SHOW TABLES;




# CREATE CUSTOMER Table
CREATE TABLE CUSTOMER(
	C_ID INT PRIMARY KEY auto_increment,
	C_NAME VARCHAR (100) NOT NULL,
	C_MOBILE VARCHAR(80) NOT NULL,
	C_Email_id VARCHAR(60) unique NOT NULL,
	C_Add VARCHAR(70) NOT NULL,
	Log_Time Timestamp Default CURRENT_TIMESTAMP ,
	Log_date Date
);
DESCRIBE Customer;


#ADD CUSTOMER's DETAILS
INSERT INTO CUSTOMER (C_NAME,C_MOBILE,C_EMAIL_ID,C_ADD,Log_date) VALUE 
('Komal',782563948,'me.komal172@gmail.com','Delhi',NOW()),
('Mukesh saini',8925634786,'me.saini367@gmail.com','Noida',NOW()),
('Kishan	',8974512362,'me.shan568@gmail.com','Gurugram',NOW()),
('Vipul dhandekar',6789675443,'me.vipul58978@gmail.com','Gurugram',NOW()),
('Shiva Yadav',9956784258,'me.yadav420@gmail.com','Noida',NOW()),
('Jitendar dhakur',8858963621,'me.dhakur888@gmail.com','Delhi',NOW());


INSERT INTO CUSTOMER(C_NAME,C_MOBILE,C_EMAIL_ID,C_ADD,Log_date) VALUE 
('Tejashwi prakash',8955662236,'mepra123@gmail.com','Noida',NOW());

#View All Customers
SELECT * FROM Customer;

#UPDATE CUSTOMER MOBILE_NUMBER 
UPDATE CUSTOMER SET C_MOBILE = 7825639486 WHERE C_ID = 1;





# CREATE Branch TABLE
CREATE TABLE Branches (
	Branch_ifsc_Code VARCHAR(20) primary KEY,
    Branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    State VARCHAR(50) NOT NULL,
    Address VARCHAR(70) NOT NULL
);



#ADD BRANCHES
INSERT INTO Branches(Branch_ifsc_code ,Branch_name ,City ,State , Address) VALUES 
('RBIN000001','RBI Bank - Connaught Place Branch','Delhi','Delhi','Connaught Place, New Delhi, 110076'),
('RBIN000002','RBI Bank - Karol Bagh Branch','Delhi','Delhi','Karol Bagh Branch, New Delhi, 110076'),
('RBIN000003','RBI Bank - Nehru Place Branch (IT Hub)','Delhi','Delhi','Nehru Place Branch(IT Hub),New Delhi,110076'),
('RBIN000004','RBI Bank - Shivaji Nagar Branch','Delhi','Delhi','Shivaji Nagar Branch, New Delhi,110076');


#View All Branches;
SELECT * FROM Branches;



#CREATE ACCOUNTS TABLE
CREATE TABLE ACCOUNTS(
ACC_ID INT unique not null,
C_ID INT NOT NULL,
ACC_Number bigint Primary key ,
ACC_TYPE VARCHAR(70) NOT NULL,
Balance DECIMAL(13,2)check (Balance >1000) ,
Branch_IFSC_CODE  VARCHAR (70)  NOT NULL,
Log_time Timestamp DEFAULT current_timestamp,
Status VARCHAR(40) DEFAULT 'Active',
 FOREIGN KEY (C_ID) REFERENCES Customer(C_ID) 
 ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (Branch_ifsc_code) REFERENCES Branches(Branch_ifsc_code)
    ON DELETE RESTRICT ON UPDATE CASCADE
);






#ADD CUSTOMER'S ACCOUNST DETAILS
INSERT INTO ACCOUNTS (ACC_ID,C_ID,ACC_NUMBER,ACC_TYPE,BALANCE,Branch_IFSC_CODE) VALUES 
(101,1,'12365778995','Saving Account',80000.00,'RBIN000001');
INSERT INTO ACCOUNTS (ACC_ID,C_ID,ACC_NUMBER,ACC_TYPE,BALANCE,Branch_IFSC_CODE) VALUES 
(102,2,'45556662285','Current Account',10030000.00,'RBIN000001'),
(103,3,'48885222560','Saving Account',500000.00,'RBIN000001'),
(104,4,'11122225588','Current Account',1000000.00,'RBIN000002'),
(105,5,'22255884145','Saving Account',500000.00,'RBIN000004'),
(106,6,'88885552245','Saving Account',95000.00,'RBIN000004');

INSERT INTO ACCOUNTS (ACC_ID,C_ID,ACC_NUMBER,ACC_TYPE,BALANCE,Branch_IFSC_CODE) VALUES 
(107,7,'11122555999','Current Account',35000000.00,'RBIN000002');


# VIEW ALL CUSTOMER'S ACCOUNTS
SELECT * FROM ACCOUNTS;

#CREATE Transaction Table
CREATE TABLE Transactions(
Transaction_id VARCHAR (60) primary Key,
Acc_number bigint NOT NULL,
Transaction_type VARCHAR(40) Check (transaction_type IN ('DEPOSIT','WITHDRAW','TRANSFER')),
Receiver_acc_number bigint  NOT NULL,
Amount DECIMAL(13,2) NOT NULL,
Balance_after_transaction  DECIMAL(13,2) ,
Status VARCHAR(40) DEFAULT 'Pending',
Transaction_date_Time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (Acc_number) REFERENCES Accounts(Acc_number) 
 ON DELETE RESTRICT ON UPDATE CASCADE

);
DESCRIBE TRANSACTIONS;


# Trigger for Transactions;
DELIMITER $$

CREATE TRIGGER trg_before_transaction
BEFORE INSERT ON Transactions
FOR EACH ROW
BEGIN

    -- Variable to store current balance
    DECLARE current_balance DECIMAL(13,2);

    -- Get current account balance
    SELECT Balance
    INTO current_balance
    FROM Accounts
    WHERE ACC_Number = NEW.Acc_number;

    -- =========================
    -- DEPOSIT
    -- =========================
    IF NEW.Transaction_type = 'DEPOSIT' THEN

        UPDATE Accounts
        SET Balance = Balance + NEW.Amount
        WHERE ACC_Number = NEW.Acc_number;

    -- =========================
    -- WITHDRAW
    -- =========================
    ELSEIF NEW.Transaction_type = 'WITHDRAW' THEN

        -- Check minimum balance rule
        IF current_balance - NEW.Amount < 1000 THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
            'Insufficient Balance: Minimum balance 1000 required';

        END IF;

        UPDATE Accounts
        SET Balance = Balance - NEW.Amount
        WHERE ACC_Number = NEW.Acc_number;

    -- =========================
    -- TRANSFER
    -- =========================
    ELSEIF NEW.Transaction_type = 'TRANSFER' THEN

        -- Check minimum balance rule
        IF current_balance - NEW.Amount < 1000 THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
            'Transfer Failed: Minimum balance 1000 required';

        END IF;

        -- Deduct sender balance
        UPDATE Accounts
        SET Balance = Balance - NEW.Amount
        WHERE ACC_Number = NEW.Acc_number;

        -- Add receiver balance
        UPDATE Accounts
        SET Balance = Balance + NEW.Amount
        WHERE ACC_Number = NEW.Receiver_acc_number;

    END IF;

    -- Store updated balance
    SET NEW.Balance_after_transaction =
    (
        SELECT Balance
        FROM Accounts
        WHERE ACC_Number = NEW.Acc_number
    );

END$$

DELIMITER ;
DESCRIBE Transactions;

#ADD Customer's Transactions;
INSERT INTO Transactions (Transaction_id,Acc_number,Transaction_type,Receiver_acc_number,Amount,Status) VALUE 
('RBI20260001',12365778995,'Deposit',45556662285,10000,'Active');

INSERT INTO Transactions (Transaction_id,Acc_number,Transaction_type,Receiver_acc_number,Amount,Status) VALUE 
('RBI2060002',45556662285,'Withdraw',45556662285,20000,'Active');

INSERT INTO Transactions (Transaction_id,Acc_number,Transaction_type,Receiver_acc_number,Amount,Status) VALUE 
('RBI2060003',45556662285,'Transfer',12365778995,20000,'Active');

INSERT INTO Transactions (Transaction_id,Acc_number,Transaction_type,Receiver_acc_number,Amount,Status) VALUE 
('RBI2060004',45556662285,'Transfer',12365778995,20000,'Active');



INSERT INTO Transactions (Transaction_id,Acc_number,Transaction_type,Receiver_acc_number,Amount,Status) VALUE 
('RBI20260005',22255884145,'Deposit',22255884145,10000,'Active');

INSERT INTO Transactions (Transaction_id,Acc_number,Transaction_type,Receiver_acc_number,Amount,Status) VALUE 
('RBI2060006',88885552245,'Deposit',88885552245,100000,'Active');

INSERT INTO Transactions (Transaction_id,Acc_number,Transaction_type,Receiver_acc_number,Amount,Status) VALUE 
('RBI2060007',88885552245,'Withdraw',88885552245,200000,'Active');

INSERT INTO Transactions (Transaction_id,Acc_number,Transaction_type,Receiver_acc_number,Amount,Status) VALUE 
('RBI2060008',88885552245,'Deposit',88885552245,800000,'Active');



INSERT INTO Transactions (Transaction_id,Acc_number,Transaction_type,Receiver_acc_number,Amount,Status) VALUE 
('RBI2060009',11122555999,'Deposit',11122555999,100000,'Active');


#View all Transactions with Accounts table by JOIN FUNCTION
SELECT *FROM TRANSACTIONS AS T
JOIN ACCOUNTS AS A ON A.ACC_NUMBER = T.ACC_NUMBER;

# VIEW ALL CUSTOMER Transactions
SELECT * FROM Transactions;





#Create Audit Log Table
CREATE TABLE Audit_log(
Audit_id INT Primary key auto_increment,
Acc_number bigint not null,
Action_type VARCHAR(60) NOT NULL,
Old_balance DECIMAL(13,2),
New_balance DECIMAL(13,2),
Update_by_ACC bigint ,
Update_time Timestamp DEFAULT CURRENT_Timestamp,
foreign key (Acc_number) references Accounts (Acc_number)
ON DELETE RESTRICT ON UPDATE cascade
);

#Create trigger for Audit Logging
DELIMITER $$
CREATE TRIGGER Audit_balance_update
AFTER UPDATE ON ACCOUNTS
FOR EACH ROW 
BEGIN
	INSERT INTO AUDIT_LOG (acc_number,action_type,old_balance,new_balance,update_by_acc) Values
    (NEW.ACC_NUMBER,'Balance updated',OLD.balance ,NEW.BALANCE,NEW.Acc_number)
    ;
    
	
END $$
DELIMITER ;




# VIEW AUDIT_LOG 
SELECT * FROM AUDIT_LOG;


# VIEW ALL AUDIT_LOG  with Accounts table by Join Function
SELECT  B.Branch_name,Ac.C_ID,AC.acc_id,A.audit_id,A.ACC_NUMBER,A.ACTION_TYPE,A.old_balance,A.new_balance,Ac.BALANCE,Ac.Branch_ifsc_code,Ac.acc_type,Ac.log_time,AC.Status FROM AUDIT_LOG AS A 
JOIN ACCOUNTS AS AC ON A.ACC_NUMBER = AC.ACC_NUMBER JOIN
Branches AS B ON B.Branch_ifsc_code = AC.Branch_ifsc_code;




#Create Procedure to View Customer Details
DELIMITER $$
CREATE Procedure Get_Customer_Accounts(IN Customer_ID INT)
Begin
	SELECT C.C_ID,C.C_NAME,C.C_EMAIL_ID,C.LOG_TIME,B.ADDRESS,B.Branch_ifsc_code,B.Branch_name,A.ACC_ID,A.ACC_NUMBER,A.ACC_TYPE,A.BALANCE,A.STATUS FROM Customer AS C
    JOIN ACCOUNTS AS A ON C.C_ID = A.C_ID JOIN Branches AS B
    ON B.Branch_ifsc_code = A.Branch_ifsc_code
    Where C.C_ID = Customer_id;
    
END $$
DELIMITER ;

# CALL Procedure
CALL Get_Customer_Accounts(7);



#. VIEW ALL Customer details ORDER BY, ASC,DESC, LIMIT ,Group by
# Highest Customer balance
SELECT C.C_ID,C.C_NAME,A.BALANCE FROM ACCOUNTS AS A 
JOIN CUSTOMER AS C ON A.C_ID = C.C_ID order by BALANCE desc LIMIT 1;

# Second Highest Customer balance
SELECT  C.C_ID,C.C_NAME, A.BALANCE FROM ACCOUNTS AS A
JOIN CUSTOMER AS C ON A.C_ID = C.C_ID Order by  BALANCE DESC LIMIT 2;


# Lowest Customer  Bank_balance
SELECT C.C_ID,C.C_NAME,A.BALANCE FROM ACCOUNTS AS A
JOIN CUSTOMER AS C ON A.C_ID = C.C_ID Order by  Balance ASC LIMIT 1;

# Second Lowest Customer Bank_balance
SELECT C.C_ID,C.C_NAME,A.BALANCE FROM ACCOUNTS AS A
JOIN CUSTOMER AS C ON A.C_ID = C.C_ID Order by  Balance ASC LIMIT 1,1;

# Analyze Bank_balance by (Aggregate Functions) FROM ACCOUNTS TABLE 
# Total Bank balance
SELECT SUM(BALANCE)  AS TOTAL_BANK_BALANCE FROM ACCOUNTS;

# Average BANK_BALANCE FROM ACCOUNTS
SELECT AVG(BALANCE)  AS TOTAL_BANK_BALANCE FROM ACCOUNTS;

#Group by 
# Average ALL ACCOUNTS  BANK_BALANCE (Group by & Aggregat Function)
SELECT Branch_name,AVG(BALANCE)AS AVG_Bank_balance from Branches AS B
JOIN ACCOUNTS AS A ON B.Branch_ifsc_code = A.Branch_ifsc_code Group by Branch_name;

#Analyze ALL Accounts Total_Bank_balance (Group by & Aggregat Function)
SELECT Branch_name,sum(balance) as Total_bank_balance FROM BRANCHES AS B 
JOIN ACCOUNTS AS A ON  B.Branch_ifsc_code = A.Branch_ifsc_code Group by Branch_name;

# Count all accounts_type from accounts table (Group by & Aggregat Function)
SELECT acc_type,count(*) FROM ACCOUNTS GROUP BY acc_type;

# ALL Transactions Counts (Group by & Aggregat Function)
SELECT ACC_NUMBER,count(*)AS Count_Transactions FROM Transactions GROUP BY ACC_NUMBER;


