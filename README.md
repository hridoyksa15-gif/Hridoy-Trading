# Hridoy-Trading
A custom GTA VI in-game trading app featuring Crypto, Spot Trading, Futures, Forex, Gold, Silver, Oil, Portfolio and Virtual Wallet.
# Hridoy Trading v1.0

Standalone GTA VI in-game virtual exchange app using the VISE Phone App Toolkit.

## Implemented screens
- Dashboard with $0.00 starting wallet.
- Deposit and Withdraw screens (safe-disabled until a verified game-cash API is available).
- Spot Buy / Sell.
- Futures LONG / SHORT with 2x, 5x, 10x and 20x leverage.
- Portfolio with spot holdings, futures PnL and close-position actions.
- Transaction History.
- Market Watch with 20 demo symbols.

## Important limits
- Prices are sample snapshots, not live exchange prices.
- The supplied VISE GameUI sources do not document a verified GTA VI player-cash read/write API. Deposit and Withdraw therefore do not alter game cash.
- Wallet and trade history live in Lua memory for the current script session and are not saved across game restarts.
- Phone app registration requires the VISE native phone bridge and phone_app_events=ready.
- The VISE toolkit libraries must already be installed in the VISE runtime module path.

## Repository layout
- src/main.luau
- src/MarketData.luau
- src/TradingEngine.luau
- scripts/assets/trading.png

## Runtime copy
Copy the three Luau files from src into the VISE scripts directory so that main.luau, MarketData.luau and TradingEngine.luau are beside one another. Copy trading.png to scripts/assets/trading.png relative to the game root. Keep the VISE toolkit's own phone_app, game_ui and game_ui_native modules in the expected scripts/lib path.
