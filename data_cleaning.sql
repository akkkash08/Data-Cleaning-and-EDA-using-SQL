select * from laptop;

-- Creating a backup of dataset
create table laptop_backup like laptop;
insert into laptop_backup
select * from laptop;

-- Checking how much memory it uses
select data_length/1024 as Memory_Usage from information_schema.tables
where table_schema = 'campusx' and table_name = 'laptop';

alter table laptop
rename column `Unnamed: 0` to `index`; 

-- Removing null values from table
delete from laptop
where `index` in (select `index` from laptop
                  where Company is null and TypeName is null and Inches is null and ScreenResolution is null and 
				  Cpu is null and Ram is null and Memory is null and Gpu is null and OpSys is null and Weight is null and Price is null);

                  
desc laptop;

-- Changing dataypes of column
alter table laptop
modify column Inches decimal(5,1);

-- Cleaning Ram Column
update laptop
set Ram = replace(ram,'GB','');

alter table laptop
modify column Ram int;

-- Cleaning Weight column
update laptop
set Weight = replace(weight,'kg','');

alter table laptop
modify column Weight decimal(5,2);

-- Cleaning Price column
update laptop
set Price = Round(Price);

alter table laptop
modify column Price int;

-- Cleaning OpSys
alter table laptop
rename column OpSys to OS;

update laptop
set OS  = case
          when OS like '%mac%' then 'MacOS'
          when OS like '%window%' then 'Windows'
		  when OS like '%linux%' then 'Linux'
          when OS like 'No OS' then 'No OS'
          else 'Other'
          end;

-- Cleaning GPU and dividing it into two new columns and deleting old ones
alter table laptop
add column GPU_Brand varchar(100) after Memory,
add column GPU_Model varchar(100) after GPU_Brand;

update laptop
set GPU_Brand = substring_index(Gpu,' ',1);

update laptop
set GPU_Model = replace(Gpu,GPU_Brand,'');

alter table laptop
drop column Gpu;

-- Cleaning Cpu column and dividing it into 3 new columns
alter table laptop
add column CPU_Brand varchar(100) after Cpu,
add column CPU_Model varchar(100) after CPU_Brand,
add column CPU_Speed decimal(5,2) after CPU_Model;

update laptop
set CPU_Brand = substring_index(Cpu,' ',1);

update laptop
set CPU_Speed = replace(substring_index(Cpu,' ',-1),'GHz','');

update laptop
set CPU_Model = trim(replace(substring_index(cpu,' ',3),cpu_brand,''));

alter table laptop 
drop column cpu;

-- Cleaning ScreenResolution column
alter table laptop
add column Touchscreen int after ScreenResolution;

update laptop 
set touchscreen = case when screenresolution like '%touchscreen%' then 1 else 0 end; 

update laptop
set screenresolution = substring_index(screenresolution,' ',-1);

-- Cleaning Memory column
alter table laptop
add column Memory_Type varchar(50) after Memory,
add column Primary_Storage int after Memory_type,
add column Secondary_Storage int after Primary_Storage;

update laptop
set Memory_type = case
when memory like '%ssd%' then 'SSD'
when memory like '%hdd%' then 'HDD'
when memory like '%flash storage%' then 'Flash Storage'
when memory like '%ssd%' and memory like '%hdd%' then 'Hybrid'
when memory like '%hybrid%' then 'Hybrid'
when memory like '%flash Storage%' and memory like '%Hdd%' then 'Hybrid'
else null
end;

update laptop
set primary_storage = regexp_substr(substring_index(memory,'+',1),'[0-9]+'),
secondary_storage = case when memory like '%+%' then regexp_substr(substring_index(memory,'+',-1),'[0-9]+') else 0 end;

update laptop
set primary_storage = case when primary_storage <=2 then primary_storage*1024 else primary_storage end,
secondary_storage = case when secondary_storage <=2 then secondary_storage*1024 else secondary_storage end;

alter table laptop
drop column memory;

select *from laptop;
-- data cleaning complete