-- Enchanting trade check: what each person has handed you in trades, so that when you enchant
-- their item (the trade window's "will not be traded" slot) it says whether they gave you the
-- enchant's materials - counted from their trades only, never from what's in your bags.
--   * Every completed trade adds what they gave (items and gold) to their record and takes off
--     what you gave them. Each person has their own record, so several people can hand over
--     materials before any enchant is done.
--   * The trade window shows their record while it's open. Once you cast an enchant on their
--     item: green when it's all there, red with what's short (plus a chat line and a sound).
--   * The enchant's trade completing clears their record, short or not, ready to start again.
--   * Logging out still holding someone's materials: a Keep / Clear prompt (during the logout
--     countdown - an instant logout in an inn has none, and then it asks at the next login).
-- It only reads and warns: nothing in the trade is changed or blocked. Enchanters only; a setting
-- turns it off.
local _, CR = ...
local GetItemInfo = CR.GetItemInfo

local SLOTS = 6         -- tradeable slots; 7 is "will not be traded", where enchants go

local function On() return CraftRouteCharDB and CraftRouteCharDB.tradeCheck ~= false end
local function Enchanter() return CR.skill and CR.skill.Enchanting ~= nil end

-- Enchant materials: every reagent of an enchant (an Enchanting recipe cast on an item - not the
-- rods, oils and wands it makes). Anything else traded (food, water, gear) isn't counted.
local mats
local function IsMat(id)
  if not mats then
    mats = {}
    local p = CR.professions and CR.professions.Enchanting
    for _, r in pairs(p and p.recipes or {}) do
      if (r.item or 0) == 0 then
        for _, rg in ipairs(r.reagents or {}) do mats[rg[1]] = true end
      end
    end
  end
  return mats[id] or false
end

-- Each person's record. (Anything that isn't an enchant material is dropped - older records
-- kept everything.)
local function Records()
  CraftRouteCharDB.tradeLedger = CraftRouteCharDB.tradeLedger or {}
  local t = CraftRouteCharDB.tradeLedger
  for guid, rec in pairs(t) do
    local any = (rec.money or 0) > 0
    for id, n in pairs(rec.items or {}) do
      if not IsMat(id) or n <= 0 then rec.items[id] = nil else any = true end
    end
    if not any then t[guid] = nil end
  end
  return t
end

local function ItemID(link) return link and tonumber(link:match("item:(%d+)")) end
local function Link(id) return select(2, GetItemInfo(id)) or CR.ItemName(id) end
local function Money(c)
  return (GetCoinTextureString and GetCoinTextureString(c)) or string.format("%dg", math.floor(c / 10000))
end
local function Named(name, class)
  local cc = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  return (cc and cc.colorStr) and ("|c" .. cc.colorStr .. name .. "|r") or name
end

---------------------------------------------------------------------------
-- The trade on screen
---------------------------------------------------------------------------
-- cur: the open trade, read on every change. After it closes it's kept a moment for the
-- "Trade complete" message, which can come after the window has closed.
local cur

