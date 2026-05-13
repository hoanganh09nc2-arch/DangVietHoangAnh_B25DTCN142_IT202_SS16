create database cac;
use cac;

create table customers (
	Customer_ID varchar(4) primary key, 
    Full_Name varchar(50) not null,
    Phone_Number varchar(10) not null unique,
    Email varchar(50) not null,
    Register_Date date default(current_date())
);

create table Internet_Packages (
	Package_ID varchar(5) primary key,
    Package_Name varchar(50) not null,
    Max_Speed int not null check(Max_Speed > 0),
    Monthly_Fee decimal(10, 2) not null
);

create table Subscriptions (
	Subscription_ID varchar(6) primary key,
    Customer_ID varchar(4) not null,
    foreign key(Customer_ID) references customers(Customer_ID),
    Package_ID varchar(5) not null,
	foreign key(Package_ID) references Internet_Packages(Package_ID),
    Start_Date date not null,
    End_Date date not null,
    Status varchar(10) not null check(Status in ('Active', 'Expired', 'Cancelled'))
);

create table Support_Tickets (
	Ticket_ID varchar(6) primary key,
    Subscription_ID varchar(6) not null,
    foreign key(Subscription_ID) references Subscriptions(Subscription_ID),
	Created_Date date not null,
    Issue_Content varchar(150) not null,
    Status varchar(50) not null check(status in ('Pending', 'Resolved', 'Rejected'))
);

create table Ticket_Processing_Log (
	Log_ID varchar(4) primary key, 
    Ticket_ID varchar(6) not null,
    Action_Detail varchar(150) not null,
    Recorded_At datetime not null,
    Processor varchar(50) not null
);

insert into customers(Customer_ID, Full_Name, Phone_Number, Email, Register_Date)
values
	('C001', 'Nguyen Minh Quan', '0901112233', 'quan.nm@gmail.com', '2024-01-10'),
	('C002', 'Tran Bao Chau', '0988777666', 'chau.tb@yahoo.com', '2024-04-15'),
	('C003', 'Le Hoang Kiet', '0903334455', 'kiet.lh@gmail.com', '2025-03-20'),
	('C004', 'Pham Gia Bao', '0355556677', 'bao.pg@outlook.com', '2025-09-01'),
	('C005', 'Hoang Minh Thu', '0779998811', 'thu.hm@gmail.com', '2026-02-01');
    
insert into Internet_Packages(Package_ID, Package_Name, Max_Speed, Monthly_Fee)
values 
	('PKG01', 'Fiber Basic', 100, 250000),
	('PKG02', 'Fiber Premium', 300, 500000),
	('PKG03', 'Fiber Business', 500, 1200000),
	('PKG04', 'Gaming Ultra', 1000, 2000000),
	('PKG05', 'Home Economy', 50, 180000);
    
insert into Subscriptions(Subscription_ID, Customer_ID, Package_ID, Start_Date, End_Date, Status)
values 
	('SUB101', 'C001', 'PKG01', '2024-01-10', '2025-01-10', 'Expired'),
    ('SUB102', 'C002', 'PKG02', '2024-04-15', '2026-04-15', 'Active'),
    ('SUB103', 'C003', 'PKG03', '2025-03-20', '2027-03-20', 'Active'),
    ('SUB104', 'C004', 'PKG04', '2025-09-01', '2026-09-01', 'Active'),
    ('SUB105', 'C005', 'PKG05', '2026-02-01', '2027-02-01', 'Active'); 
    
insert into Support_Tickets(Ticket_ID, Subscription_ID, Created_Date, Issue_Content, Status)
values
	('TIC901', 'SUB102', '2024-06-01', 'Mat ket noi internet', 'Resolved'),
	('TIC902', 'SUB103', '2025-05-10', 'Mang cham vao buoi toi', 'Pending'),
	('TIC903', 'SUB101', '2024-11-15', 'Loi modem wifi', 'Resolved'),
	('TIC904', 'SUB104', '2025-12-20', 'Khong vao duoc mang', 'Rejected'),
	('TIC905', 'SUB105', '2026-03-05', 'Yeu cau nang cap modem', 'Pending');
    
insert into Ticket_Processing_Log(Log_ID, Ticket_ID, Action_Detail, Recorded_At, Processor)
values
	('L001', 'TIC901', 'Da kiem tra duong truyen', '2024-06-01 09:00', 'Staff_01'),
	('L002', 'TIC901', 'Hoan tat sua loi internet', '2024-06-01 14:00', 'Staff_01'),
	('L003', 'TIC902', 'Dang xu ly toc do mang', '2025-05-11 10:30', 'Staff_02'),
	('L004', 'TIC904', 'Tu choi ho tro do loi khach hang', '2025-12-21 15:00', 'Staff_03'),
	('L005', 'TIC905', 'Da tiep nhan yeu cau nang cap', '2026-03-05 16:30', 'Staff_04');
    
update Internet_Packages
set Monthly_Fee = Monthly_Fee * 1.01
where Max_Speed > 300;

delete from Ticket_Processing_Log
where date(Recorded_At) < '2025-01-01';

-- Phần 2:

-- 1
select * from Subscriptions
where Status = 'Active' and (End_Date between '2027-01-01' and '2027-12-31');

-- 2
select Full_Name, Email from customers
where Full_Name like '%Hoang%' and Register_Date > '2025-01-01';

-- 3
select * from Internet_Packages
order by Monthly_Fee desc
limit 3 
offset 1;

-- Phần 3:

-- 1
select
	c.Full_Name,
    i.Package_Name,
    c.Register_Date,
    sp.Issue_Content
from Subscriptions s
left join Customers c on s.Customer_ID = c.Customer_ID
left join Internet_Packages i on s.Package_ID = i.Package_ID
left join Support_Tickets sp on sp.Subscription_ID = s.Subscription_ID;

-- 2
select c.Full_Name, count(*) as number_requets
from Subscriptions s
join Customers c on s.Customer_ID = c.Customer_ID
join Support_Tickets sp on sp.Subscription_ID = s.Subscription_ID
where sp.status = 'Resolved'
group by c.Full_Name
having count(*) >= 1;

-- 3
select i.Package_Name
from Subscriptions s
join Internet_Packages i on s.Package_ID = i.Package_ID
group by i.Package_Name
order by count(s.Customer_ID)
limit 1;

-- Phần 4:

-- 1
create index idx_subscription_status_date on Subscriptions(status, start_date);

-- 2
create view vw_customer_package_summary as
select c.Full_Name, count(s.Package_ID), sum(i.Monthly_Fee)
from Subscriptions s
join Customers c on s.Customer_ID = c.Customer_ID
join Internet_Packages i on s.Package_ID = i.Package_ID
group by c.Full_Name;

select * from vw_customer_package_summary;


-- Phần 5

-- 1
DELIMITER //
create trigger trg_after_ticket_resolved
after insert on Ticket_Processing_Log 
for each row 
begin
	insert into Ticket_Processing_Log
    values
    

end // 




	


	




    
