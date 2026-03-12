CREATE DATABASE insurance_project_db;

USE insurance_project_db;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(15),
    address VARCHAR(100),
    date_of_birth DATE
);
select * from Agents
SELECT COUNT(*) FROM Customers;
SHOW TABLES;
CREATE TABLE Agents (
    agent_id INT AUTO_INCREMENT PRIMARY KEY,
    agent_name VARCHAR(100),
    phone VARCHAR(15),
    email VARCHAR(100),
    branch VARCHAR(100)
);



CREATE TABLE PolicyTypes (
    policy_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50),
    description VARCHAR(200)
);

INSERT INTO ClaimStatus (status_name) VALUES
('Pending'),
('Approved'),
('Rejected'),
('Under Review'),
('Closed');
CREATE TABLE ClaimStatus (
    status_id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50)
);

CREATE TABLE Hospitals (
    hospital_id INT AUTO_INCREMENT PRIMARY KEY,
    hospital_name VARCHAR(100),
    location VARCHAR(100),
    contact VARCHAR(20)
);

CREATE TABLE Policies (
    policy_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    policy_type_id INT,
    agent_id INT,
    start_date DATE,
    end_date DATE,
    premium_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (policy_type_id) REFERENCES PolicyTypes(policy_type_id),
    FOREIGN KEY (agent_id) REFERENCES Agents(agent_id)
);

CREATE TABLE Claims (
    claim_id INT AUTO_INCREMENT PRIMARY KEY,
    policy_id INT,
    claim_date DATE,
    claim_amount DECIMAL(10,2),
    approved_amount DECIMAL(10,2),
    status_id INT,
    FOREIGN KEY (policy_id) REFERENCES Policies(policy_id),
    FOREIGN KEY (status_id) REFERENCES ClaimStatus(status_id),
    FOREIGN KEY (hospital_id ) REFERENCEs Hospitals(hospital_id)
);


CREATE TABLE Vehicles (
    vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    vehicle_number VARCHAR(20),
    vehicle_type VARCHAR(50),
    model VARCHAR(50),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    claim_id INT,
    payment_date DATE,
    payment_amount DECIMAL(10,2),
    payment_method VARCHAR(50),
    FOREIGN KEY (claim_id) REFERENCES Claims(claim_id)
);


CREATE TABLE PremiumPayments (
    premium_id INT AUTO_INCREMENT PRIMARY KEY,
    policy_id INT,
    payment_date DATE,
    amount DECIMAL(10,2),
    FOREIGN KEY (policy_id) REFERENCES Policies(policy_id)
);

select * from Agents
select * from Hospitals
select * from Vehicles
select * from  PremiumPayments
select * from Customers
select * from policies
select * from payments
select * from ClaimStatus
select * from Claims
select * from PolicyTypes

-- 1.Display all customers
select * from customers

-- 2.Show all policies.
select * from policies

-- 3.Show all claims.
select * from Claims

-- 4.Show all payments.
select * from payments

-- 5.Count total number of customers.
select count(*) from customers

-- 6.Count total number of policies.
select count(*) from policies

-- 7.Show all policies where premium_amount > 50000.
select * from policies where premium_amount > 50000

-- 8.Show all claims where claim_amount > 40000.
select * from Claims where claim_amount > 40000

-- 9.Display customers who joined after 2023-01-01.
select * from customers where join_date > '2023-01-01'

-- 10.Show policies that end before 2025-12-31.
select * from policies where end_date < '2025-12-31'

-- 11.Display all payments done using "UPI".
select * from payments where payment_method = 'upi'

-- 12.Find total number of claims for a specific policy_id.
SELECT policy_id, COUNT(*) AS total_claims
FROM claims
WHERE policy_id = 84
GROUP BY policy_id;


-- 13.Display customer name along with their policy details.
select c.name,k.type_name,  p.policy_id,
    p.start_date,
    p.end_date,
    p.premium_amount from policies p
join customers c on p.customer_id = c.customer_id 
join  PolicyTypes k on p.policy_type_id = k.policy_type_id

-- 14.Show all claims along with customer name.
SELECT 
    cu.name,
    c.claim_id,
    c.claim_date,
    c.claim_amount,
    c.approved_amount,
    c.claim_status from claims c
join policies p on c.policy_id = p.policy_id
join customers cu on p.customer_id = cu.customer_id

