use practiseDB;
go 
-- profiling data 
select top 10 * from raw_Online_Retail
select count(distinct CustomerID) from raw_Online_Retail

-- missing values (null)
select count(*),
sum(case when InvoiceNo is null then 1 else 0 end)as invoice_missing,
sum(case when StockCode is null then 1 else 0 end)as stock_missing,
sum(case when Description is null then 1 else 0 end)as description_missing,
sum(case when Quantity is null then 1 else 0 end )as Quantity_missing,
sum(case when InvoiceDate is null then 1 else 0 end )as invoicedate_missing,
sum(case when UnitPrice is null then 1 else 0 end )as price_missing,
sum(case when CustomerID is null then 1 else 0 end )as customerid_missing,
sum(case when Country is null then 1 else 0 end )as country_missing
from raw_Online_Retail

--- code tells us the columns data types
select column_name, data_type, character_maximum_length,is_nullable
from information_schema.columns 
where table_name = 'raw_Online_retail' and table_schema = 'dbo'

-- check space bt trim in nvarchar data type of columns
select sum(case when InvoiceNo is not null and ltrim(rtrim(InvoiceNo)) = '' then 1 else 0 end)as blankinvoice,
sum(case when StockCode is not null and ltrim(rtrim(StockCode))='' then 1 else 0 end)as blankstock,
sum(case when Description is not null and ltrim(rtrim(Description))='' then 1 else 0 end)as blankdesc,
sum(case when Country is not null and ltrim(rtrim(Country))='' then 1 else 0 end)as blankcountry
from raw_online_retail

--- update 2 unitprice values in created view
CREATE VIEW dbo.vw_Online_Retail_Clean AS

SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,

    case 
        when InvoiceNo in ('A563186', 'A563187')
        then cast( -11062.06 as float) 
        else UnitPrice 
    end as UnitPrice ,

    CustomerID,
    Country

FROM dbo.Raw_Online_Retail;
select * from vw_Online_Retail_Clean where  InvoiceNo  in ('A563186', 'A563187')

-- check number of negative or zero values 
select min(Quantity) as minQ,
max(Quantity)as maxQ,
sum(case 
    when Quantity < 0 then 1
    else 0
    end)as negativeQ,
sum(case 
          when Quantity = 0 then 1
          else 0
     end   )as zeroQ
from vw_Online_Retail_Clean
---    -----       -----
select min(UnitPrice)as minprice,
       max(UnitPrice)as maxprice,
       sum(case 
             when UnitPrice < 0 then 1 else 0
            end  )as negativeprices,

       sum(case 
                when UnitPrice = 0 then 1 else 0 
           end  ) as zeroprices
from vw_Online_Retail_Clean

--- duplicate 
select count(*)as duplicategroup,
sum(copies-1)as duplicaterows
from(
select InvoiceNo,StockCode,Description,Quantity,InvoiceDate,UnitPrice,CustomerID,Country,count(*)as copies
from vw_Online_Retail_Clean
group by InvoiceNo,StockCode,Description,Quantity,InvoiceDate,UnitPrice,CustomerID,Country
having count(*)>1
) as d
SELECT TOP 20
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country,
    COUNT(*) AS Copies

FROM dbo.vw_Online_Retail_Clean

GROUP BY
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country

HAVING COUNT(*) > 1

ORDER BY Copies DESC;

SELECT
    Copies,
    COUNT(*) AS Number_Of_Groups,
    SUM(Copies - 1) AS Extra_Rows

FROM
(
    SELECT
        InvoiceNo,
        StockCode,
        Description,
        Quantity,
        InvoiceDate,
        UnitPrice,
        CustomerID,
        Country,
        COUNT(*) AS Copies

    FROM dbo.vw_Online_Retail_Clean

    GROUP BY
        InvoiceNo,
        StockCode,
        Description,
        Quantity,
        InvoiceDate,
        UnitPrice,
        CustomerID,
        Country

    HAVING COUNT(*) > 1

) AS D

GROUP BY Copies
 ORDER BY Copies DESC;

--- deleting duplicate by row_number
CREATE VIEW vw_online_retail_deduplicated
AS
WITH duplicate_check AS (
    SELECT 
        *, 
        ROW_NUMBER() OVER(
            PARTITION BY 
                InvoiceNo,
                StockCode,
                Description,
                Quantity,
                InvoiceDate,
                UnitPrice,
                CustomerID,
                Country
            ORDER BY InvoiceNo
        ) AS row_num
    FROM vw_online_retail_clean
)
SELECT 
    InvoiceNo,      -- ??? ?????? ?????? ??? ??? ???????? ?? ???????
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country
FROM duplicate_check
WHERE row_num = 1;

