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

SELECT TOP (1000) 
@NEWID as CIPGuid
,cast([Shipto] as int) AS [CustomerNumber]
,cast([Item] as int)  as ItemNumbe
,'' as [SalesPlan]
,1 AS [Quantity]  
,null
  FROM [BRSales].[dbo].[BRS_TransactionDW] where CalMonth = 202610 and item <> '100FBIL '
  order by NetSalesAmt desc

/*
SELECT 
@NEWID as CIPGuid
,cast([SHIP_TO] as int) AS [CustomerNumber]
,cast([ITEM_NUMB] as int)  as ItemNumbe
,'' as [SalesPlan]
,1 AS [Quantity]  
,null
  FROM [dbo].['Canada ST-BT$']
*/



/*
SELECT TOP (100) 
      [Shipto]
      ,[Item]
  FROM [BRSales].[dbo].[BRS_TransactionDW] where CalMonth = 202610
  order by NetSalesAmt desc

*/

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
select @NEWID as CIPGuid 
           ,getdate() as CIPDate 
           ,'' as CIPStatus 
           ,'Canada CALL Trevor' as ReportName 
           ,'trevor.crowley@henryschein.ca' as EmailRecipient 
           ,'[Canada_CIP].[dbo].[CIP_New_20261110b]' as FinalTableName_DB_Schema_Table 
           ,3 as AS400SettingId  -- Don't change
           ,2 as FetchDataType  -- Don't change
       ,0 AS IsProcessed-- Don't change
           ,1 as IsActive -- Don't change
       ,null AS ExecuteAfterDate ;


select * from [USNYMEMED5.US.HSI.LOCAL].[ExpressCoreBuyingList].[dbo].[DataInputDetail] WHERE CIPGuid = @NEWID
select * from [USNYMEMED5.US.HSI.LOCAL].[ExpressCoreBuyingList].[dbo].[DataInput] WHERE CIPGuid = @NEWID

select * from [USNYMEMED5.US.HSI.LOCAL].[ExpressCoreBuyingList].[dbo].[DataInputDetail] WHERE CIPGuid = 'A95F5474-B42A-42D1-AE1F-F9E0A37BB4BF'
select * from [USNYMEMED5.US.HSI.LOCAL].[ExpressCoreBuyingList].[dbo].[DataInput] WHERE CIPGuid = 'A95F5474-B42A-42D1-AE1F-F9E0A37BB4BF'
