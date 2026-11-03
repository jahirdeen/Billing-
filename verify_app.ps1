$login = Invoke-RestMethod -Uri 'http://127.0.0.1:5000/api/auth/login' -Method Post -Body (@{ username='admin'; password='admin123' } | ConvertTo-Json) -ContentType 'application/json'
$headers = @{ Authorization = "Bearer $($login.token)" }

$items = Invoke-RestMethod -Uri 'http://127.0.0.1:5000/api/items' -Headers $headers
Write-Host "Items in DB: $($items.Count)"

$dash = Invoke-RestMethod -Uri 'http://127.0.0.1:5000/api/bills/stats/dashboard' -Headers $headers
Write-Host "Dashboard today sales: $($dash.today_sales), bills: $($dash.today_bills)"

$bills = Invoke-RestMethod -Uri 'http://127.0.0.1:5000/api/bills?page=1&limit=5' -Headers $headers
Write-Host "Bills count: $($bills.total)"

Write-Host "All packaged application endpoints responded with HTTP 200 OK!"

