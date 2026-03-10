create database advancecase_study

use advancecase_study

SELECT * FROM (
SELECT 'DIM_MANUFACTURER' AS TABLE_NAME, COUNT(*) AS NO_OF_RECORDS FROM DIM_MANUFACTURER UNION ALL
SELECT 'DIM_MODEL' AS TABLE_NAME, COUNT(*) AS NO_OF_RECORDS FROM DIM_MODEL UNION ALL
SELECT 'DIM_CUSTOMER' AS TABLE_NAME, COUNT(*) AS NO_OF_RECORDS FROM DIM_CUSTOMER UNION ALL
SELECT 'DIM_LOCATION' AS TABLE_NAME, COUNT(*) AS NO_OF_RECORDS FROM DIM_LOCATION UNION ALL
SELECT 'DIM_DATE' AS TABLE_NAME, COUNT(*) AS NO_OF_RECORDS FROM DIM_DATE UNION ALL
SELECT 'FACT_TRANSACTIONS' AS TABLE_NAME, COUNT(*) AS NO_OF_RECORDS FROM FACT_TRANSACTIONS
) TBL

SELECT TOP 1 * FROM DIM_MANUFACTURER
SELECT TOP 1 * FROM DIM_MODEL 
SELECT TOP 1 * FROM DIM_CUSTOMER
SELECT TOP 1 * FROM DIM_LOCATION
SELECT TOP 1 * FROM DIM_DATE
SELECT TOP 1 * FROM FACT_TRANSACTIONS

Q1. SELECT DISTINCT State FROM (
    SELECT T1.State,SUM(Quantity) AS CNT,YEAR(T2.Date) AS YEAR FROM DIM_LOCATION AS T1
    JOIN FACT_TRANSACTIONS AS T2
    ON T1.IDLocation = T2.IDLocation
    WHERE YEAR(T2.Date) >= 2005
    GROUP BY T1.State,YEAR(T2.Date) ) AS A 

Q2. WHAT STATE IN US BUYING MOST SAMSUNG PHONES

SELECT TOP 1 * FROM FACT_TRANSACTIONS
SELECT TOP 1 * FROM DIM_LOCATION
SELECT TOP 1 * FROM DIM_MODEL 
SELECT TOP 1 * FROM DIM_MANUFACTURER
 
 SELECT TOP 1 State,COUNT(*)AS CNT FROM FACT_TRANSACTIONS AS T1
 JOIN DIM_LOCATION AS T2
 ON T1.IDLocation = T2.IDLocation
 JOIN DIM_MODEL AS T3
 ON T1.IDModel = T3.IDModel
 JOIN DIM_MANUFACTURER AS T4
 ON T3.IDManufacturer = T4.IDManufacturer
 WHERE Country = 'US' AND Manufacturer_Name = 'SAMSUNG'
 GROUP BY State
 ORDER BY COUNT(*) DESC

Q3. SHOW THE NO. OF TRANS FOR EACH MODEL PER ZIPCOE PER STATE
    SELECT IDModel,COUNT(DATE) AS CNT,State,ZipCode  FROM FACT_TRANSACTIONS AS T1
	JOIN DIM_LOCATION AS T2 
	ON T1.IDLocation = T2.IDLocation
	GROUP BY IDModel ,State,ZipCode

Q4.SHOW THE CHEAPEST CELL ( OUTPUT SHOULD CONTAIN PRICE ALSO)
   SELECT TOP 1 IDModel,MIN(Unit_price) AS MIN_PRICE FROM DIM_MODEL
   GROUP BY IDModel
   ORDER BY MIN(Unit_price) ASC0

Q5. FIND OUT AVG PRICE OF EACH MODEL IN TOP 5 MANUFACTURER IN TERMS OF SALES QUALTITY AND ORDER BY AVG PRICE

    select Manufacturer_Name ,t1.IDModel, AVG(TotalPrice) as avg_price ,sum(Quantity) as quantity from FACT_TRANSACTIONS as t1
	join DIM_MODEL as t2
	on t1.IDModel = t2.IDModel
	join DIM_MANUFACTURER as t3
	on t2.IDManufacturer = t3.IDManufacturer
	where Manufacturer_Name in ( select top 5 Manufacturer_Name from FACT_TRANSACTIONS as t1
	                              join DIM_MODEL as t2
	                              on t1.IDModel = t2.IDModel
	                              join DIM_MANUFACTURER as t3
	                              on t2.IDManufacturer = t3.IDManufacturer
	                              group by Manufacturer_Name
	                              order by sum(TotalPrice) desc)
	group by t1.IDModel,Manufacturer_Name
	order by AVG(TotalPrice) desc

