--!strict
-- HRIDOY TRADING | VISE Phone App
-- Virtual trading only. GTA VI cash transfers are blocked until a verified
-- player-cash API is available in the installed VISE runtime.

local PhoneApp = require("phone_app")
local GameUI = require("game_ui")
local MarketData = require("MarketData")
local TradingEngine = require("TradingEngine")

local PLAYER_ID = "hridoy"
local ICON_PATH = "scripts/assets/trading.png"
local app = nil
local lastMessage = "Welcome to Hridoy Trading"

local spotSymbol = "BTC"
local spotAmountIndex = 1
local spotAmount = 100
local depositAmountIndex = 1
local futuresSymbol = "BTC"
local futuresDirection = "LONG"
local futuresLeverage = 5
local futuresMargin = 100
local withdrawPercent = 100

local AMOUNTS = { "$100", "$250", "$500", "$1,000" }
local LEVERAGES = { "2x", "5x", "10x", "20x" }
local DIRECTIONS = { "LONG", "SHORT" }
local WITHDRAWALS = { "25%", "50%", "75%", "MAX" }

local C = {
    bg = {0.025,0.035,0.065,0.99}, header = {0.045,0.075,0.14,1},
    blue = {0.10,0.55,1,1}, blueSoft = {0.08,0.22,0.38,0.96},
    row = {0.055,0.075,0.12,0.98}, selected = {0.075,0.22,0.39,1},
    white = {0.93,0.96,1,1}, muted = {0.56,0.65,0.78,1},
    green = {0.22,0.86,0.58,1}, red = {0.98,0.34,0.40,1},
}

local function log(s) pcall(vise.log, "[Hridoy Trading] " .. tostring(s)) end
local function cash(n) return string.format("$%.2f", n or 0) end
local function asset_for(symbol) return MarketData.GetBySymbol(symbol) end
local function crypto_symbols()
    local t = {}
    for _, a in ipairs(MarketData.GetCrypto()) do table.insert(t, a.symbol) end
    return t
end
local function all_symbols()
    local t = {}
    for _, a in ipairs(MarketData.Assets) do table.insert(t, a.symbol) end
    return t
end
local function set_page(title, rows)
    if not app then return end
    app.title = title
    app.selected = 0
    app:set_rows(rows)
end

local dashboard, deposit, withdraw, spot, futures, portfolio, history, market

local function back()
    return {kind="action",label="Back to Dashboard",detail="HOME",on_select=dashboard}
end

