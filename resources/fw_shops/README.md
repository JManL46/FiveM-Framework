
# fw_shops (v1.3.0)
- **No `type =` inside shop entries**; type is inferred from the config file table key (`_G.FW_SHOPS.<type>`).
- **Per-type blip defaults** (vehicle=225, weapon=110, clothing=73) auto-apply when a shop omits `blip.sprite`.
- **Rank gating** is `>=` both at shop and item level.
- **Label** is supported (no description); UI uses `label` or falls back to item code.
- **Adapters**: attempts multiple common export names for your `fw_money` and `framework` resources.

## Install
1. Place `fw_shops/` in `resources/` and add `ensure fw_shops` to `server.cfg`.
2. Ensure your resources are named `fw_money` and `framework`, or change the adapter code to match.
3. Edit `config/*.lua` to set your shops.

