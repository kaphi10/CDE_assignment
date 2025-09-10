### ETL PROCESS FOR PARCH AND POSEY

The data was gotten from a github page consisting of five different csv files
- accounts
- orders
- regions
- sales 
- web_events
#### Dataset Description:
The dataset comprises of the following tables and their respective attributes
1. accounts

> Contains company details including name, website, location coordinates, and assigned sales representative.

2. orders

> Records all sales transactions with quantities, amounts (USD), and timestamps.
3. region

> Lookup table for geographic regions.
4. sales_reps

> Information on sales representatives, including assigned regions.
5. web_events

> Customer interactions and marketing channels used (direct, organic, social, etc.).

#### Step 1
Downloading the dataset to the local machine for transformation and loading
The dataset was loaded to postgres db posey using bash query, using psql liberary.

#### Step 2
Analysing the dataset to extract some insight.

Some key insight gotten from the dataset includes:

1. list of orders that where either gloss_qty or poster_qty is greater than 4000

> 14 order id has either gloss_qty or poster_qty greater than 4000

2. orders details that have a standard_qty of 0 and either gloss_qty or poster_qty greater than 1000

> No order has standard_qty of 0 and either gloss_qty or poster_qty greater than 1000

3. company names that start with a 'C' or 'W', and where the primary contact contains 'ana' or 'Ana',  but does not contain 'eana'

> Two companies meet the criteria which are CVS Health, Comcast

4. Query to return a table containing account name, sales rep name and their respective region

> This returns a table structured containing  351 account names, and their respective sales rep and region