local function Read()
  if not cur then return end
  cur.theirs, cur.mine = {}, {}
  for i = 1, SLOTS do
    local _, _, n = GetTradeTargetItemInfo(i)
    local id = ItemID(GetTradeTargetItemLink and GetTradeTargetItemLink(i))
    if id and n and n > 0 and IsMat(id) then cur.theirs[id] = (cur.theirs[id] or 0) + n end
    local _, _, pn = GetTradePlayerItemInfo(i)
    local pid = ItemID(GetTradePlayerItemLink and GetTradePlayerItemLink(i))
    if pid and pn and pn > 0 and IsMat(pid) then cur.mine[pid] = (cur.mine[pid] or 0) + pn end
  end
  cur.theirMoney = GetTargetTradeMoney and tonumber(GetTargetTradeMoney()) or 0
  cur.myMoney = GetPlayerTradeMoney and tonumber(GetPlayerTradeMoney()) or 0
  -- their item in the enchant slot, and the enchant on it (by name, when the cast wasn't seen)
  local name, _, _, _, _, enchantment = GetTradeTargetItemInfo(SLOTS + 1)
  cur.item = name
  if not name then
    cur.enchant = nil
  elseif not cur.enchant and enchantment and enchantment ~= "" then
    local p = CR.professions.Enchanting
    for id, r in pairs(p and p.recipes or {}) do
      if r.name == enchantment then cur.enchant = id break end
    end
  end
end

-- What they've given you for an enchant: their record plus this trade, less what you're giving back.
local function Available(t)
  local rec = t and Records()[t.guid]
  local have = {}
  for id, n in pairs(rec and rec.items or {}) do have[id] = n end
  for id, n in pairs(t.theirs or {}) do have[id] = (have[id] or 0) + n end
  for id, n in pairs(t.mine or {}) do have[id] = (have[id] or 0) - n end
  local money = (rec and rec.money or 0) + (t.theirMoney or 0) - (t.myMoney or 0)
  return have, money
end

-- The enchant's materials against what they gave: { {id, need, gave}... }, and whether any is short.
local function Compare(t)
  local r = t and t.enchant and CR.professions.Enchanting.recipes[t.enchant]
  if not r then return nil end
  local have, money = Available(t)
  local rows, short = {}, false
  for _, rg in ipairs(r.reagents or {}) do
    local gave = math.max(0, have[rg[1]] or 0)
    table.insert(rows, { id = rg[1], need = rg[2], gave = gave })
    if gave < rg[2] then short = true end
  end
  return rows, short, money, r
end

---------------------------------------------------------------------------
-- The banner on the trade window
---------------------------------------------------------------------------
local banner
local function Banner()
  if banner then return banner end
  local parent = TradeFrame or UIParent
  banner = CreateFrame("Frame", "CraftRouteTradeCheck", parent, "BackdropTemplate")
  banner:SetWidth(TradeFrame and TradeFrame:GetWidth() or 340)
  if TradeFrame then banner:SetPoint("BOTTOMLEFT", TradeFrame, "TOPLEFT", 0, 4)
  else banner:SetPoint("TOP", 0, -120) end
  banner:SetFrameStrata("HIGH")
  if CR.Backdrop then CR.Backdrop(banner, 0.05, 0.05, 0.07, 0.95) end
  banner.text = banner:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  banner.text:SetPoint("TOPLEFT", 8, -7)
  banner.text:SetPoint("RIGHT", -8, 0)
  banner.text:SetJustifyH("LEFT")
  banner.text:SetSpacing(2)
  banner:Hide()
  return banner
end

local function Show(lines, r, g, b)
  local f = Banner()
  f.text:SetText(table.concat(lines, "\n"))
  f:SetBackdropBorderColor(r, g, b, 1)
  f:SetHeight((tonumber(f.text:GetStringHeight()) or 14) + 14)
  f:Show()
end

local function Update()
  if not (cur and cur.open and On() and Enchanter()) then
    if banner then banner:Hide() end
    return
  end
  local who = Named(cur.name, cur.class)
  local rows, short, money, recipe = Compare(cur)
  if rows then
    local lines = {}
    if short then
      table.insert(lines, CR.ColorText("Missing materials", "ff4040") .. " - " .. who .. " hasn't given you all of "
        .. recipe.name .. ":")
    else
      table.insert(lines, CR.ColorText("All there", "40ff40") .. " - " .. who .. " gave you everything for "
        .. recipe.name .. ".")
    end
    for _, x in ipairs(rows) do
      local ok = x.gave >= x.need
      table.insert(lines, string.format("  %s %dx %s%s", CR.ColorText(string.format("%d/%d", x.gave, x.need),
        ok and "40ff40" or "ff4040"), x.need, Link(x.id), ok and "" or CR.ColorText("  short " .. (x.need - x.gave), "ff4040")))
    end
    if short and money > 0 then table.insert(lines, "  They've also paid you " .. Money(money) .. ".") end
    if short and not cur.warned then
      cur.warned = true
      CR.Print(string.format("%s hasn't given you all the materials for %s. The trade window says what's short.",
        who, recipe.name))
      if PlaySound and SOUNDKIT and SOUNDKIT.RAID_WARNING then pcall(PlaySound, SOUNDKIT.RAID_WARNING) end
    end
    if not short then cur.warned = nil end
    if short then Show(lines, 1, 0.25, 0.25) else Show(lines, 0.25, 1, 0.25) end
    return
  end
  -- no enchant yet: what they've given you so far
  local have, given = Available(cur)
  local list = {}
  for id, n in pairs(have) do if n > 0 then table.insert(list, { id = id, n = n }) end end
  table.sort(list, function(a, b) return a.id < b.id end)
  local parts = {}
  for _, x in ipairs(list) do table.insert(parts, x.n .. "x " .. Link(x.id)) end
  if given > 0 then table.insert(parts, Money(given)) end
  if #parts == 0 then
    Show({ "Nothing from " .. who .. " yet. Enchant their item and CraftRoute checks the materials against "
      .. "what they've traded you." }, 0.5, 0.5, 0.5)
  else
    Show({ "From " .. who .. " (counting this trade): " .. table.concat(parts, ", ") }, 0.5, 0.5, 0.5)
  end
end

---------------------------------------------------------------------------
-- Completed trades
---------------------------------------------------------------------------
local SNAP = { "theirs", "mine", "theirMoney", "myMoney", "item", "enchant" }
local function Commit(c)
  if c.done or not c.guid then return end
  c.done = true
  if not (On() and Enchanter()) then return end   -- (no Enchanting, or the check is off: nothing kept)
  -- what was in the window when Trade was pressed (the slots can empty as the trade goes through)
  local t = { guid = c.guid, name = c.name, class = c.class }
  for _, k in ipairs(SNAP) do t[k] = c.snap and c.snap[k] or c[k] end
  local recs = Records()
  -- an enchant on their item went through: their record is cleared, ready to start again
  if t.enchant and t.item then
    local rows, short = Compare(t)
    recs[t.guid] = nil
    local r = CR.professions.Enchanting.recipes[t.enchant]
    if On() and Enchanter() then
      local missing = {}
      for _, x in ipairs(rows or {}) do
        if x.gave < x.need then table.insert(missing, (x.need - x.gave) .. "x " .. Link(x.id)) end
      end
      CR.Print(string.format("%s for %s done%s. Their trade record is cleared.", r and r.name or "Enchant",
        Named(t.name, t.class), short and (", short " .. table.concat(missing, ", ")) or ", all materials from them"))
    end
    return
  end
  local rec = recs[t.guid] or { items = {}, money = 0 }
  rec.name, rec.class, rec.last = t.name, t.class, time()
  for id, n in pairs(t.theirs or {}) do rec.items[id] = (rec.items[id] or 0) + n end
  for id, n in pairs(t.mine or {}) do
    if rec.items[id] then rec.items[id] = math.max(0, rec.items[id] - n) end
  end
  rec.money = math.max(0, (rec.money or 0) + (t.theirMoney or 0) - (t.myMoney or 0))
  recs[t.guid] = rec
end

local function Completed(msgType, msg)
  if LE_GAME_ERR_TRADE_COMPLETE and msgType == LE_GAME_ERR_TRADE_COMPLETE then return true end
  return ERR_TRADE_COMPLETE and msg == ERR_TRADE_COMPLETE
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "TRADE_SHOW", "TRADE_CLOSED", "TRADE_TARGET_ITEM_CHANGED", "TRADE_PLAYER_ITEM_CHANGED",
  "TRADE_MONEY_CHANGED", "TRADE_ACCEPT_UPDATE", "UI_INFO_MESSAGE" }) do
  pcall(ev.RegisterEvent, ev, e)
