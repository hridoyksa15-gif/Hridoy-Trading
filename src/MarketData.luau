
-- =========================================
-- HRIDOY TRADING
-- Market Data System
-- Version: 0.1.0
-- =========================================

local MarketData = {}

MarketData.Assets = {

    -- CRYPTO
    {
        symbol = "BTC",
        name = "Bitcoin",
        category = "Crypto",
        price = 67400.00,
        volatility = 0.035
    },
    {
        symbol = "ETH",
        name = "Ethereum",
        category = "Crypto",
        price = 3520.00,
        volatility = 0.042
    },
    {
        symbol = "BNB",
        name = "BNB",
        category = "Crypto",
        price = 590.00,
        volatility = 0.038
    },
    {
        symbol = "SOL",
        name = "Solana",
        category = "Crypto",
        price = 148.00,
        volatility = 0.055
    },
    {
        symbol = "XRP",
        name = "XRP",
        category = "Crypto",
        price = 0.52,
        volatility = 0.050
    },
    {
        symbol = "ADA",
        name = "Cardano",
        category = "Crypto",
        price = 0.44,
        volatility = 0.048
    },
    {
        symbol = "DOGE",
        name = "Dogecoin",
        category = "Crypto",
        price = 0.16,
        volatility = 0.060
    },
    {
        symbol = "AVAX",
        name = "Avalanche",
        category = "Crypto",
        price = 36.00,
        volatility = 0.052
    },
    {
        symbol = "LINK",
        name = "Chainlink",
        category = "Crypto",
        price = 17.50,
        volatility = 0.045
    },
    {
        symbol = "DOT",
        name = "Polkadot",
        category = "Crypto",
        price = 7.20,
        volatility = 0.047
    },
    {
        symbol = "LTC",
        name = "Litecoin",
        category = "Crypto",
        price = 82.00,
        volatility = 0.040
    },
    {
        symbol = "TRX",
        name = "TRON",
        category = "Crypto",
        price = 0.12,
        volatility = 0.032
    },

    -- FOREX & COMMODITIES
    {
        symbol = "XAUUSD",
        name = "Gold",
        category = "Forex",
        price = 2325.00,
        volatility = 0.009
    },
    {
        symbol = "XAGUSD",
        name = "Silver",
        category = "Forex",
        price = 29.40,
        volatility = 0.018
    },
    {
        symbol = "USOIL",
        name = "Crude Oil",
        category = "Forex",
        price = 78.50,
        volatility = 0.022
    },
    {
        symbol = "UKOIL",
        name = "Brent Oil",
        category = "Forex",
        price = 82.10,
        volatility = 0.020
    },
    {
        symbol = "EURUSD",
        name = "Euro / US Dollar",
        category = "Forex",
        price = 1.0800,
        volatility = 0.004
    },
    {
        symbol = "GBPUSD",
        name = "British Pound / US Dollar",
        category = "Forex",
        price = 1.2700,
        volatility = 0.005
    },
    {
        symbol = "USDJPY",
        name = "US Dollar / Japanese Yen",
        category = "Forex",
        price = 157.00,
        volatility = 0.004
    },
    {
        symbol = "AUDUSD",
        name = "Australian Dollar / US Dollar",
        category = "Forex",
        price = 0.6650,
        volatility = 0.005
    },
}

-- FIND ASSET BY SYMBOL
function MarketData.GetBySymbol(symbol)

    for _, asset in ipairs(MarketData.Assets) do

        if asset.symbol == symbol then
            return asset
        end

    end

    return nil
end

-- GET ASSETS BY CATEGORY
function MarketData.GetByCategory(category)

    local result = {}

    for _, asset in ipairs(MarketData.Assets) do

        if asset.category == category then
            table.insert(result, asset)
        end

    end

    return result
end

return MarketData

