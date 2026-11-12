-- CIP test with Zoran, 10 Nov 26


DECLARE @NEWID UNIQUEIDENTIFIER
SET @NEWID =  NEWID()  

SELECT @NEWID


INSERT INTO [USNYMEMED5.US.HSI.LOCAL].[ExpressCoreBuyingList].[dbo].[DataInputDetail]
           ([CIPGuid]
           ,[CustomerNumber] 
           ,[ItemNumber]
       ,[SalesPlan]
           ,[Quantity]
       ,CIPDate) 
SELECT 
@NEWID as CIPGuid
--1 as CIPGuid
,cast(t.[Shipto] as int) AS [CustomerNumber]
,cast(t.[Item] as int)  as ItemNumbe
,'' as [SalesPlan]
,1 AS [Quantity]  
,null
FROM
    BRS_TransactionDW t
    INNER JOIN BRS_Item i ON t.Item = i.Item
WHERE
	(t.CalMonth BETWEEN 202511 AND 202610) and
	((i.SalesCategory) IN ('SMEQU', 'MERCH', 'TEETH')) and
	t.Item not in ('100FBIL ', '100RESK')
GROUP BY
    t.Shipto,
    t.Item

-- IF YOU WANT TO SCHEDULE A CIP in a future: ExecuteAfterDate

INSERT INTO [USNYMEMED5.US.HSI.LOCAL].[ExpressCoreBuyingList].[dbo].[DataInput]
           ([CIPGuid]
           ,[CIPDate]
           ,[CIPStatus]
           ,[ReportName]
           ,[EmailRecipient]
           ,[FinalTableName_DB_Schema_Table]
           ,[AS400SettingId]
           ,[FetchDataType] 
       ,IsProcessed
           ,[IsActive]
       ,ExecuteAfterDate)
select 
  @NEWID as CIPGuid 
  ,getdate() as CIPDate 
  ,'' as CIPStatus 
  ,'Canada CIP Trevor' as ReportName 
  ,'trevor.crowley@henryschein.ca' as EmailRecipient 
  ,'[Canada_CIP].[dbo].[CIP_New_20261112a]' as FinalTableName_DB_Schema_Table 
  ,3 as AS400SettingId  -- Don't change
  ,2 as FetchDataType  -- Don't change
  ,0 AS IsProcessed-- Don't change
  ,1 as IsActive -- Don't change
  ,'2026-11-12 13:35:00'   AS ExecuteAfterDate ; 

select COUNT(1) from [USNYMEMED5.US.HSI.LOCAL].[ExpressCoreBuyingList].[dbo].[DataInputDetail] WHERE CIPGuid = @NEWID
select COUNT(1) from [USNYMEMED5.US.HSI.LOCAL].[ExpressCoreBuyingList].[dbo].[DataInput] WHERE CIPGuid = @NEWID

select * from [USNYMEMED5.US.HSI.LOCAL].[ExpressCoreBuyingList].[dbo].[DataInputDetail] WHERE CIPGuid = 'A95F5474-B42A-42D1-AE1F-F9E0A37BB4BF'
select * from [USNYMEMED5.US.HSI.LOCAL].[ExpressCoreBuyingList].[dbo].[DataInput] WHERE CIPGuid = 'A95F5474-B42A-42D1-AE1F-F9E0A37BB4BF'
 