end
pcall(ev.RegisterUnitEvent or ev.RegisterEvent, ev, "UNIT_SPELLCAST_SUCCEEDED", "player")
local function OnEvent(event, a1, a2, a3)
  if not CraftRouteCharDB then return end
  if event == "TRADE_SHOW" then
    local name = UnitName("NPC")
    cur = { open = true, guid = UnitGUID("NPC"), name = name or "?", class = select(2, UnitClass("NPC")) }
    Read()
    Update()
  elseif event == "TRADE_CLOSED" then
    if cur then cur.open = false end
    if banner then banner:Hide() end
  elseif event == "UI_INFO_MESSAGE" then
    if cur and Completed(a1, a2) then
      Commit(cur)
      cur = nil
    end
  elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
    -- an enchant cast while their item is in the enchant slot: that's the one going on it
    if a1 == "player" and cur and cur.open and CR.professions.Enchanting.recipes[a3] then
      Read()
      if cur.item then
        cur.enchant = a3
        Update()
      end
    end
  elseif event == "TRADE_ACCEPT_UPDATE" and cur and cur.open then
    -- someone pressed Trade: keep what's in the window now. (Any change un-presses both, 0 0.)
    Read()
    if a1 == 1 or a2 == 1 or a1 == true or a2 == true then
      cur.snap = {}
      for _, k in ipairs(SNAP) do cur.snap[k] = cur[k] end
    else
      cur.snap = nil
    end
    Update()
  elseif cur and cur.open then
    -- (an item or gold changed, or someone pressed Trade: read it all again)
    Read()
    Update()
  end
