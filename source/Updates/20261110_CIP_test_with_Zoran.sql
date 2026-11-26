-- CIP test with Zoran, 10 Nov 26


DECLARE @BatchSize INT = 50000;
DECLARE @NEWID UNIQUEIDENTIFIER = NEWID();

SELECT @NEWID 




IF OBJECT_ID('tempdb..#Src') IS NOT NULL DROP TABLE #Src;


SELECT
--	top 4000
    ROW_NUMBER() OVER (ORDER BY t.Shipto, t.Item) AS RowNo,
    CAST(t.Shipto AS INT) AS CustomerNumber,
    CAST(t.Item   AS INT) AS ItemNumber
INTO #Src
FROM [CAHSIONNLSQL1.CA.HSI.LOCAL].[BRSales].dbo.BRS_TransactionDW t
INNER JOIN [CAHSIONNLSQL1.CA.HSI.LOCAL].[BRSales].dbo.BRS_Item i ON t.Item = i.Item
WHERE t.CalMonth BETWEEN 202511 AND 202610
  AND i.SalesCategory IN ('SMEQU', 'MERCH', 'TEETH')
  AND t.Item NOT IN ('100FBIL', '100RESK')
GROUP BY t.Shipto, t.Item;

CREATE UNIQUE CLUSTERED INDEX IX_Src_RowNo ON #Src (RowNo);

DECLARE @Total INT = (SELECT COUNT(*) FROM #Src),
        @From  INT = 1,
        @Rows  INT;

WHILE @From <= @Total
BEGIN
    -- SET @NEWID = NEWID();   -- uncomment for a new CIPGuid per batch

    INSERT INTO [ExpressCoreBuyingListCA].[dbo].[DataInputDetail]
           ([CIPGuid], [CustomerNumber], [ItemNumber], [SalesPlan], [Quantity], [CIPDate])
    SELECT @NEWID, CustomerNumber, ItemNumber, '', 1, NULL
    FROM #Src
    WHERE RowNo BETWEEN @From AND @From + @BatchSize - 1;

    SET @Rows = @@ROWCOUNT;
    PRINT 'Inserted rows ' + CAST(@From AS VARCHAR(20)) + '-' 
      + CAST(@From + @Rows - 1 AS VARCHAR(20)) + ' of ' 
      + CAST(@Total AS VARCHAR(20));

    SET @From += @BatchSize;
END

DROP TABLE #Src;



-- IF YOU WANT TO SCHEDULE A CIP in a future: ExecuteAfterDate

INSERT INTO [ExpressCoreBuyingListCA].[dbo].[DataInput]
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
  ,'[Canada_CIP].[dbo].[CIP_New_20261115a]' as FinalTableName_DB_Schema_Table 
  ,3 as AS400SettingId  -- Don't change
  ,2 as FetchDataType  -- Don't change
  ,0 AS IsProcessed-- Don't change
  ,1 as IsActive -- Don't change
  ,'2026-11-13 14:20:00'   AS ExecuteAfterDate ; 

select COUNT(1) from [ExpressCoreBuyingListCA].[dbo].[DataInputDetail] WHERE CIPGuid = @NEWID
select COUNT(1) from [ExpressCoreBuyingListCA].[dbo].[DataInput] WHERE CIPGuid = @NEWID

--select * from [ExpressCoreBuyingListCA].[dbo].[DataInputDetail] WHERE CIPGuid = 'DDA214B1-5E52-410E-A5B0-3E86686B3E6A'
--select * from [ExpressCoreBuyingListCA].[dbo].[DataInput] WHERE CIPGuid = 'DDA214B1-5E52-410E-A5B0-3E86686B3E6A'
 