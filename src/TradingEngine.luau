-- =========================================
-- HRIDOY TRADING
-- Trading Engine
-- Version: 0.1.0
-- =========================================

local TradingEngine = {}

TradingEngine.StartingBalance = 100000

local accounts = {}

local function getAccount(playerId)
    if not accounts[playerId] then
        accounts[playerId] = {
            balance = TradingEngine.StartingBalance,
            positions = {},
            history = {}
        }
    end

    return accounts[playerId]
end

-- GET WALLET
function TradingEngine.GetWallet(playerId)
    local account = getAccount(playerId)

    return {
        balance = account.balance,
        positions = account.positions
    }
end

-- SPOT BUY
function TradingEngine.SpotBuy(playerId, asset, quantity)
    local account = getAccount(playerId)

    if not asset or not asset.price then
        return false, "Invalid asset"
    end

    if type(quantity) ~= "number" or quantity <= 0 then
        return false, "Invalid quantity"
    end

    local cost = asset.price * quantity

    if cost > account.balance then
        return false, "Insufficient balance"
    end

    account.balance = account.balance - cost

    account.positions[asset.symbol] =
        (account.positions[asset.symbol] or 0) + quantity

    table.insert(account.history, {
        type = "SPOT BUY",
        symbol = asset.symbol,
        quantity = quantity,
        price = asset.price,
        total = cost
    })

    return true, "Purchase successful"
end

-- SPOT SELL
function TradingEngine.SpotSell(playerId, asset, quantity)
    local account = getAccount(playerId)

    if not asset or not asset.price then
        return false, "Invalid asset"
    end

    if type(quantity) ~= "number" or quantity <= 0 then
        return false, "Invalid quantity"
    end

    local owned = account.positions[asset.symbol] or 0

    if quantity > owned then
        return false, "Not enough assets"
    end

    local revenue = asset.price * quantity

    account.balance = account.balance + revenue
    account.positions[asset.symbol] = owned - quantity

    table.insert(account.history, {
        type = "SPOT SELL",
        symbol = asset.symbol,
        quantity = quantity,
        price = asset.price,
        total = revenue
    })

    return true, "Sale successful"
end

-- FUTURES OPEN
function TradingEngine.OpenFutures(
    playerId,
    asset,
    direction,
    margin,
    leverage
)
    local account = getAccount(playerId)

    if not asset or not asset.price then
        return false, "Invalid asset"
    end

    if direction ~= "LONG" and direction ~= "SHORT" then
        return false, "Invalid direction"
    end

    if type(margin) ~= "number" or margin <= 0 then
        return false, "Invalid margin"
    end

    if type(leverage) ~= "number"
        or leverage < 1
        or leverage > 100 then
        return false, "Leverage must be between 1x and 100x"
    end

    if margin > account.balance then
        return false, "Insufficient balance"
    end

    account.balance = account.balance - margin

    local position = {
        symbol = asset.symbol,
        direction = direction,
        entryPrice = asset.price,
        margin = margin,
        leverage = leverage,
        quantity = (margin * leverage) / asset.price
    }

    table.insert(account.positions, position)

    table.insert(account.history, {
        type = "FUTURES OPEN",
        symbol = asset.symbol,
        direction = direction,
        margin = margin,
        leverage = leverage,
        entryPrice = asset.price
    })

    return true, "Futures position opened"
end

-- FUTURES UNREALIZED PNL
function TradingEngine.GetFuturesPnL(position, currentPrice)
    if not position or not currentPrice then
        return 0
    end

    local difference = currentPrice - position.entryPrice

    if position.direction == "SHORT" then
        difference = -difference
    end

    return difference * position.quantity
end

-- CLOSE FUTURES
function TradingEngine.CloseFutures(
    playerId,
    positionIndex,
    currentPrice
)
    local account = getAccount(playerId)
    local position = account.positions[positionIndex]

    if not position then
        return false, "Position not found"
    end

    local pnl = TradingEngine.GetFuturesPnL(
        position,
        currentPrice
    )

    local returnedMargin = math.max(0, position.margin + pnl)

    account.balance = account.balance + returnedMargin

    table.insert(account.history, {
        type = "FUTURES CLOSE",
        symbol = position.symbol,
        pnl = pnl,
        exitPrice = currentPrice
    })

    table.remove(account.positions, positionIndex)

    return true, pnl
end

-- TRADE HISTORY
function TradingEngine.GetHistory(playerId)
    local account = getAccount(playerId)

    return account.history
end

return TradingEngine


