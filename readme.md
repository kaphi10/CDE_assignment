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


