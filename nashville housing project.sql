--data cleaning project
select*
from [Nashville housing data]

--standarize date format
select saledateconverted,convert(date,saledate) as saledateconverted
from [portfolio project].dbo.[Nashville housing data]

Alter Table [Nashville housing data]
add saledateconverted date;


update [Nashville housing data]
set SaleDateconverted=convert(date,saledate)

--populate PropertyAddress
select PropertyAddress
from   [portfolio project].dbo. [Nashville housing data]


select a.ParcelID,a.PropertyAddress,b.ParcelID,b.PropertyAddress,isnull(a.propertyaddress,
b.PropertyAddress) As propertyaddress
from [portfolio project].dbo.[Nashville housing data] a
 join [portfolio project].dbo.[Nashville housing data]b
 on a.ParcelID=b.ParcelID
 and a.[UniqueID ]<>b.[UniqueID ]
 where a.PropertyAddress is null


 update a
 set PropertyAddress=isnull(a.propertyaddress,b.PropertyAddress)
 from [portfolio project].dbo.[Nashville housing data]a
 join [portfolio project].dbo.[Nashville housing data] b
 on a.ParcelID=b.ParcelID
 and a.[UniqueID ]<>b.[UniqueID ]
 where a.PropertyAddress is null

 --breaking out address into individual columns(address,state)
 select PropertyAddress
 from [portfolio project].dbo.[Nashville housing data]
 order by ParcelID

select 
substring(propertyaddress,1,CHARINDEX(',',PropertyAddress)-1) as Address
,substring(propertyAddress,CHARINDEX(',',propertyAddress)+1,len(
propertyaddress)) as address
from [portfolio project].dbo.[Nashville housing data]
order by 1asc,2asc


Alter table [Nashville housing data]
add propertysplitaddress nvarchar(255);

update [Nashville housing data]
set propertysplitAddress=substring(propertyaddress,1,CHARINDEX(',',PropertyAddress)-1)

alter table [Nashville housing data]
add propertysplitcity nvarchar(255);

update [Nashville housing data]
set propertysplitcity=substring(propertyAddress,CHARINDEX(',',propertyAddress)+1,len(
propertyaddress)) 


select*
from [portfolio project].dbo.[Nashville housing data]

--converting owner address into readeable address
select
PARSENAME(replace(OwnerAddress,',','.'),3)
,PARSENAME(replace(OwnerAddress,',','.'),2)
,PARSENAME(replace(OwnerAddress,',','.'),1)
from [portfolio project].dbo.[Nashville housing data]
where OwnerAddress is not null

alter table [Nashville housing data]
add ownersplitAddress nvarchar(255);

update [Nashville housing data]
set ownersplitAddress=PARSENAME(replace(OwnerAddress,',','.'),3)

alter table [Nashville housing data]
add ownersplitcity nvarchar(255);


update [Nashville housing data]
set ownersplitcity=PARSENAME(replace(OwnerAddress,',','.'),2)


alter table [Nashville housing data]
add ownersplitstate nvarchar(255);

update [Nashville housing data]
set ownersplitstate=PARSENAME(replace(OwnerAddress,',','.'),1)

select*
from [portfolio project].dbo.[Nashville housing data]
--change y and n to  yes and no in sold as vacant field

select distinct (SoldAsVacant),COUNT(soldasvacant) 
from [portfolio project].dbo.[Nashville housing data]
group by soldasvacant

select soldasvacant,
case 
when soldasvacant='Y' then 'yes'
when soldasvacant='N' then 'No'
else SoldAsVacant
end 
from [portfolio project].dbo.[Nashville housing data]

update [Nashville housing data]
set soldasvacant =case 
when soldasvacant='Y' then 'yes'
when soldasvacant='N' then 'No'
else SoldAsVacant
end 


select*
from [portfolio project].dbo.[Nashville housing data]


--RemovING duplicates
WITH RowNumCTE as(
select*,
   row_number()over(
   partition by parcelID,
                propertyaddress,
				saleprice,
				saledate,
				legalreference
				order by uniqueID)AS ROW_NO
from [portfolio project].dbo.[Nashville housing data]
)
SELECT*
FROM RowNumCTE
WHERE ROW_NO>1






WITH RowNumCTE as(
select*,
   row_number()over(
   partition by parcelID,
                propertyaddress,
				saleprice,
				saledate,
				legalreference
				order by uniqueID)AS ROW_NO
from [portfolio project].dbo.[Nashville housing data]
)
DELETE
FROM RowNumCTE
WHERE ROW_NO>1
--ORDER BY propertyaddress


--delete unused columns
select*
from [portfolio project].dbo.[Nashville housing data]

alter table [portfolio project].dbo.[Nashville housing data]
drop column owneraddress,taxdistrict,propertyAddress


alter table [portfolio project].dbo.[Nashville housing data]
drop column saledate