-- 15.Find total premium collected.
select sum(amount) AS total_premium_collected from PremiumPayments

-- 16.Find total claim amount requested.
select sum(claim_amount) as total_claim_amount from claims

-- 17Show number of policies per customer.
select c.customer_id, c.name,count(p.policy_id) as total_policy_person from policies p
join customers c on p.customer_id = c.customer_id
group by c.name ,c.customer_id

-- 18.Show customers who have more than 2 policies.
select c.customer_id,c.name,count(p.policy_id) as total  from policies p
join customers c on p.customer_id = c.customer_id
group by c.customer_id,c.name having count(p.policy_id) > 2

-- 19.Find total approved_amount per policy.

select policy_id,sum(approved_amount)as total from claims 
group by policy_id

-- 20.Display policies that have no claims.

select p.policy_id from policies p
left join claims c  on p.policy_id = c.policy_id
where c.policy_id is null

-- 21.Show claims that are still "Pending".

select c.status_id,c.status_name, cu.claim_id from Claims cu
join claimstatus c on cu.status_id = c.status_id
where c.status_name ='Pending'

-- 22.Find the highest premium policy
SELECT *
FROM policies
WHERE premium_amount = (
    SELECT MAX(premium_amount)
    FROM policies
)limit 1;

-- 23.Show top 5 customers who paid highest premium
SELECT 
    c.customer_id,
    c.name,
    SUM(pp.amount) AS total_paid
FROM premiumpayments pp
join policies p on pp.policy_id = p.policy_id
join customers c on p.customer_id = c.customer_id
group by c.customer_id,c.name order by total_paid desc limit 5

-- 24.Show customer name, total premium paid, total claim amount, and net profit (premium - approved claims).

SELECT 
    cc.customer_id,
    cc.name,
    SUM(p.premium_amount) AS total_premium,
    SUM(c.approved_amount) AS total_approved_claim,
    SUM(p.premium_amount) - SUM(c.approved_amount) AS net_profit
FROM customers cc
JOIN policies p 
    ON cc.customer_id = p.customer_id
LEFT JOIN claims c 
    ON p.policy_id = c.policy_id
GROUP BY cc.customer_id, cc.name;

-- 25.Find customers who claimed more than their premium amount.

select cc.customer_id,name,p.premium_amount,p.policy_id,sum(c.claim_amount) as total_claimamount from Claims c
join policies p on c.policy_id = p.policy_id
join customers cc on p.customer_id = cc.customer_id
group by cc.customer_id,name,p.premium_amount,p.policy_id
having sum(c.claim_amount) > p.premium_amount

-- 26.Show policies where total claim amount exceeds 70% of premium

select p.policy_id ,p.premium_amount,sum(c.claim_amount) as total_claimamount from policies p
join Claims c on p.policy_id = c.policy_id
group by p.policy_id ,p.premium_amount having sum(c.claim_amount)  > (0.7 * p.premium_amount)

-- 27.Find the customer who generated the highest revenue

select c.customer_id,c.name,sum(pp.amount) as  total_revenue from PremiumPayments pp
join policies p on pp.policy_id = p.policy_id
join customers c on p.customer_id = c.customer_id
group by c.customer_id,c.name order by  total_revenue desc limit 1;

-- 28.Show claim approval ratio (approved / claim_amount).

select claim_id, case when claim_amount = 0 then 0 else claim_amount / approved_amount end as aprovel_ratio from Claims 

-- 29.Find policies with more than 3 claims.

select policy_id,count(*) as total_claims
from Claims c
group by policy_id having count(*) >=1

-- 30.Show customers who never made a claim

select c.customer_id,p.policy_id from Customers c
JOIN policies p 
    ON c.customer_id = p.customer_id
LEFT JOIN claims cl 
    ON p.policy_id = cl.policy_id
where cl.policy_id is null

-- 31.Display agent name and total policies handled by each agent.

select a.agent_id,a.agent_name,count(p.policy_id)  from policies p
join Agents a on p.agent_id = a.agent_id
group by a.agent_id, a.agent_name

-- 32.Show agent name and total premium generated through their policies.

SELECT 
    a.agent_name,
    SUM(pp.amount) AS total_premium
FROM agents a
JOIN policies p 
    ON a.agent_id = p.agent_id
JOIN premiumpayments pp 
    ON p.policy_id = pp.policy_id
GROUP BY a.agent_name;


show tables
 from insurance_project_db;

