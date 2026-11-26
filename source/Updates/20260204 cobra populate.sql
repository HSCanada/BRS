
-- keep full script from being run
print 'hi'
go
raiserror('Oh no a fatal error', 20, -1) with log
go
print 'ho, no go!'


-- update master with new codes

truncate table zzzItem2

-- update dates for 12mo
INSERT INTO zzzItem2 
([zzzItem], [val1])
SELECT        Item, SUM(NetSalesAmt) AS sales
FROM            BRS_TransactionDW
WHERE        (CalMonth BETWEEN 202512 AND 202611)
GROUP BY Item


UPDATE        [dbo].[BRS_Item]
SET                [Est12MoSales] = 0

UPDATE        [dbo].[BRS_Item]
SET                Est12MoSales = [val1]
FROM            [dbo].[BRS_Item] INNER JOIN
                         zzzItem2 ON [dbo].[BRS_Item].Item = [dbo].[zzzItem2].[zzzItem]


-- add US
insert into [pbi].[item_cobra_xref_master]
(item)
SELECT Item
FROM     [usd].[BRS_Item] s
where not exists(SELECT * FROM [pbi].[item_cobra_xref_master] where item = s.item)

-- add CA
insert into [pbi].[item_cobra_xref_master]
(item)
SELECT Item
FROM     [dbo].[BRS_Item] s
where not exists(SELECT * FROM [pbi].[item_cobra_xref_master] where item = s.item)

-- add CA Branded
-- 1. apple -> apple
-- 2. apple -> Grape
-- 3. apple -> nothing

-- Stock / Non-Stock and 1k sales

-- add match candidates

-- 
--- add new US

-- populdate Integration.pbi_item_cobra_xref

SELECT   s.item, s.us_item_subst
FROM     pbi.item_cobra_xref RIGHT OUTER JOIN
             Integration.pbi_item_cobra_xref AS s ON pbi.item_cobra_xref.item = s.item AND pbi.item_cobra_xref.item_subst = s.us_item_subst
WHERE pbi.item_cobra_xref.item is null AND
s.item <> s.us_item_subst

INSERT INTO pbi.item_cobra_xref
             (item, item_subst)
SELECT   s.item, s.us_item_subst
FROM     pbi.item_cobra_xref AS item_cobra_xref_1 RIGHT OUTER JOIN
             Integration.pbi_item_cobra_xref AS s ON item_cobra_xref_1.item = s.item AND item_cobra_xref_1.item_subst = s.us_item_subst
WHERE   (item_cobra_xref_1.item IS NULL) AND (s.item <> s.us_item_subst)


-- NOTE: update where match (run when US data is in stage Integration.pbi_item_cobra_xref)

UPDATE  
	pbi.item_cobra_xref
SET        
us_item_subst = s.us_item_subst
, us_match_type_cd = s.us_match_type_txt
, us_match_type_brand_txt = s.us_match_type_brand_txt
, us_contents_per_uom_amt = s.us_contents_per_uom_amt
, us_uom_conv_rt = s.us_uom_conv_rt
, us_match_status_cd = s.us_match_status_txt
, us_added_dt = s.us_added_dt
, us_note_txt = s.us_note_txt
, us_status_cd = 0
FROM     pbi.item_cobra_xref INNER JOIN
             Integration.pbi_item_cobra_xref s ON pbi.item_cobra_xref.item = s.item AND pbi.item_cobra_xref.item_subst = s.us_item_subst
GO


select count( * )FROM Integration.pbi_item_cobra_xref


-- add new CA


-- translate East to West codes

SELECT count (*)
  FROM [dbo].[zzzItem]


-- add new Private Label or Owned products to the match table
INSERT INTO pbi.item_cobra_xref
                         (item, item_subst, match_status_cd, match_type_cd, note_txt)
SELECT
-- TOP (10)
item, item AS item_subst, '' AS match_status_cd, 'AAAA' as match_type_cd, 'TC20260814' AS note_txt
FROM            [dbo].[BRS_Item] i
WHERE
    (
        ((SalesCategory) IN ('SMEQU', 'MERCH')) AND 
		((ItemStatus) = 'A') AND 
		(Excl_Code <> 'BRANDED' OR i.comm_group_eps_cd  = 'EPSPRI') AND 
        ((Est12MoSales) >= 1000) AND
		(not exists (select * from [pbi].[item_cobra_xref] m where m.item = i.item and m.item = m.item_subst ))  and
		(1=1)
    )
GO

-- add new Private Label or Owned products to the match table (what is this?)

INSERT INTO pbi.item_cobra_xref
                         (item, item_subst, match_status_cd, match_type_cd, note_txt)
SELECT
 -- TOP (10)
item, '' AS item_subst, '' AS match_status_cd, 'HSB3' as match_type_cd, 'TC20260814' AS note_txt
FROM            [dbo].[BRS_Item] i
WHERE
    (
        ((SalesCategory) IN ('SMEQU', 'MERCH')) AND 
		((ItemStatus) = 'A') AND 
		((Excl_Code) = 'BRANDED') AND 
		(i.StockingType = 'S') AND
		-- avoid jet burrs
		(i.comm_group_eps_cd <> 'EPSPRI') and
--        ((Est12MoSales) < 1000) AND
		(not exists (select * from [pbi].[item_cobra_xref] m where m.item = i.item  ))  and
		(1=1)
    )
GO

/*
-- added 14 Aug 26

BEGIN TRANSACTION
GO
ALTER TABLE pbi.item_cobra_xref ADD
	reviewed_ind bit NOT NULL CONSTRAINT DF_item_cobra_xref_reviewed_ind DEFAULT 0
GO
ALTER TABLE pbi.item_cobra_xref SET (LOCK_ESCALATION = TABLE)
GO
COMMIT
*/

-- truncate table zzzGroup

-- add new items from excel work
SELECT   TOP (10) zzzGroup.group1, zzzGroup.group2, zzzGroup.ID, pbi.item_cobra_xref.item
FROM     zzzGroup LEFT OUTER JOIN
             pbi.item_cobra_xref ON zzzGroup.group1 = pbi.item_cobra_xref.item AND zzzGroup.group2 = pbi.item_cobra_xref.item_subst
WHERE   (zzzGroup.group2 <> '.') AND (pbi.item_cobra_xref.item IS NULL)


INSERT INTO pbi.item_cobra_xref
             (item, item_subst, note_txt)
SELECT   TOP (10) zzzGroup.group1, zzzGroup.group2, 'DO20261106' AS Expr1
FROM     zzzGroup LEFT OUTER JOIN
             pbi.item_cobra_xref AS item_cobra_xref_1 ON zzzGroup.group1 = item_cobra_xref_1.item AND zzzGroup.group2 = item_cobra_xref_1.item_subst
WHERE   (zzzGroup.group2 <> '.') AND (item_cobra_xref_1.item IS NULL)
GO



SELECT
    BRS_Item.Item,
    Sum(BRS_TransactionDW.NetSalesAmt) AS SumOfNetSalesAmt
FROM
    (
        (
            zzzShipto2
            INNER JOIN BRS_Customer ON zzzShipto2.ST = BRS_Customer.BillTo
        )
        INNER JOIN BRS_TransactionDW ON BRS_Customer.ShipTo = BRS_TransactionDW.Shipto
    )
    INNER JOIN BRS_Item ON BRS_TransactionDW.Item = BRS_Item.Item
WHERE
    (
        (
            (BRS_TransactionDW.CalMonth) BETWEEN 202511 AND 202610
        )
        AND ((BRS_Item.SalesCategory) = 'MERCH')
    )
GROUP BY
    BRS_Item.Item
order by 2 desc


