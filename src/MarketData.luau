--!strict
-- HRIDOY TRADING | Market Data
-- Local demo snapshots only. This is not a live market feed.
local MarketData = {}
MarketData.DataMode = "DEMO"
MarketData.IsLive = false
MarketData.Assets = {
    { symbol = "BTC", name = "Bitcoin", category = "Crypto", price = 67400.00 },
    { symbol = "ETH", name = "Ethereum", category = "Crypto", price = 3520.00 },
    { symbol = "BNB", name = "BNB", category = "Crypto", price = 590.00 },
    { symbol = "SOL", name = "Solana", category = "Crypto", price = 148.00 },
    { symbol = "XRP", name = "XRP", category = "Crypto", price = 0.52 },
    { symbol = "ADA", name = "Cardano", category = "Crypto", price = 0.44 },
    { symbol = "DOGE", name = "Dogecoin", category = "Crypto", price = 0.16 },
    { symbol = "AVAX", name = "Avalanche", category = "Crypto", price = 36.00 },
    { symbol = "LINK", name = "Chainlink", category = "Crypto", price = 17.50 },
    { symbol = "DOT", name = "Polkadot", category = "Crypto", price = 7.20 },
    { symbol = "LTC", name = "Litecoin", category = "Crypto", price = 82.00 },
    { symbol = "TRX", name = "TRON", category = "Crypto", price = 0.12 },
    { symbol = "XAUUSD", name = "Gold", category = "Forex", price = 2325.00 },
    { symbol = "XAGUSD", name = "Silver", category = "Forex", price = 29.40 },
    { symbol = "USOIL", name = "Crude Oil", category = "Forex", price = 78.50 },
    { symbol = "UKOIL", name = "Brent Oil", category = "Forex", price = 82.10 },
    { symbol = "EURUSD", name = "Euro / US Dollar", category = "Forex", price = 1.0800 },
    { symbol = "GBPUSD", name = "British Pound / US Dollar", category = "Forex", price = 1.2700 },
    { symbol = "USDJPY", name = "US Dollar / Japanese Yen", category = "Forex", price = 157.00 },
    { symbol = "AUDUSD", name = "Australian Dollar / US Dollar", category = "Forex", price = 0.6650 },
}
function MarketData.GetBySymbol(symbol)
    for _, asset in ipairs(MarketData.Assets) do
        if asset.symbol == symbol then return asset end
    end
    return nil
end
function MarketData.GetByCategory(category)
    local result = {}
    for _, asset in ipairs(MarketData.Assets) do
        if asset.category == category then table.insert(result, asset) end
    end
    return result
end
function MarketData.GetCrypto()
    return MarketData.GetByCategory("Crypto")
end
return MarketData
