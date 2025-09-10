/*Find the list of orders that where either 
gloss_qty or poster_qty is greater than 4000*/
WITH m_table as(
Select id, CAST(poster_qty as INTEGER) as poster_qty_int, --convert the poster_qty, gloss_qty to integer
CAST(gloss_qty AS INTEGER) as gloss_qty_int 
from orders
)
Select id from m_table
where gloss_qty_int > 4000 OR poster_qty_int > 4000
-- insight 14 order id has either gloss_qty or poster_qty greater than 4000

/*
Find all orders that have a standard_qty of 0 and either
gloss_qty or poster_qty greater than 1000
*/
select * from orders
where cast(standard_qty as integer)=0 and (cast(poster_qty as integer)>1000
OR cast(gloss_qty as integer)>1000) 
-- No order has standard_qty of 0 and either gloss_qty or poster_qty greater than 1000

/*
 Find all the company names that start with a 'C' or 'W', 
 and where the primary contact contains 'ana' or 'Ana', 
 but does not contain 'eana'
*/

select name, website, primary_poc
from accounts
where (name LIKE 'C%' OR  name LIKE  'W%') 
AND (primary_poc LIKE '%ana%' OR primary_poc LIKE '%Ana%')
AND (primary_poc NOT LIKE '%eana%')
-- Two companies meet the criteria:
-- Company/account name: CVS Health, Comcast

/*Query to return a table containing account name, 
sales rep name and their respective region*/

select a.name as account_name, b.name as sales_rep_name, c.name as region
from accounts as a
inner join sales_reps as b on a.sales_rep_id=b.id
inner join region as c on c.id=b.region_id
order by account_name 

--This returns a table structured containing  351 account names, and their respective sales rep and region







