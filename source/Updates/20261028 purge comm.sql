SELECT distinct [FiscalMonth]
  FROM [BRSales].[comm].[transaction_F555115]
  order by 1

  -- purge 2022 FY
  --3min each
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202201
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202202
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202203
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202204
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202205
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202206
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202207
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202208
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202209
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202210
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202211
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202212
  GO

  -- purge 2023 FY

  --3min each
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202301
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202302
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202303
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202304
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202305
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202306
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202307
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202308
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202309
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202310
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202311
  GO
  delete FROM [BRSales].[comm].[transaction_F555115] where FiscalMonth = 202312
  GO

/*
-- before 2022-2023 purge
TableName	NumberOfRows				SizeinKB
transaction_F555115	15355534			27 361 016
BRS_TransactionDW	14928403			18 769 920
BRS_Transaction	15418060				16 736 864
BRS_ItemBaseHistoryDayLNK	89865073	 7 593 920
BRS_CustomerFSC_History	12486764		 5 204 240

--after (4GB per year)
TableName	NumberOfRows				SizeinKB
transaction_F555115	9072348				19 382 392
*/
