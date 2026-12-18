# Regenerates sales_2025.csv. Fixed seed (42), so the output is identical on every run.
$dir = $PSScriptRoot
$rng = New-Object System.Random 42
$regions = @{ "North"=1.15; "South"=0.9; "East"=1.05; "West"=1.25; "Central"=0.8 }
$products = @(
 @("Electronics","Laptop",950,0.72), @("Electronics","Headphones",120,0.55), @("Electronics","Smartphone",700,0.68),
 @("Furniture","Office Chair",230,0.6), @("Furniture","Desk",340,0.62), @("Furniture","Bookshelf",150,0.58),
 @("Clothing","Jacket",95,0.45), @("Clothing","Sneakers",80,0.5), @("Clothing","T-Shirt",22,0.35),
 @("Groceries","Coffee Beans",18,0.4), @("Groceries","Olive Oil",12,0.42), @("Groceries","Snack Box",9,0.38))
$channels = @("Online","Retail Store","Wholesale")
$season = @(0.8,0.75,0.9,0.95,1.0,1.0,0.95,1.0,1.05,1.1,1.35,1.6)
$rows = New-Object System.Collections.Generic.List[string]
$rows.Add("OrderID,OrderDate,Region,Channel,Category,Product,Units,UnitPrice,Revenue,Cost,Profit")
$id = 10000
$start = Get-Date "2025-01-01"
for ($d=0; $d -lt 365; $d++) {
  $date = $start.AddDays($d); $m = $date.Month - 1
  $orders = [int](6 * $season[$m] + $rng.Next(0,4))
  for ($o=0; $o -lt $orders; $o++) {
    $id++
    $p = $products[$rng.Next(0,$products.Count)]
    $reg = @($regions.Keys)[$rng.Next(0,5)]
    $ch = $channels[$rng.Next(0,3)]
    $units = [int]([Math]::Max(1, $rng.Next(1,8) * $regions[$reg] * $(if($ch -eq "Wholesale"){3}else{1})))
    $price = [Math]::Round($p[2] * (0.9 + $rng.NextDouble()*0.2), 2)
    $rev = [Math]::Round($units*$price,2); $cost = [Math]::Round($rev*$p[3],2); $profit=[Math]::Round($rev-$cost,2)
    $rows.Add("$id,$($date.ToString('yyyy-MM-dd')),$reg,$ch,$($p[0]),$($p[1]),$units,$price,$rev,$cost,$profit")
  }
}
[IO.File]::WriteAllLines("$dir\sales_2025.csv", $rows, (New-Object Text.UTF8Encoding $false))
"Wrote $($rows.Count - 1) rows to $dir\sales_2025.csv"
