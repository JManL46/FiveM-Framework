
Config = {}

-- ===== HUD Placement / Style =====
Config.CashPos = { x = 0.165, y = 0.830 }
Config.BankPos = { x = 0.165, y = 0.850 }
Config.EnableHUD = true
Config.HideDuringMenu = true
Config.Font  = 4
Config.Scale = 0.40
Config.DropShadow = true
Config.Edge       = true
Config.Outline    = false
Config.Color     = { r=255, g=255, b=255, a=255 }
Config.CashColor = { r=120, g=220, b=120, a=255 }
Config.BankColor = { r=120, g=170, b=255, a=255 }
Config.Currency = '£'
Config.Labels   = { Cash = 'Cash', Bank = 'Bank' }
Config.ThousandsSep       = ','
Config.ShowCurrencyBefore = true
Config.ShowPlusForCredits = false
Config.UseDecimals        = false
Config.DecimalPlaces      = 2

-- ===== Defaults / Initialization =====
Config.Defaults = { Cash = 500, Bank = 2500 }
Config.InitOnCreate     = true
Config.InitOnFirstFetch = true

-- ===== API / Security =====
Config.VerifyOwner       = true
Config.PayFallbackToBank = false
Config.PayPreferBank     = false
Config.AdminAce          = 'fw_money.admin'

-- ===== Paychecks =====
Config.PaycheckIntervalMs = 10 * 60 * 1000  -- 10 minutes
Config.PayToBank          = true             -- true = bank, false = cash