Q6.  list the customers , avg amt in 2009 where avg amt higher than 500
      
	  
	 select Customer_Name, AVG(TotalPrice) as avg_amt , year(Date) as year from FACT_TRANSACTIONS as t1
	 join DIM_CUSTOMER as t2
	 on t1.IDCustomer = t2.IDCustomer
	 where year(Date) = '2009'
	 group by  Customer_Name ,year(Date)
	 having   AVG(TotalPrice)   > 500 

Q7. list if there is any model are in top 5 in terms of qty,simultaneously in 2008,2009,2010

	model_id , qty, avgamt
	select * from (
	select  top 5 t1.IDModel from DIM_MODEL as t1
	join FACT_TRANSACTIONS as t2
	on t1.IDModel = t2.IDModel
	where YEAR(Date) = 2008 
	group by t1.IDModel
	order by SUM(Quantity) desc ) as a 

	intersect
	select * from (
	select  top 5 t1.IDModel from DIM_MODEL as t1
	join FACT_TRANSACTIONS as t2
	on t1.IDModel = t2.IDModel
	where YEAR(Date) = 2009 
	group by t1.IDModel
	order by SUM(Quantity) desc ) as b
	
	intersect 
	select * from (
	   select  top 5 t1.IDModel from DIM_MODEL as t1
	join FACT_TRANSACTIONS as t2
	on t1.IDModel = t2.IDModel
	where YEAR(Date) = 2010 
	group by t1.IDModel
	order by SUM(Quantity) desc ) as c

Q8. show the manufacturer with 2nd top sales in year 2009 and same in 2010

  manufacturer id  , sale ,date 
 select * from (
 select  top 1 * from (
  select top 2 Manufacturer_Name, YEAR(Date) as year_date,SUM(TotalPrice) as sales from DIM_MODEL as t1
  join FACT_TRANSACTIONS as t2
  on t1.IDModel = t2.IDModel
  join DIM_MANUFACTURER as t3
  on t3.IDManufacturer = t1.IDManufacturer
  where YEAR(Date) = 2009
  group by Manufacturer_Name ,YEAR(Date)
  order by sales desc ) as a
  order by  sales asc ) as c
   
   union all
  select * from (
  select  top 1 * from (
  select top 2 Manufacturer_Name, YEAR(Date) as year_date,SUM(TotalPrice) as sales from DIM_MODEL as t1
  join FACT_TRANSACTIONS as t2
  on t1.IDModel = t2.IDModel
  join DIM_MANUFACTURER as t3
  on t3.IDManufacturer = t1.IDManufacturer
  where YEAR(Date) = 2010
  group by Manufacturer_Name ,YEAR(Date)
  order by sales desc ) as a
  order by  sales asc ) as d

Q9. show the manufacturer that sold cellphones in 2010 but not in 2009

  manufacturer name , trans_year 2010 
  select Manufacturer_Name from DIM_MANUFACTURER as t1
  join DIM_MODEL as t2
  on t1.IDManufacturer = t2.IDManufacturer
  join FACT_TRANSACTIONS as t3
  on t3.IDModel = t2.IDModel
  where YEAR(Date) = (2010 )
  group by Manufacturer_Name,YEAR(Date)
   EXCEPT
    select Manufacturer_Name from DIM_MANUFACTURER as t1
  join DIM_MODEL as t2
  on t1.IDManufacturer = t2.IDManufacturer
  join FACT_TRANSACTIONS as t3
  on t3.IDModel = t2.IDModel
  where YEAR(Date) = (2009)
  group by Manufacturer_Name,YEAR(Date)

Q10.find top 100 customer and their avg spend , avg qty by each year . find the percentage of change in their spend.

cust name , avg trans , avg qty , year
  select * ,((avg_price - lag_price)/lag_price) as percentage_change from (
  select *,lag(avg_price,1) over(partition  by idcustomer order by year) as lag_price from ( 
  select IDCustomer ,YEAR(Date) as year ,AVG(TotalPrice) as avg_price , sum(Quantity) as sum_qty   from FACT_TRANSACTIONS
  where IDCustomer in ( select top 10 IDCustomer from FACT_TRANSACTIONS
                         group by IDCustomer
						 order by SUM(TotalPrice) DESC)
  group by IDCustomer ,YEAR(Date)
  ) as T ) as P 