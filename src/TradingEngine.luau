--!strict
-- HRIDOY TRADING | Virtual Trading Engine
-- Session-memory wallet. Starting balance is intentionally zero.
local TradingEngine = {}
TradingEngine.StartingBalance = 0
local accounts = {}

local function account_for(playerId)
    if not accounts[playerId] then
        accounts[playerId] = {
            balance = 0, spot = {}, futures = {}, history = {}, nextPositionId = 1,
        }
    end
    return accounts[playerId]
end

local function valid_number(n)
    return type(n) == "number" and n == n and n > 0 and n < math.huge
end

function TradingEngine.GetWallet(playerId)
    local a = account_for(playerId)
    return { balance = a.balance, positions = a.spot, futures = a.futures }
end

function TradingEngine.SpotBuy(playerId, asset, quantity)
    local a = account_for(playerId)
    if not asset or not valid_number(asset.price) then return false, "Invalid asset" end
    if not valid_number(quantity) then return false, "Invalid quantity" end
    local cost = asset.price * quantity
    if cost > a.balance then return false, "Insufficient wallet balance" end
    a.balance -= cost
    a.spot[asset.symbol] = (a.spot[asset.symbol] or 0) + quantity
    table.insert(a.history, { type = "SPOT BUY", symbol = asset.symbol, quantity = quantity, price = asset.price, total = cost })
    return true, "Spot buy successful"
end

function TradingEngine.SpotSell(playerId, asset, quantity)
    local a = account_for(playerId)
    if not asset or not valid_number(asset.price) then return false, "Invalid asset" end
    if not valid_number(quantity) then return false, "Invalid quantity" end
    local owned = a.spot[asset.symbol] or 0
    if quantity > owned then return false, "Not enough assets to sell" end
    local total = asset.price * quantity
    a.balance += total
    a.spot[asset.symbol] = math.max(0, owned - quantity)
    table.insert(a.history, { type = "SPOT SELL", symbol = asset.symbol, quantity = quantity, price = asset.price, total = total })
    return true, "Spot sell successful"
end

function TradingEngine.OpenFutures(playerId, asset, direction, margin, leverage)
    local a = account_for(playerId)
    if not asset or not valid_number(asset.price) then return false, "Invalid contract" end
    if direction ~= "LONG" and direction ~= "SHORT" then return false, "Invalid direction" end
    if not valid_number(margin) then return false, "Invalid margin" end
    if not valid_number(leverage) or leverage < 1 or leverage > 100 then return false, "Leverage must be 1x to 100x" end
    if margin > a.balance then return false, "Insufficient wallet balance" end
    a.balance -= margin
    local p = {
        id = a.nextPositionId, symbol = asset.symbol, direction = direction,
        entryPrice = asset.price, margin = margin, leverage = leverage,
        quantity = (margin * leverage) / asset.price,
    }
    a.nextPositionId += 1
    table.insert(a.futures, p)
    table.insert(a.history, { type = "FUTURES OPEN", symbol = asset.symbol, direction = direction, margin = margin, leverage = leverage, entryPrice = asset.price })
    return true, "Futures position opened"
end

function TradingEngine.GetFuturesPnL(position, price)
    if not position or not valid_number(price) then return 0 end
    local diff = price - position.entryPrice
    if position.direction == "SHORT" then diff = -diff end
    return diff * position.quantity
end

function TradingEngine.CloseFutures(playerId, positionId, price)
    local a = account_for(playerId)
    if not valid_number(price) then return false, "Invalid market price" end
    for i, p in ipairs(a.futures) do
        if p.id == positionId then
            local pnl = TradingEngine.GetFuturesPnL(p, price)
            a.balance += math.max(0, p.margin + pnl)
            table.insert(a.history, { type = "FUTURES CLOSE", symbol = p.symbol, direction = p.direction, pnl = pnl, exitPrice = price })
            table.remove(a.futures, i)
            return true, pnl
        end
    end
    return false, "Position not found"
end

function TradingEngine.GetPortfolio(playerId, assets)
    local a = account_for(playerId)
    local prices = {}
    for _, item in ipairs(assets or {}) do prices[item.symbol] = item.price end
    local spotValue = 0
    for symbol, qty in pairs(a.spot) do spotValue += qty * (prices[symbol] or 0) end
    local lockedMargin, pnl = 0, 0
    for _, p in ipairs(a.futures) do
        lockedMargin += p.margin
        pnl += TradingEngine.GetFuturesPnL(p, prices[p.symbol] or p.entryPrice)
    end
    return {
        balance = a.balance, spotValue = spotValue, futuresMargin = lockedMargin,
        unrealizedPnL = pnl, equity = a.balance + spotValue + lockedMargin + pnl,
    }
end

function TradingEngine.GetHistory(playerId)
    return account_for(playerId).history
end

return TradingEngine
