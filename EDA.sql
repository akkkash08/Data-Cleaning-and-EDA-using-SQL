-- EDA in SQL

select *from laptop;

select * from laptop   -- head
order by `index` limit 5;

select * from laptop   -- tail
order by `index` desc limit 5;

select *from laptop   -- random sample
order by rand() limit 5;

select count(*) as Row_count from laptop; -- Total Rows

-- checking missing values
select sum(Price is null)  AS price_missing,
       SUM(Weight is null) AS weight_missing,
       SUM(Company is null) AS company_missing
from laptop;

-- checking duplicate values
select Company, TypeName, Inches, ScreenResolution, Touchscreen,
CPU_Brand, CPU_Model, CPU_Speed, Ram, Memory_Type,
Primary_Storage, Secondary_Storage, GPU_Brand, GPU_Model,
OS, Weight, Price, count(*) AS copies
from laptop
group by Company, TypeName, Inches, ScreenResolution, Touchscreen,
CPU_Brand, CPU_Model, CPU_Speed, Ram, Memory_Type,
Primary_Storage, Secondary_Storage, GPU_Brand, GPU_Model,
OS, Weight, Price
having count(*) > 1;
# Found some duplicate values.

-- Removing duplicate values
delete from laptop
where `index` not in (
    select keep_id from (
        select min(`index`) as keep_id
        from laptop
        group by Company, TypeName, Inches, ScreenResolution, Touchscreen, 
        CPU_Brand, CPU_Model, CPU_Speed, Ram, Memory_Type, Primary_Storage,
        Secondary_Storage, GPU_Brand, GPU_Model, OS, Weight, Price
    ) as t
);

# Univariate Analysis - Numerical Column
-- Inches
select count(*) as Total_Rows,
count(inches) as Non_null,  
count(*) - count(inches) as Missing,
min(inches) as Min_value,
max(inches)as Max_value,
avg(inches) as Mean,
std(inches) as Std_Dev from laptop;
# Found suspicious value - 35.6 inches laptop screen, Mean - 15.1 inches 

-- CPU Speed
select count(*) as Total_Rows,
count(CPU_Speed) as Non_null,  
count(*) - count(CPU_Speed) as Missing,
min(CPU_Speed) as Min_value,
max(CPU_Speed)as Max_value,
avg(CPU_Speed) as Mean,
std(CPU_Speed) as Std_Dev from laptop;
# looks good

-- Ram
select count(*) as Total_Rows,
count(Ram) as Non_null,  
count(*) - count(Ram) as Missing,
min(Ram) as Min_value,
max(Ram)as Max_value,
avg(Ram) as Mean,
std(Ram) as Std_Dev from laptop;
# looks good

-- Primary Storage 
select count(*) as Total_Rows,
count(Primary_Storage) as Non_null,  
count(*) - count(Primary_Storage) as Missing,
min(Primary_Storage) as Min_value,
max(Primary_Storage)as Max_value,
avg(Primary_Storage) as Mean,
std(Primary_Storage) as Std_Dev from laptop;
# found 1 missing value

-- Secondary Storage
select count(*) as Total_Rows,
count(Secondary_Storage) as Non_null,  
count(*) - count(Secondary_Storage) as Missing,
min(Secondary_Storage) as Min_value,
max(Secondary_Storage)as Max_value,
avg(Secondary_Storage) as Mean,
std(Secondary_Storage) as Std_Dev from laptop;
# good

-- Weight 
select count(*) as Total_Rows,
count(Weight) as Non_null,  
count(*) - count(Weight) as Missing,
min(Weight) as Min_value,
max(Weight)as Max_value,
avg(Weight) as Mean,
std(Weight) as Std_Dev from laptop;
# found suspicious value - 11kg laptop, Mean - 2kg

-- Price
select count(*) as Total_Rows,
count(price) as Non_null,  
count(*) - count(price) as Missing,
min(price) as Min_value,
max(price)as Max_value,
avg(price) as Mean,
std(price) as Std_Dev from laptop;

-- histogram of price column
with CTE as (
select price,
case 
when price <=25000 then '0-25k'
when price<=50000 then '25k-50k'
when price<=75000 then '50k-75k'
when price <=100000 then '75k-100k'
else 'more than 100K'
end as Buckets
from laptop)

select buckets,repeat('*',count(*)/5) as Histogram from cte
group by buckets
order by buckets asc;

# Checking suspicious values
select * from laptop
where Price <= 0 or Ram <= 0
or Weight < 0.5 or Weight > 6
or Inches < 10 or Inches > 20;
# found 16 suspicious laptop



# Categorical column - Univariate analysis 
-- Company - Frequency and percentage
select company,count(*) as n,
round((count(*)*100)/sum(count(*)) over(),2) as percentage
from laptop
group by company
order by n desc;

-- Typename Frequency and percentage
select TypeName, count(*) AS n,
round(count(*) * 100.0 / sum(count(*)) over (),2) AS percentage
from laptop
group by TypeName
order by n DESC;

-- CPU Brand
select CPU_Brand, count(*) AS n,
round(count(*) * 100.0 / sum(count(*)) over (),2) AS percentage
from laptop
group by CPU_Brand
order by n DESC;
# monopoly of intel -  95% laptop have intel cpu

-- GPU Brand
select GPU_Brand, count(*) AS n,
round(count(*) * 100.0 / sum(count(*)) over (),2) AS percentage
from laptop
group by GPU_Brand
order by n DESC;

-- OS
select OS, count(*) AS n,
round(count(*) * 100.0 / sum(count(*)) over (),2) AS percentage
from laptop
group by OS
order by n DESC;
# 85% laptop have windows


# Bivariate Analysis
# Numerical vs Numerical
-- Ram vs Price
select Ram,count(*) as No_of_Laptop,avg(price) from laptop
group by Ram
order by Ram;
# laptop with higher ram are expensive

# Categorical vs Numerical
-- Company vs Price
select Company, count(*) as Total_Laptop, min(Price) as min_price,
round(avg(Price)) as avg_price, MAX(Price) as max_price
from laptop
group by Company
order by avg_price DESC;

-- Memory Type vs Price
select Memory_type,count(*) as No_of_Laptops,avg(price) from laptop
group by Memory_type;
# Laptop having ssd are more expensive

# Categorical vs Categorical
-- Company vs Touchscreen
select Company, sum( Touchscreen = 1) as Touchscreen_Laptop, sum(Touchscreen = 0) as Normal_Laptop from laptop
group by Company;

-- Company vs GPU Brand
select company, sum(GPU_Brand = 'Intel') as gpu_Intel,
sum(GPU_Brand='Nvidia') as gpu_Nvidia,
sum(GPU_Brand='AMD') as gpu_AMD from laptop
group by company;


# Feature engineering - finding new useful variable
-- Pixels per inch (assumes the text ends like 1920x1080)
with res as (
select `index`, Inches,
substring_index(substring_index(ScreenResolution, ' ', -1), 'x', 1) as width,
substring_index(ScreenResolution, 'x', -1) as height
from laptop
)
select `index`, round(SQRT(width*width + height*height) / Inches, 1) as ppi
from res;

-- Avg Price on the basis of Screen Size
with CTE as(
select inches,
case when inches<14 then 'Small'
when inches <17 then 'Medium'
else 'Large' end as Screen_Size,
price from laptop)

select Screen_Size,avg(price) from cte
group by Screen_Size;