end
ev:SetScript("OnEvent", function(_, event, ...) CR.SafeCall(OnEvent, event, ...) end)

---------------------------------------------------------------------------
-- Logging out with someone's materials
---------------------------------------------------------------------------
-- "Bob: 4x [Large Brilliant Shard], 5g" per person still holding something; nil when none
local function Holding()
  local lines = {}
  for _, rec in pairs(Records()) do
    local parts = {}
    for id, n in pairs(rec.items or {}) do if n > 0 then table.insert(parts, n .. "x " .. Link(id)) end end
    if #parts > 0 then
      if (rec.money or 0) > 0 then table.insert(parts, Money(rec.money)) end
      table.insert(lines, Named(rec.name, rec.class) .. ": " .. table.concat(parts, ", "))
    end
  end
  table.sort(lines)
  return #lines > 0 and lines or nil
end

local function ClearAll()
  wipe(Records())
  CraftRouteCharDB.tradeKept = nil
end

if StaticPopupDialogs then
  StaticPopupDialogs.CRAFTROUTE_TRADE_MATS = {
    text = "%s",
    button1 = "Keep",
    button2 = "Clear",
    OnAccept = function() CraftRouteCharDB.tradeKept = true end,
    OnCancel = function(_, _, reason)
      if reason == "clicked" then ClearAll() CR.Print("Trade records cleared.") end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = false,   -- (pick one: Escape could read as either)
  }
end

local function Ask(heading)
  local lines = Holding()
  if not lines or not StaticPopup_Show then return end
  StaticPopup_Show("CRAFTROUTE_TRADE_MATS", "CraftRoute: " .. heading .. "\n\n" .. table.concat(lines, "\n")
    .. "\n\nKeep them for when you log back in, or clear them?")
end

local logEv = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_CAMPING", "PLAYER_QUITING", "PLAYER_ENTERING_WORLD" }) do pcall(logEv.RegisterEvent, logEv, e) end
logEv:SetScript("OnEvent", function(_, event, isLogin)
  if not (CraftRouteCharDB and On()) then return end
  if event == "PLAYER_ENTERING_WORLD" then
    if not isLogin or not (C_Timer and C_Timer.After) then return end
    C_Timer.After(6, function()
      CR.SafeCall(function()
        if not next(CR.skill or {}) then return end   -- (professions not read yet: leave it)
        if not Enchanter() then
          -- (no Enchanting: nothing to hold materials for)
          CraftRouteCharDB.tradeLedger, CraftRouteCharDB.tradeKept = nil, nil
          return
        end
        local lines = Holding()
        if not lines then
          CraftRouteCharDB.tradeKept = nil
        elseif CraftRouteCharDB.tradeKept then
          -- (kept at logout: a reminder, and the next logout asks again)
          CraftRouteCharDB.tradeKept = nil
          CR.Print("Still holding materials for enchants - " .. table.concat(lines, "; ") .. ". (/cr trades clear forgets them.)")
        else
          Ask("you logged out holding materials for enchants.")
        end
      end)
    end)
    return
  end
  -- the logout / quit countdown has started
  if Enchanter() and Holding() then
    CR.Print("You're logging out holding materials for enchants (/cr trades).")
    CR.SafeCall(Ask, "you're logging out holding materials for enchants.")
  end
end)

-- /cr trades: who has given you what, still on record
function CR.PrintTradeRecords()
  local any = false
  for _, rec in pairs(Records()) do
    any = true
    local parts = {}
    for id, n in pairs(rec.items) do if n > 0 then table.insert(parts, n .. "x " .. Link(id)) end end
    if (rec.money or 0) > 0 then table.insert(parts, Money(rec.money)) end
    CR.Print(string.format("%s (last trade %s ago): %s", Named(rec.name, rec.class),
      (SecondsToTime and SecondsToTime(time() - rec.last)) or (math.floor((time() - rec.last) / 60) .. " min"),
      #parts > 0 and table.concat(parts, ", ") or "nothing left"))
  end
  if not any then CR.Print("No trade records.") end
end
function CR.ClearTradeRecords()
  ClearAll()
  CR.Print("Trade records cleared.")
end

-- (tests)
CR._tradeCheck = { OnEvent = OnEvent, Records = Records, Compare = Compare, Cur = function() return cur end,
  Holding = Holding, Ask = Ask }
