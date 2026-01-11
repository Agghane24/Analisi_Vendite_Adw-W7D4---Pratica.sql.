USE adw;

-- 1. Vista Product 
CREATE OR REPLACE VIEW Product AS
SELECT 
p.ProductKey, 
p.EnglishProductName AS NomeProdotto, 
ps.EnglishProductSubcategoryName AS NomeSottocategoria, 
pc.EnglishProductCategoryName AS NomeCategoria
FROM DimProduct p
JOIN DimProductSubcategory ps ON p.ProductSubcategoryKey = ps.ProductSubcategoryKey
JOIN DimProductCategory pc ON ps.ProductCategoryKey = pc.ProductCategoryKey;

-- 2. Vista Reseller (AGGIUNTA LA REGIONE)
CREATE OR REPLACE VIEW Reseller AS
SELECT 
r.ResellerKey, 
r.ResellerName AS NomeRivenditore, 
g.City AS Citta,
g.EnglishCountryRegionName AS Regione -- Aggiunto come da traccia
FROM DimReseller r
JOIN DimGeography g ON r.GeographyKey = g.GeographyKey;

-- 3. Vista Sales (AGGIUNTO IL PROFITTO)
CREATE OR REPLACE VIEW Sales AS
SELECT 
fs.SalesOrderNumber,
fs.OrderDate,
fs.OrderQuantity,
fs.SalesAmount AS Fatturato, 
fs.TotalProductCost AS Costo,
(fs.SalesAmount - fs.TotalProductCost) AS Profitto, -- Calcolo richiesto spesso
fs.ProductKey,
fs.ResellerKey
FROM FactResellerSales fs;

-- 4. Query Finale di Analisi (Verifica fatturato e profitto per Categoria)
SELECT 
p.NomeCategoria, 
SUM(s.Fatturato) AS TotaleFatturato,
SUM(s.Profitto) AS TotaleProfitto
FROM Sales s
JOIN Product p ON s.ProductKey = p.ProductKey
GROUP BY p.NomeCategoria
ORDER BY TotaleFatturato DESC;


SELECT 
r.Regione, 
SUM(s.Fatturato) AS TotaleFatturato
FROM Sales s
JOIN Reseller r ON s.ResellerKey = r.ResellerKey
GROUP BY r.Regione
ORDER BY TotaleFatturato DESC;


SELECT 
p.NomeProdotto, 
SUM(s.Profitto) AS ProfittoTotale
FROM Sales s
JOIN Product p ON s.ProductKey = p.ProductKey
GROUP BY p.NomeProdotto
ORDER BY ProfittoTotale DESC
LIMIT 5;