--cust_info table cleaned
select 
	cst_id,
	cst_key,
	TRIM(cst_firstname) as cst_firstname,
	TRIM(cst_lastname) as cst_lastname,
	case
		when cst_marital_status = 'M' then 'Married'
		when cst_marital_status = 'S' then 'Single'
		else 'N/A'
	end as cst_marital_status,
	case
		when upper(cst_gndr) = 'M' then 'Male'
		when upper(cst_gndr) = 'F' then 'Female'
		else 'N/A'	
	end as cst_gndr,
	cst_create_date 
from (
		select  
			*,
			row_number() over (partition by cst_id order by cst_create_date desc) as row_no
		from crm.cust_info
		where cst_id  is not null
	) t
where row_no = 1;

--CLEANED PRD_INFO
select 
	prd_id,
	replace(substring(prd_key, 1, 5), '-', '_') as cat_id,
	substring(prd_key, 7, length(prd_key)) as prd_key,
	prd_nm,
	coalesce(prd_cost, 0) as prd_cost,
	case 
		when upper(trim(prd_line)) = 'M' then 'Mountain'
		when upper(trim(prd_line)) = 'R' then 'Road'
		when upper(trim(prd_line)) = 'S' then 'Other Sales'
		when upper(trim(prd_line)) = 'T' then 'Touring'
		else 'n/a'
	end as prd_line,
	prd_start_dt,
	lead(prd_start_dt) over (partition by prd_key order by prd_start_dt)-7 as prd_end_dt
from crm.prd_info;

--SALES_DETAILS CLEANED
select 
	sls_ord_num,
	sls_prd_key,
	sls_cust_id,
	case 
		when sls_order_dt = '0' or length(sls_order_dt) != 8 then null
		else cast(sls_order_dt as date)
	end sls_order_dt,
	case 
		when sls_ship_dt = '0' or length(sls_ship_dt) != 8 then null
		else cast(sls_ship_dt as date)
	end sls_ship_dt,
	case 
		when sls_due_dt = '0' or length(sls_due_dt) != 8 then null
		else cast(sls_due_dt as date)
	end sls_due_dt,
	case
		when sls_sales is null or sls_sales <= 0 or sls_sales != (sls_quantity * ABS(sls_price))
			then sls_quantity * ABS(sls_price)
	else sls_sales
	end as sls_sales,
	sls_quantity,
	case 
		when sls_price is null or sls_price <= 0 then sls_sales / coalesce(sls_quantity, 0)
		else sls_price
	end as sls_price
from crm.sales_details;
 

--PX_CAT CLEANED
select 
	trim(id) as id,
	trim(cat) as cat,
	trim(subcat) as subcat,
	trim(maintenance) as maintenance
from crm.px_cat;

--CUST_AZ CLEANED
select 
    case
        when cid like 'NAS%' then substring(cid, 4, length(cid)) 
        else cid 
    end as cid,
    cast(bdate as date) as bdate,
    case 
        when upper(trim(gen)) in ('M', 'MALE') then 'Male'
        when upper(trim(gen)) in ('F', 'FEMALE') then 'Female'
        else 'N/A'
    end as gen
FROM crm.cust_az;


--LOC_INFO CLEANED
select
    replace(cid, '-', '') as cid,
    case 
        when trim(cntry) in ('US', 'USA', 'United States') then 'United States'
        when trim(cntry) in ('DE', 'Germany') then 'Germany'
        when trim(cntry) = '' or cntry is null then 'N/A'
        else trim(cntry)
    end as cntry
from crm.loc_info;