dashboard = function()
    local summary = TradingEngine.GetPortfolio(PLAYER_ID, MarketData.Assets)
    set_page("Hridoy Trading", {
        {kind="header",label="YOUR EXCHANGE"},
        {kind="action",label="Deposit Funds",detail="GAME CASH",on_select=deposit},
        {kind="action",label="Withdraw Funds",detail="TO GAME CASH",on_select=withdraw},
        {kind="header",label="TRADE"},
        {kind="action",label="Spot Trading",detail="BUY / SELL",on_select=spot},
        {kind="action",label="Futures Trading",detail="LONG / SHORT",on_select=futures},
        {kind="header",label="ACCOUNT"},
        {kind="action",label="Portfolio",detail=cash(summary.equity),on_select=portfolio},
        {kind="action",label="Transaction History",detail=tostring(#TradingEngine.GetHistory(PLAYER_ID)),on_select=history},
        {kind="action",label="Market Watch",detail="20 ASSETS",on_select=market},
    })
end

deposit = function()
    local wallet = TradingEngine.GetWallet(PLAYER_ID)
    set_page("Deposit Funds", {
        {kind="header",label="ADD TO TRADING WALLET"},
        {kind="info",label="Source: GTA VI Game Cash"},
        {kind="info",label="Wallet: " .. cash(wallet.balance)},
        {kind="info",label="Cash API: NOT VERIFIED"},
        {kind="choice",label="Deposit Amount",choices=AMOUNTS,value=depositAmountIndex,
            on_change=function(v) depositAmountIndex=v; deposit() end},
        {kind="info",label="Selected: " .. AMOUNTS[depositAmountIndex]},
        {kind="info",label="No game money will be changed."},
        {kind="action",label="Confirm Deposit",detail="DISABLED",on_select=function()
            lastMessage = "Deposit blocked: no verified GTA VI player-cash API."
            deposit()
        end},
        {kind="info",label=lastMessage},
        back(),
    })
end

withdraw = function()
    local wallet = TradingEngine.GetWallet(PLAYER_ID)
    set_page("Withdraw Funds", {
        {kind="header",label="RETURN TO GAME CASH"},
        {kind="info",label="Available: " .. cash(wallet.balance)},
        {kind="choice",label="Withdrawal Amount",choices=WITHDRAWALS,value=withdrawPercent == 25 and 1 or withdrawPercent == 50 and 2 or withdrawPercent == 75 and 3 or 4,
            on_change=function(v) withdrawPercent=({25,50,75,100})[v]; withdraw() end},
        {kind="info",label="Requested: " .. cash(wallet.balance * withdrawPercent / 100)},
        {kind="info",label="Destination: GTA VI Game Cash"},
        {kind="action",label="Review Withdrawal",detail="CHECK",on_select=function()
            if wallet.balance <= 0 then lastMessage="Your trading wallet is empty."
            else lastMessage="Withdrawal blocked: GTA VI cash API is not verified." end
            withdraw()
        end},
        {kind="info",label=lastMessage},
        back(),
    })
end

spot = function()
    local asset = asset_for(spotSymbol) or MarketData.Assets[1]
    set_page("Spot Trading", {
        {kind="header",label="SPOT MARKET | DEMO PRICES"},
        {kind="choice",label="Asset",choices=all_symbols(),value=(function()
            for i,a in ipairs(MarketData.Assets) do if a.symbol==spotSymbol then return i end end
            return 1
        end)(),on_change=function(v) spotSymbol=MarketData.Assets[v].symbol; spot() end},
        {kind="info",label=asset.name .. "  " .. cash(asset.price)},
        {kind="choice",label="Order Size",choices=AMOUNTS,value=spotAmountIndex,
            on_change=function(v) spotAmountIndex=v; spotAmount=({100,250,500,1000})[v]; spot() end},
        {kind="action",label="BUY " .. asset.symbol,detail="SPOT",on_select=function()
            local ok,msg=TradingEngine.SpotBuy(PLAYER_ID,asset,spotAmount/asset.price)
            lastMessage=msg; spot()
        end},
        {kind="action",label="SELL " .. asset.symbol,detail="SPOT",on_select=function()
            local wallet=TradingEngine.GetWallet(PLAYER_ID)
            local owned=wallet.positions[asset.symbol] or 0
            if owned<=0 then lastMessage="You do not own this asset."
            else
                local ok,msg=TradingEngine.SpotSell(PLAYER_ID,asset,math.min(spotAmount/asset.price,owned))
                lastMessage=msg
            end
            spot()
        end},
        {kind="info",label=lastMessage},
        back(),
    })
end

futures = function()
    local asset = asset_for(futuresSymbol) or MarketData.GetCrypto()[1]
    local levChoices = {"2x","5x","10x","20x"}
    local marginChoices = {"$100","$250","$500","$1,000"}
    local dirIndex = futuresDirection=="LONG" and 1 or 2
    local levIndex = ({[2]=1,[5]=2,[10]=3,[20]=4})[futuresLeverage] or 2
    local marginIndex = ({[100]=1,[250]=2,[500]=3,[1000]=4})[futuresMargin] or 1
    set_page("Futures Trading", {
        {kind="header",label="FUTURES CONTRACT | DEMO"},
        {kind="choice",label="Contract",choices=crypto_symbols(),value=(function()
            for i,a in ipairs(MarketData.GetCrypto()) do if a.symbol==futuresSymbol then return i end end
            return 1
        end)(),on_change=function(v) futuresSymbol=MarketData.GetCrypto()[v].symbol; futures() end},
        {kind="info",label=asset.symbol .. "  " .. cash(asset.price)},
        {kind="choice",label="Direction",choices=DIRECTIONS,value=dirIndex,on_change=function(v) futuresDirection=DIRECTIONS[v]; futures() end},
        {kind="choice",label="Leverage",choices=levChoices,value=levIndex,on_change=function(v) futuresLeverage=({2,5,10,20})[v]; futures() end},
        {kind="choice",label="Margin",choices=marginChoices,value=marginIndex,on_change=function(v) futuresMargin=({100,250,500,1000})[v]; futures() end},
        {kind="action",label="Open " .. futuresDirection,detail="FUTURES",on_select=function()
            local ok,msg=TradingEngine.OpenFutures(PLAYER_ID,asset,futuresDirection,futuresMargin,futuresLeverage)
            lastMessage=msg; futures()
        end},
        {kind="info",label=lastMessage},
        back(),
    })
end

portfolio = function()
    local wallet=TradingEngine.GetWallet(PLAYER_ID)
    local summary=TradingEngine.GetPortfolio(PLAYER_ID,MarketData.Assets)
    local rows={
        {kind="header",label="PORTFOLIO OVERVIEW"},
        {kind="info",label="Wallet: " .. cash(wallet.balance)},
        {kind="info",label="Spot value: " .. cash(summary.spotValue)},
        {kind="info",label="Futures PnL: " .. cash(summary.unrealizedPnL)},
        {kind="info",label="Total equity: " .. cash(summary.equity)},
        {kind="header",label="SPOT ASSETS"},
    }
    local any=false
    for symbol,qty in pairs(wallet.positions) do
        if qty>0 then
            any=true
            local a=asset_for(symbol)
            table.insert(rows,{kind="info",label=symbol .. "  " .. string.format("%.5f",qty) .. "  " .. cash(a and a.price*qty or 0)})
        end
    end
    if not any then table.insert(rows,{kind="info",label="No spot assets held."}) end
    table.insert(rows,{kind="header",label="OPEN FUTURES"})
    if #wallet.futures==0 then table.insert(rows,{kind="info",label="No open futures positions."}) end
    for _,p in ipairs(wallet.futures) do
        local a=asset_for(p.symbol)
        local pnl=TradingEngine.GetFuturesPnL(p,a and a.price or p.entryPrice)
        table.insert(rows,{kind="action",label="Close " .. p.symbol .. " " .. p.direction,detail=cash(pnl),on_select=function()
            local current=asset_for(p.symbol)
            local ok,result=TradingEngine.CloseFutures(PLAYER_ID,p.id,current and current.price or p.entryPrice)
            lastMessage=ok and ("Closed. PnL: " .. cash(result)) or tostring(result)
            portfolio()
        end})
    end
    table.insert(rows,back())
    set_page("Portfolio",rows)
end

history = function()
    local h=TradingEngine.GetHistory(PLAYER_ID)
    local rows={{kind="header",label="RECENT TRANSACTIONS"}}
    if #h==0 then table.insert(rows,{kind="info",label="No transactions yet."}) end
    for i=#h,math.max(1,#h-9),-1 do
        local e=h[i]
        table.insert(rows,{kind="info",label=e.type .. " " .. e.symbol .. " " .. tostring(e.direction or cash(e.total or e.pnl or e.margin or 0))})
    end
    table.insert(rows,back())
    set_page("Transaction History",rows)
end

market = function()
    local rows={{kind="header",label="MARKET WATCH | DEMO DATA"},{kind="info",label="Sample snapshots, not live prices."}}
    for _,a in ipairs(MarketData.Assets) do
        table.insert(rows,{kind="info",label=a.symbol .. "  " .. cash(a.price) .. "  " .. a.category})
    end
    table.insert(rows,back())
    set_page("Market Watch",rows)
end

local function draw_text(x,y,s,c)
    vise.ui.draw_text(x,y,tostring(s),c[1],c[2],c[3],c[4])
end

local function draw_body(x,y,w,h)
    local wallet=TradingEngine.GetWallet(PLAYER_ID)
    local summary=TradingEngine.GetPortfolio(PLAYER_ID,MarketData.Assets)
    local top=8
    if app.title=="Hridoy Trading" then
        vise.ui.draw_rect(x+4,y+2,w-8,70,C.header[1],C.header[2],C.header[3],1,9)
        vise.ui.draw_rect(x+4,y+2,3,70,C.blue[1],C.blue[2],C.blue[3],1,2)
        draw_text(x+15,y+11,"TRADING WALLET",C.muted)
        draw_text(x+15,y+31,cash(wallet.balance),C.white)
        draw_text(x+15,y+52,"EQUITY  " .. cash(summary.equity),C.green)
        top=82
    elseif app.title=="Deposit Funds" then
        draw_text(x+12,y+8,"GAME CASH TRANSFER",C.blue)
        draw_text(x+12,y+28,"API NOT VERIFIED",C.red)
        top=48
    elseif app.title=="Withdraw Funds" then
        draw_text(x+12,y+8,"AVAILABLE BALANCE",C.muted)
        draw_text(x+12,y+28,cash(wallet.balance),C.white)
        top=48
    elseif app.title=="Portfolio" then
        draw_text(x+12,y+8,"TOTAL EQUITY",C.muted)
        draw_text(x+12,y+28,cash(summary.equity),C.white)
        top=48
    elseif app.title=="Market Watch" then
        draw_text(x+12,y+8,"20 MARKETS | DEMO SNAPSHOTS",C.blue)
        top=30
    end

    local rh,gap=34,5
    local visible=math.max(1,math.floor((h-top+gap)/(rh+gap)))
    if app.selected<=app.scroll then app.scroll=math.max(0,app.selected-1)
    elseif app.selected>app.scroll+visible then app.scroll=app.selected-visible end
    local first,last=app.scroll+1,math.min(#app.rows,app.scroll+visible)
    local dy=y+top
    for i=first,last do
        local row=app.rows[i]
        if row.kind=="header" then
            draw_text(x+12,dy+9,string.upper(row.label),C.blue)
        elseif row.kind=="info" then
            draw_text(x+12,dy+9,row.label,C.muted)
        else
            local col=i==app.selected and C.selected or C.row
            vise.ui.draw_rect(x+5,dy,w-10,rh,col[1],col[2],col[3],1,7)
            if i==app.selected then vise.ui.draw_rect(x+5,dy+5,3,rh-10,C.blue[1],C.blue[2],C.blue[3],1,2) end
            draw_text(x+14,dy+10,row.label,C.white)
            local detail=row.detail
            if row.kind=="choice" and row.choices then detail="< " .. (row.choices[row.value or 1] or "") .. " >" end
            if detail then
                local tw=vise.ui.measure_text(detail)
                vise.ui.draw_text(x+w-tw-16,dy+10,detail,C.blue[1],C.blue[2],C.blue[3],C.blue[4])
            end
        end
        dy+=rh+gap
    end
end

local function open_app()
    if not app then
        app=PhoneApp.create_app({
            id="hridoy-trading",title="Hridoy Trading",subtitle="Virtual Exchange",
            theme={bg=C.bg,header_bg=C.header,accent=C.blue,row_bg=C.row,row_selected=C.selected,
                text=C.white,muted=C.muted,danger=C.red,border=C.blueSoft},
            on_back=function() app.visible=false end,
        })
    end
    app.visible=true
    dashboard()
end

local phoneId,registerError=PhoneApp.register_home({
    id="hridoy-trading",label="Trading",icon_path=ICON_PATH,
    on_open=function() open_app() end,
})
if phoneId==nil then log("Phone tile registration failed: " .. tostring(registerError))
else log("Phone tile registered: " .. tostring(phoneId)) end

vise.on_tick(function()
    GameUI.update()
    if app and app.visible then
        local rect=PhoneApp.screen_pixels()
        if rect.is_open then
            app:handle_input()
            app:draw(draw_body)
        end
    end
end)

log("Loaded. Wallet starts at $0.00. Market data is demo-only.")
