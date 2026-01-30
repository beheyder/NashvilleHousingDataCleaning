/*
Cleaning Data
*/

Select *
From PortfolioProject2.dbo.NashvilleHousing


-- Standardize Date Format
ALTER TABLE NashvilleHousing
Add SaleDateConverted Date;

Update PortfolioProject2.dbo.NashvilleHousing
Set SaleDateConverted = CONVERT(Date, SaleDate)

Select SaleDateConverted, CONVERT(Date, SaleDate)
From PortfolioProject2.dbo.NashvilleHousing



-- Populate Property Address data

Select *
From PortfolioProject2.dbo.NashvilleHousing
--Where PropertyAddress is null
Order By ParcelID



Select a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress,b.PropertyAddress) 
From PortfolioProject2.dbo.NashvilleHousing as a
Join PortfolioProject2.dbo.NashvilleHousing as b
	on a.ParcelID = b.ParcelID
	AND a.[UniqueID] <> b.[UniqueID]
Where a.PropertyAddress is null

Update a
SET PropertyAddress = ISNULL(a.PropertyAddress,b.PropertyAddress)
From PortfolioProject2.dbo.NashvilleHousing as a
Join PortfolioProject2.dbo.NashvilleHousing as b
	on a.ParcelID = b.ParcelID
	AND a.[UniqueID] <> b.[UniqueID]
Where a.PropertyAddress is null



-- Breaking out address into individual columns (Address, City, State)

Select PropertyAddress
From PortfolioProject2.dbo.NashvilleHousing
--Where PropertyAddress is null
--Order By ParcelID

Select
SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1 ) As Address
, SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress)) As Address
From PortfolioProject2.dbo.NashvilleHousing




ALTER TABLE PortfolioProject2.dbo.NashvilleHousing
Add PropertySplitAddress Nvarchar(255);

Update PortfolioProject2.dbo.NashvilleHousing
Set PropertySplitAddress = SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1 )



ALTER TABLE PortfolioProject2.dbo.NashvilleHousing
Add PropertySplitCity Nvarchar(255);

Update PortfolioProject2.dbo.NashvilleHousing
Set PropertySplitCity = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress))




Select *
From PortfolioProject2.dbo.NashvilleHousing


Select OwnerAddress
From PortfolioProject2.dbo.NashvilleHousing


Select
PARSENAME(Replace(OwnerAddress, ',', '.'),3)
, PARSENAME(Replace(OwnerAddress, ',', '.'),2)
, PARSENAME(Replace(OwnerAddress, ',', '.'),1)
From PortfolioProject2.dbo.NashvilleHousing




ALTER TABLE PortfolioProject2.dbo.NashvilleHousing
Add OwnerSplitAddress Nvarchar(255);

Update PortfolioProject2.dbo.NashvilleHousing
Set OwnerSplitAddress = PARSENAME(Replace(OwnerAddress, ',', '.'),3)


ALTER TABLE PortfolioProject2.dbo.NashvilleHousing
Add OwnerSplitCity Nvarchar(255);

Update PortfolioProject2.dbo.NashvilleHousing
Set OwnerSplitCity = PARSENAME(Replace(OwnerAddress, ',', '.'),2)


ALTER TABLE PortfolioProject2.dbo.NashvilleHousing
Add OwnerSplitState Nvarchar(255);

Update PortfolioProject2.dbo.NashvilleHousing
Set OwnerSplitState = PARSENAME(Replace(OwnerAddress, ',', '.'),1)



Select OwnerAddress, OwnerSplitAddress, OwnerSplitCity, OwnerSplitState
From PortfolioProject2.dbo.NashvilleHousing


-- Change Y and N to Yes and No in 'Sold as Vacant'

Select Distinct(SoldAsVacant), Count(SoldAsVacant)
From PortfolioProject2.dbo.NashvilleHousing
Group By SoldAsVacant
Order by 2


SELECT SoldAsVacant
, Case When SoldAsVacant = 'y' Then 'Yes'
	When SoldAsVacant = 'n' Then 'No'
	Else SoldAsVacant
	END
From PortfolioProject2.dbo.NashvilleHousing


Update PortfolioProject2.dbo.NashvilleHousing
Set SoldAsVacant = Case When SoldAsVacant = 'y' Then 'Yes'
	When SoldAsVacant = 'n' Then 'No'
	Else SoldAsVacant
	END




-- Remove Duplicates

With RowNumCTE AS(
Select * ,
	ROW_NUMBER() Over (
	Partition By ParcelID, 
				PropertyAddress, 
				SalePrice, 
				SaleDate, 
				LegalReference
				Order By
					UniqueID
					) As row_num

From PortfolioProject2.dbo.NashvilleHousing
)

Select *
From RowNumCTE
Where row_num >1 
Order by PropertyAddress


--Delete
--From RowNumCTE
--Where row_num >1 

Select *
From PortfolioProject2.dbo.NashvilleHousing



-- Delete Unused Columns

Select *
From PortfolioProject2.dbo.NashvilleHousing

Alter Table PortfolioProject2.dbo.NashvilleHousing
Drop Column OwnerAddress, TaxDistrict, PropertyAddress

Alter Table PortfolioProject2.dbo.NashvilleHousing
Drop Column SaleDate

