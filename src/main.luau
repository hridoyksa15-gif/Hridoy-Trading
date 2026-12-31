-- =========================================
-- HRIDOY TRADING
-- VISE Phone App Integration
-- Version: 0.1.0
-- =========================================

local PhoneApp = require("phone_app")
local GameUI = require("game_ui")

local MarketData = require("MarketData")
local TradingEngine = require("TradingEngine")

local PLAYER_ID = "hridoy"

-- IMPORTANT:
-- Replace this with a valid image path available to VISE.
local ICON_PATH = "scripts/assets/trading.png"

local app = nil
local last_message = "Welcome to Hridoy Trading"

local function money(value)
    return string.format("$%.2f", value or 0)
end

local function get_asset(symbol)
    return MarketData.GetBySymbol(symbol)
end

local function set_screen(title, rows)
    if app == nil then
        return
    end

    app.title = title
    app:set_rows(rows)
end

local show_home
local show_market
local show_trade
local show_wallet
local show_history

local function trade_result(ok, message)
    last_message = message
    show_home()
end

local function spot_buy(symbol, quantity)
    local asset = get_asset(symbol)
    local ok, message =
        TradingEngine.SpotBuy(PLAYER_ID, asset, quantity)

    trade_result(ok, message)
end

local function spot_sell(symbol, quantity)
    local asset = get_asset(symbol)
    local ok, message =
        TradingEngine.SpotSell(PLAYER_ID, asset, quantity)

    trade_result(ok, message)
end

local function open_futures(direction)
    local asset = get_asset("BTC")

    local ok, message = TradingEngine.OpenFutures(
        PLAYER_ID,
        asset,
        direction,
        500,
        5
    )

    trade_result(ok, message)
end

show_home = function()
    local wallet = TradingEngine.GetWallet(PLAYER_ID)
    local btc = get_asset("BTC")
    local eth = get_asset("ETH")

    set_screen("Hridoy Trading", {
        {
            kind = "header",
            label = "VIRTUAL ACCOUNT"
        },
        {
            kind = "info",
            label = "Balance: " .. money(wallet.balance)
        },
        {
            kind = "info",
            label = last_message
        },
        {
            kind = "header",
            label = "MARKET OVERVIEW"
        },
        {
            kind = "info",
            label = "BTC: " .. money(btc.price)
        },
        {
            kind = "info",
            label = "ETH: " .. money(eth.price)
        },
        {
            kind = "action",
            label = "Market",
            on_select = show_market
        },
        {
            kind = "action",
            label = "Spot Trading",
            on_select = show_trade
        },
        {
            kind = "action",
            label = "Wallet",
            on_select = show_wallet
        },
        {
            kind = "action",
            label = "History",
            on_select = show_history
        }
    })
end

show_market = function()
    local rows = {
        {
            kind = "header",
            label = "CRYPTO MARKET"
        }
    }

    for _, asset in ipairs(MarketData.Assets) do
        if asset.category == "Crypto" then
            table.insert(rows, {
                kind = "info",
                label = asset.symbol .. "  " .. money(asset.price)
            })
        end
    end

    table.insert(rows, {
        kind = "action",
        label = "Back to Home",
        on_select = show_home
    })

    set_screen("Market", rows)
end

show_trade = function()
    set_screen("Spot & Futures", {
        {
            kind = "header",
            label = "SPOT BUY / SELL"
        },
        {
            kind = "action",
            label = "Buy BTC 0.001",
            on_select = function()
                spot_buy("BTC", 0.001)
            end
        },
        {
            kind = "action",
            label = "Sell BTC 0.001",
            on_select = function()
                spot_sell("BTC", 0.001)
            end
        },
        {
            kind = "action",
            label = "Buy ETH 0.01",
            on_select = function()
                spot_buy("ETH", 0.01)
            end
        },
        {
            kind = "action",
            label = "Sell ETH 0.01",
            on_select = function()
                spot_sell("ETH", 0.01)
            end
        },
        {
            kind = "header",
            label = "BTC FUTURES"
        },
        {
            kind = "action",
            label = "Open LONG 5x",
            on_select = function()
                open_futures("LONG")
            end
        },
        {
            kind = "action",
            label = "Open SHORT 5x",
            on_select = function()
                open_futures("SHORT")
            end
        },
        {
            kind = "action",
            label = "Back to Home",
            on_select = show_home
        }
    })
end

show_wallet = function()
    local wallet = TradingEngine.GetWallet(PLAYER_ID)
    local rows = {
        {
            kind = "header",
            label = "VIRTUAL WALLET"
        },
        {
            kind = "info",
            label = "Available: " .. money(wallet.balance)
        },
        {
            kind = "header",
            label = "YOUR ASSETS"
        }
    }

    for symbol, value in pairs(wallet.positions) do
        if type(symbol) == "string" and type(value) == "number" then
            table.insert(rows, {
                kind = "info",
                label = symbol .. ": " .. tostring(value)
            })
        elseif type(value) == "table" then
            table.insert(rows, {
                kind = "info",
                label = value.symbol .. " " .. value.direction
            })
        end
    end

    table.insert(rows, {
        kind = "action",
        label = "Back to Home",
        on_select = show_home
    })

    set_screen("Wallet", rows)
end

show_history = function()
    local history = TradingEngine.GetHistory(PLAYER_ID)
    local rows = {
        {
            kind = "header",
            label = "TRADE HISTORY"
        }
    }

    if #history == 0 then
        table.insert(rows, {
            kind = "info",
            label = "No trades yet"
        })
    else
        for i = #history, math.max(1, #history - 7), -1 do
            local item = history[i]
            table.insert(rows, {
                kind = "info",
                label = item.type .. " " .. item.symbol
            })
        end
    end

    table.insert(rows, {
        kind = "action",
        label = "Back to Home",
        on_select = show_home
    })

    set_screen("History", rows)
end

local function open_app()
    if app == nil then
        app = PhoneApp.create_app({
            id = "hridoy-trading",
            title = "Hridoy Trading",
            subtitle = "Virtual Trading",
            on_back = function()
                app.visible = false
            end
        })
    end

    app.visible = true
    show_home()
end

-- Register the app on the GTA phone.
local phone_id, register_error = PhoneApp.register_home({
    id = "hridoy-trading",
    label = "Trading",
    icon_path = ICON_PATH,
    on_open = function()
        open_app()
    end
})

if phone_id == nil then
    vise.log(
        "Hridoy Trading registration failed: "
        .. tostring(register_error)
    )
else
    vise.log("Hridoy Trading registered successfully")
end

-- VISE update loop.
vise.on_tick(function()
    GameUI.update()

    if app ~= nil and app.visible then
        app:handle_input()
        app:draw()
    end
end)

vise.log("Hridoy Trading loaded")
