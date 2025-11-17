<#
.SYNOPSIS
    MCP Server Query Script - Configurable mock/real server support
.DESCRIPTION
    Queries internal MCP server for business data (sales, inventory, customers)
    Supports both mock mode for testing and real server integration
.PARAMETER Report
    Type of report to generate (sales, revenue, etc.)
.PARAMETER Inventory
    Product ID or name to check inventory for
.PARAMETER Customer
    Customer ID or name to lookup
.PARAMETER Period
    Time period for the query (today, last7days, last30days, etc.)
#>

param(
    [string]$Report,
    [string]$Inventory,
    [string]$Customer,
    [string]$Period = "today"
)

# Load configuration
$configPath = Join-Path (Split-Path $PSScriptRoot -Parent) "config.json"
$config = $null

if (Test-Path $configPath) {
    try {
        $config = Get-Content $configPath -Raw | ConvertFrom-Json
    } catch {
        Write-Warning "Failed to load configuration. Using mock mode."
        $config = @{ mcp = @{ mode = "mock" } } | ConvertTo-Json | ConvertFrom-Json
    }
} else {
    Write-Warning "Configuration file not found. Using mock mode."
    $config = @{ mcp = @{ mode = "mock" } } | ConvertTo-Json | ConvertFrom-Json
}

$mcpMode = $config.mcp.mode
$serverUrl = $config.mcp.server_url
$useWindowsSSO = $config.mcp.use_windows_sso
$timeout = $config.mcp.timeout_seconds

# PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP
# Mock Mode Functions
# PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP

function Get-MockSalesReport {
    param([string]$Period)

    Write-Host "`nPPP Sales Report ($Period) PPP`n" -ForegroundColor Cyan

    $data = @(
        [PSCustomObject]@{ Date = "2025-11-16"; Revenue = '$14,200'; Units = 921; Margin = '32%' }
        [PSCustomObject]@{ Date = "2025-11-15"; Revenue = '$12,400'; Units = 842; Margin = '31%' }
        [PSCustomObject]@{ Date = "2025-11-14"; Revenue = '$11,900'; Units = 801; Margin = '29%' }
        [PSCustomObject]@{ Date = "2025-11-13"; Revenue = '$13,100'; Units = 877; Margin = '33%' }
        [PSCustomObject]@{ Date = "2025-11-12"; Revenue = '$10,800'; Units = 745; Margin = '28%' }
    )

    $data | Format-Table -AutoSize
    Write-Host "Total Revenue: $62,400 | Total Units: 4,186 | Avg Margin: 30.6%`n" -ForegroundColor Green
}

function Get-MockInventory {
    param([string]$ProductId)

    Write-Host "`nPPP Inventory Status: $ProductId PPP`n" -ForegroundColor Cyan

    $inventory = [PSCustomObject]@{
        Product = $ProductId
        SKU = "SKU-$(Get-Random -Min 10000 -Max 99999)"
        InStock = (Get-Random -Min 500 -Max 5000)
        Reserved = (Get-Random -Min 50 -Max 500)
        Available = (Get-Random -Min 400 -Max 4500)
        ReorderLevel = 250
        Status = 'In Stock'
        LastUpdated = (Get-Date).ToString("yyyy-MM-dd HH:mm")
    }

    $inventory | Format-List
}

function Get-MockCustomer {
    param([string]$CustomerId)

    Write-Host "`nPPP Customer Information: $CustomerId PPP`n" -ForegroundColor Cyan

    $customer = [PSCustomObject]@{
        CustomerID = $CustomerId
        Name = "Acme Corporation $(Get-Random -Min 100 -Max 999)"
        Tier = (Get-Random -Minimum 1 -Maximum 4 | ForEach-Object { @('Bronze', 'Silver', 'Gold', 'Platinum')[$_] })
        Status = 'Active'
        AccountSince = '2023-04-15'
        TotalOrders = (Get-Random -Min 50 -Max 500)
        LifetimeValue = "$$(Get-Random -Min 50000 -Max 500000)"
        LastOrder = (Get-Date).AddDays(-(Get-Random -Min 1 -Max 30)).ToString("yyyy-MM-dd")
        ContactEmail = "contact@acmecorp.com"
    }

    $customer | Format-List
}

# PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP
# Real Server Mode Functions
# PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP

function Invoke-MCPQuery {
    param(
        [string]$Endpoint,
        [hashtable]$Parameters
    )

    try {
        $uri = "$serverUrl/api/$Endpoint"
        $queryString = ($Parameters.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join "&"
        if ($queryString) {
            $uri += "?$queryString"
        }

        Write-Verbose "Querying MCP server: $uri"

        $requestParams = @{
            Uri = $uri
            Method = 'GET'
            TimeoutSec = $timeout
        }

        # Use Windows SSO authentication if configured
        if ($useWindowsSSO) {
            $requestParams.UseDefaultCredentials = $true
        }

        $response = Invoke-RestMethod @requestParams
        return $response
    } catch {
        Write-Error "Failed to query MCP server: $_"
        Write-Error "Endpoint: $Endpoint"
        Write-Error "Parameters: $($Parameters | ConvertTo-Json -Compress)"
        throw
    }
}

function Get-RealSalesReport {
    param([string]$Period)

    Write-Host "`nPPP Sales Report ($Period) PPP`n" -ForegroundColor Cyan

    try {
        $response = Invoke-MCPQuery -Endpoint "reports/sales" -Parameters @{
            period = $Period
        }

        if ($response.data) {
            $response.data | Format-Table -AutoSize

            if ($response.summary) {
                Write-Host "`nSummary:" -ForegroundColor Green
                $response.summary | Format-List
            }
        } else {
            Write-Warning "No data returned from server"
        }
    } catch {
        Write-Error "Failed to retrieve sales report: $_"
    }
}

function Get-RealInventory {
    param([string]$ProductId)

    Write-Host "`nPPP Inventory Status: $ProductId PPP`n" -ForegroundColor Cyan

    try {
        $response = Invoke-MCPQuery -Endpoint "inventory/check" -Parameters @{
            product = $ProductId
        }

        if ($response) {
            $response | Format-List
        } else {
            Write-Warning "No inventory data found for product: $ProductId"
        }
    } catch {
        Write-Error "Failed to retrieve inventory: $_"
    }
}

function Get-RealCustomer {
    param([string]$CustomerId)

    Write-Host "`nPPP Customer Information: $CustomerId PPP`n" -ForegroundColor Cyan

    try {
        $response = Invoke-MCPQuery -Endpoint "customers/lookup" -Parameters @{
            id = $CustomerId
        }

        if ($response) {
            $response | Format-List
        } else {
            Write-Warning "No customer found with ID: $CustomerId"
        }
    } catch {
        Write-Error "Failed to retrieve customer information: $_"
    }
}

# PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP
# Main Query Logic
# PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP

Write-Verbose "MCP Query Mode: $mcpMode"

if ($Report) {
    if ($mcpMode -eq "mock") {
        Get-MockSalesReport -Period $Period
    } else {
        Get-RealSalesReport -Period $Period
    }
}
elseif ($Inventory) {
    if ($mcpMode -eq "mock") {
        Get-MockInventory -ProductId $Inventory
    } else {
        Get-RealInventory -ProductId $Inventory
    }
}
elseif ($Customer) {
    if ($mcpMode -eq "mock") {
        Get-MockCustomer -CustomerId $Customer
    } else {
        Get-RealCustomer -CustomerId $Customer
    }
}
else {
    Write-Host @"
PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP
MCP Query Tool - Mode: $($mcpMode.ToUpper())
PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP

Usage:
  .\mcp-query.ps1 -Report sales -Period last7days
  .\mcp-query.ps1 -Inventory "PROD-12345"
  .\mcp-query.ps1 -Customer "CUST-67890"

Parameters:
  -Report <type>       Generate a report (sales, revenue, etc.)
  -Inventory <id>      Check inventory for a product
  -Customer <id>       Lookup customer information
  -Period <period>     Time period (today, last7days, last30days, etc.)

Configuration:
  Mode: $mcpMode
  Server: $serverUrl
  Authentication: $(if ($useWindowsSSO) { 'Windows SSO' } else { 'None' })

To switch between mock and real server, edit config.json:
  { "mcp": { "mode": "mock" } }  or  { "mcp": { "mode": "real" } }

PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP
"@ -ForegroundColor Cyan
}
