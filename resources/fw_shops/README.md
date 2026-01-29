
# fw_shops
Config-driven shops (vehicle / weapon / clothing / etc.) with role & rank gating, and optional `ox_lib` UI.

## Quick Install
1. Copy `fw_shops/` into your server `resources/`.
2. Add `ensure fw_shops` to `server.cfg` (or your txAdmin base cfg).
3. Edit `shared/config.lua` to wire **fw_money** and your **framework** adapters.
4. Edit `config/*.lua` to customise shop locations/items.

## Access & Ranks
- Shop `access`: `{ role = 0|1|2, rank = number }` (0=civ,1=medic,2=cop; rank 0 = no restriction).
- Item `rank`: minimum rank to buy/sell that item.

## Interaction
Walk to the blip marker and press **E**. The prompt shows the shop **name** you set in config.

## Adapters
Update the placeholder functions to match your existing resources:
- Money: `Config.Money.has/remove/add` (calls into `fw_money`).
- Framework: `server/framework.lua` → `getRole(src)` & `getRank(src)`.
- Grants per type via `Config.Grant.*` (vehicle/weapon/clothing/default).