--- cancelled invoices
 select count(*)as cancelled_rows,
        count(distinct InvoiceNo)as cancelled_invoices
from vw_online_retail_deduplicated
where InvoiceNo like 'c%'

-- relation btw cancelled invoices and negative quantity
select case 
         when InvoiceNo like 'c%'then 'cancelled'
         else 'not cancelled'
       end as invoice_type,
       count(*)as total_type,
       sum(case when Quantity < 0 then 1
               else 0
           end)as negative_quantity_rows,
           sum(case when Quantity > 0 then 1
                     else 0
                end )as positive_quantity_rows
from vw_online_retail_deduplicated
group by case when InvoiceNo like 'c%'then 'cancelled'
              else 'not cancelled'
         end;
--- not cancelled contains negative quantities so that i need to discover some of those - not cancelled quantities
select  * from vw_online_retail_deduplicated
where InvoiceNo not like 'c%' and Quantity < 0 ;

select Description,count(*)as total_rows, sum(Quantity)as totalQ, count(distinct InvoiceNo)as total_invoices
from vw_online_retail_deduplicated
where InvoiceNo not like 'c%' and Quantity <0
group by Description
order by count(*) desc;

SELECT TOP 30
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country
FROM dbo.vw_Online_Retail_Deduplicated
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity < 0
ORDER BY Quantity ASC;

SELECT
    COUNT(*) AS Total_Rows,

    SUM(CASE WHEN UnitPrice = 0
             THEN 1 ELSE 0 END) AS Zero_Price_Rows,

    SUM(CASE WHEN UnitPrice IS NULL
             THEN 1 ELSE 0 END) AS Null_Price_Rows,

    SUM(CASE WHEN UnitPrice > 0
             THEN 1 ELSE 0 END) AS Positive_Price_Rows,

    SUM(CASE WHEN CustomerID IS NULL
             THEN 1 ELSE 0 END) AS Null_Customer_Rows,

    SUM(CASE WHEN Description IS NULL
             THEN 1 ELSE 0 END) AS Null_Description_Rows

FROM dbo.vw_Online_Retail_Deduplicated
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity < 0;

  SELECT
    CASE
        WHEN InvoiceNo LIKE 'C%'
            THEN 'Cancelled'
        WHEN Quantity < 0
            THEN 'Non-Cancelled Negative'
        ELSE 'Other'
    END AS Transaction_Type,

    COUNT(*) AS Total_Rows,

    SUM(CASE WHEN UnitPrice = 0
             THEN 1 ELSE 0 END) AS Zero_Price_Rows,

    SUM(CASE WHEN UnitPrice > 0
             THEN 1 ELSE 0 END) AS Positive_Price_Rows,

    SUM(CASE WHEN UnitPrice < 0
             THEN 1 ELSE 0 END) AS Negative_Price_Rows

FROM dbo.vw_Online_Retail_Deduplicated
GROUP BY
    CASE
        WHEN InvoiceNo LIKE 'C%'
            THEN 'Cancelled'
        WHEN Quantity < 0
            THEN 'Non-Cancelled Negative'
        ELSE 'Other'
    END;

    SELECT TOP 30
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country
FROM dbo.vw_Online_Retail_Deduplicated
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity >= 0
  AND UnitPrice = 0
ORDER BY Quantity DESC;

SELECT
    Description,
    COUNT(*) AS Total_Rows,
    SUM(Quantity) AS Total_Quantity,
    COUNT(DISTINCT StockCode) AS Distinct_StockCodes,
    COUNT(DISTINCT CustomerID) AS Distinct_Customers
FROM dbo.vw_Online_Retail_Deduplicated
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity >= 0
  AND UnitPrice = 0
GROUP BY Description
ORDER BY Total_Rows DESC;

SELECT
    COUNT(*) AS Total_Rows,

    SUM(CASE
        WHEN CustomerID IS NULL THEN 1
        ELSE 0
    END) AS Null_Customer_Rows,

    SUM(CASE
        WHEN CustomerID IS NOT NULL THEN 1
        ELSE 0
    END) AS Known_Customer_Rows,

    SUM(CASE
        WHEN Description IS NULL THEN 1
        ELSE 0
    END) AS Null_Description_Rows,

    SUM(CASE
        WHEN Description IS NOT NULL THEN 1
        ELSE 0
    END) AS Known_Description_Rows

FROM dbo.vw_Online_Retail_Deduplicated
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity >= 0
  AND UnitPrice = 0;

  SELECT TOP 30
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    CustomerID,
    Country
FROM dbo.vw_Online_Retail_Deduplicated
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity >= 0
  AND UnitPrice = 0
  AND CustomerID IS NOT NULL
ORDER BY Quantity DESC;

