-- Crafting cooldowns: Mooncloth, the transmutes, the Salt Shaker, and any other craft with a long
-- cooldown. Each character's learned ones and when each is ready are saved account-wide
-- (CraftRouteDB.cooldowns), so every character sees all of them. At login a window lists them
-- when one is ready; while you play, one coming off cooldown says so in chat. Which ones alert
-- is picked in the settings (every one, until unticked).
local _, CR = ...

local MIN_CD = 12 * 3600   -- shorter ones (Iron to Gold's hour, Elemental Fire's 10 minutes) aren't tracked
-- Long cooldowns known from Wowhead's Forever data, for when the game won't give a spell's base
-- cooldown: Mooncloth (4 days), Arcanite and Legionite (2 days), the elemental transmutes (23 hours).
local SEED = {
  [18560] = true, [17187] = true, [1317279] = true,
  [17559] = true, [17560] = true, [17561] = true, [17562] = true,
  [17563] = true, [17564] = true, [17565] = true, [17566] = true,
}
-- Cooldowns on items: [item] = the profession and skill it takes to use it.
local ITEMS = {
  [15846] = { prof = "Leatherworking", skill = 250, name = "Salt Shaker" },   -- (3 days)
}

local function DB()
  CraftRouteDB.cooldowns = CraftRouteDB.cooldowns or {}
  local d = CraftRouteDB.cooldowns
  d.chars = d.chars or {}   -- [player GUID] = { name, class, seen, cds = { [key] = { name, prof, readyAt, alerted } } }
  d.off = d.off or {}       -- [key] = true: no alert for it
  return d
end

local function Me()
  local guid = UnitGUID and UnitGUID("player")
  if not guid then return nil end
  local chars = DB().chars
  local c = chars[guid] or { cds = {} }
  c.name = UnitName("player") or c.name
  c.class = select(2, UnitClass("player")) or c.class
  c.seen = time()
  chars[guid] = c
  return c, guid
end

---------------------------------------------------------------------------
-- Reading the game
---------------------------------------------------------------------------
local function Secret(v) return issecretvalue and issecretvalue(v) end

-- seconds left on a cooldown from its start and duration (GetTime's clock); 0 = ready, nil = can't tell
local function Left(start, dur)
  if start == nil or dur == nil or Secret(start) or Secret(dur) then return nil end
  if dur <= 0 or start <= 0 then return 0 end
  local now = GetTime()
  -- (a cooldown started before the computer's uptime began can come back 2^32 ms ahead)
  if start > now then start = start - 4294967.296 end
  return math.max(0, math.min(start + dur - now, dur))
end

local function SpellCooldown(id)
  if C_Spell and C_Spell.GetSpellCooldown then
    local ok, info = pcall(C_Spell.GetSpellCooldown, id)
    if ok and type(info) == "table" then return info.startTime, info.duration end
  end
  if GetSpellCooldown then
    local ok, start, dur = pcall(GetSpellCooldown, id)
    if ok then return start, dur end
  end
end

local function ItemCooldown(id)
  local fn = (C_Container and C_Container.GetItemCooldown) or GetItemCooldown
  if not fn then return end
  local ok, start, dur = pcall(fn, id)
  if ok then return start, dur end
end

-- a long cooldown by the game's own spell data, or the list above
local function IsLong(id)
  if SEED[id] then return true end
  if GetSpellBaseCooldown then
    local ok, ms = pcall(GetSpellBaseCooldown, id)
    if ok and type(ms) == "number" and not Secret(ms) and ms >= MIN_CD * 1000 then return true end
  end
  return false
end

local function Learned(prof, id)
  if IsPlayerSpell and IsPlayerSpell(id) then return true end
  local known = CraftRouteCharDB and CraftRouteCharDB.known and CraftRouteCharDB.known[prof]
  return known and known[id] and true or false
end

-- Saves what's read for one cooldown. left: seconds to go (0 ready, nil unknown).
local function Note(c, key, name, prof, left)
  local cd = c.cds[key] or {}
  cd.name, cd.prof = name, prof
  local now = time()
  if left and left > 60 then
    local readyAt = now + math.floor(left)
    if not cd.readyAt or math.abs(cd.readyAt - readyAt) > 120 then
      cd.readyAt, cd.alerted = readyAt, nil
    end
  elseif left == 0 and not (cd.readyAt and cd.readyAt > now + 60) then
    -- ready. (A ready read while the saved time is still ahead is an early read at login: the
    -- saved time stands. Cooldowns don't end early.)
    cd.readyAt = cd.readyAt or 0
  end
  c.cds[key] = cd
end

-- What this character has learned, and how long each has left. full: walk every learned recipe
-- (login, a new recipe or profession); else only re-read the ones already found.
local function Scan(full)
  if not CraftRouteDB or not CR.professions then return end
  if InCombatLockdown and InCombatLockdown() then return end   -- (cooldowns can be secret in combat)
  local c = Me()
  if not c then return end
  local skills = CR.skill or {}
  local any = next(skills) ~= nil
  if not full then
    for key, cd in pairs(c.cds) do
      local kind, id = key:match("^(%a+):(%d+)$")
      id = tonumber(id)
      if kind == "spell" then Note(c, key, cd.name, cd.prof, Left(SpellCooldown(id)))
      elseif kind == "item" then Note(c, key, cd.name, cd.prof, Left(ItemCooldown(id))) end
    end
    return
  end
  local found = {}
  for prof in pairs(skills) do
    local p = CR.professions[prof]
    for id, r in pairs(p and p.recipes or {}) do
      if Learned(prof, id) then
        local start, dur = SpellCooldown(id)
        local long = IsLong(id) or (dur and not Secret(dur) and dur >= MIN_CD)
        if long or c.cds["spell:" .. id] then
          found["spell:" .. id] = true
          Note(c, "spell:" .. id, r.name, prof, Left(start, dur))
        end
      end
    end
  end
  for id, it in pairs(ITEMS) do
    local s = skills[it.prof]
    local count = CR.GetItemCount and CR.GetItemCount(id, true) or 0
    if s and (s.rank or 0) >= it.skill and count > 0 then
      found["item:" .. id] = true
      Note(c, "item:" .. id, it.name, it.prof, Left(ItemCooldown(id)))
    end
  end
  -- unlearned, or the profession dropped. (Nothing read yet - no professions - drops nothing.)
  if any then
    for key in pairs(c.cds) do
      if not found[key] then c.cds[key] = nil end
    end
  end
end

-- The open profession window has the time left on each recipe too.
local function ScanOpenProfession()
  local ui = C_TradeSkillUI
  if not (ui and ui.GetRecipeCooldown and ui.GetAllRecipeIDs) then return end
  if InCombatLockdown and InCombatLockdown() then return end
  local c = Me()
  if not c then return end
  for _, id in ipairs(ui.GetAllRecipeIDs() or {}) do
    local ok, left = pcall(ui.GetRecipeCooldown, id)
    if ok and type(left) == "number" and not Secret(left) then
      local key = "spell:" .. id
      if c.cds[key] or (left >= MIN_CD) then
        local r, prof
        for name, p in pairs(CR.professions) do
          if p.recipes and p.recipes[id] then r, prof = p.recipes[id], name break end
        end
        if r then Note(c, key, r.name, prof, left) end
      end
    end
  end
end

---------------------------------------------------------------------------
-- This character's crafts with a cooldown of any length (Iron to Gold's too): the route shows one
-- only when it's ready, and Create All makes one
---------------------------------------------------------------------------
local hasCD = {}      -- [spell] = true / false
local planSaw = {}    -- [spell] = was it on cooldown when the route was last worked out
function CR.HasCraftCooldown(spell)
  if not spell then return false end
  if hasCD[spell] ~= nil then return hasCD[spell] end
  local yes = SEED[spell] or false
  for _, p in pairs(CR.professions or {}) do
    local r = p.recipes and p.recipes[spell]
    if r and (r.name or ""):find("^Transmute") then yes = true end
  end
  if not yes and GetSpellBaseCooldown then
    local ok, ms = pcall(GetSpellBaseCooldown, spell)
    if ok and type(ms) == "number" and not Secret(ms) and ms >= 60000 then yes = true end
  end
  hasCD[spell] = yes
  return yes
end

-- Seconds until this character can make it again (0 = now). The end time is saved, for combat and
-- the first seconds after login, when the game can't be asked. forPlan: the route depends on it.
function CR.CraftCooldown(spell, forPlan)
  if not CR.HasCraftCooldown(spell) then return 0 end
  local db = CraftRouteCharDB
  if not db then return 0 end
  db.craftReadyAt = db.craftReadyAt or {}
  local now = time()
  if not (InCombatLockdown and InCombatLockdown()) then
    local start, dur = SpellCooldown(spell)
    local left = Left(start, dur)
    if left and left > 60 then   -- how long it is, seen while it runs (for the tooltip)
      CraftRouteDB.craftCDLength = CraftRouteDB.craftCDLength or {}
      CraftRouteDB.craftCDLength[spell] = dur
    end
    local ui = C_TradeSkillUI
    if ui and ui.GetRecipeCooldown then
      local ok, l = pcall(ui.GetRecipeCooldown, spell)
      if ok and type(l) == "number" and not Secret(l) then left = math.max(left or 0, l) end
    end
    -- (a minute or less can be the global cooldown; the end of a real one is saved already)
    if left and left > 60 then db.craftReadyAt[spell] = now + math.ceil(left) end
  end
  local left = (db.craftReadyAt[spell] or 0) - now
  if left <= 0 then
    db.craftReadyAt[spell] = nil
    left = 0
  end
  if forPlan then planSaw[spell] = left > 0 end
  return left
end

-- "18:42", or "Tue 18:42" when that's not today
function CR.CooldownReadyText(left)
  local at = time() + left
  return date(date("%x", at) == date("%x") and "%H:%M" or "%a %H:%M", at)
end

-- One came off cooldown, or went on it: work the route out again.
local function SyncCraftCooldowns()
  if InCombatLockdown and InCombatLockdown() then return end
  for spell, was in pairs(planSaw) do
    if (CR.CraftCooldown(spell) > 0) ~= was then CR.NotifyChanged() return end
  end
end

---------------------------------------------------------------------------
-- What to show
---------------------------------------------------------------------------
local function Ticked(key) return not DB().off[key] end

local function ClassName(c)
  local cc = c.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[c.class]
  if cc and cc.colorStr then return "|c" .. cc.colorStr .. (c.name or "?") .. "|r" end
  return c.name or "?"
end

local function Span(sec)
  sec = math.max(0, math.floor(sec))
  local d, h, m = math.floor(sec / 86400), math.floor(sec % 86400 / 3600), math.floor(sec % 3600 / 60)
  if d > 0 then return string.format("%dd %dh", d, h) end
  if h > 0 then return string.format("%dh %dm", h, m) end
  return string.format("%dm", math.max(1, m))
end

-- A recipe tooltip's cooldown line: how long it is (when the game says) and, once learned, whether
-- it's ready - "2d 0h, ready", "1h 0m, ready in 42m (18:42)".
function CR.AddCooldownLine(tt, r)
  if not CR.HasCraftCooldown(r.spell) then return end
  local left = CR.CraftCooldown(r.spell)   -- (first: it notes the length while it runs)
  local len = CraftRouteDB.craftCDLength and CraftRouteDB.craftCDLength[r.spell]
  if not len and GetSpellBaseCooldown then
    local ok, ms = pcall(GetSpellBaseCooldown, r.spell)
    if ok and type(ms) == "number" and not Secret(ms) and ms >= 60000 then len = ms / 1000 end
  end
  local learned = false
  for prof, p in pairs(CR.professions) do
    if p.recipes and p.recipes[r.spell] and Learned(prof, r.spell) then learned = true end
  end
  local parts = {}
  if len then table.insert(parts, Span(len)) end
  if learned then
    table.insert(parts, left > 0 and CR.ColorText(string.format("ready in %s (%s)", Span(left), CR.CooldownReadyText(left)), "ff9966")
      or CR.ColorText("ready", "40ff40"))
  end
  tt:AddDoubleLine("Cooldown", #parts > 0 and table.concat(parts, ", ") or "length not known yet", 0.8, 0.8, 0.8, 1, 1, 1)
end

-- Every ticked cooldown on every character: { char, key, cd, ready, left }, sorted - this
-- character first, then by name; in each, ready first, then soonest.
local function Rows()
  local rows, now = {}, time()
  local myGUID = UnitGUID and UnitGUID("player")
  for guid, c in pairs(DB().chars) do
    for key, cd in pairs(c.cds or {}) do
      if Ticked(key) then
        local left = (cd.readyAt or 0) - now
        table.insert(rows, { guid = guid, char = c, key = key, cd = cd, ready = cd.readyAt ~= nil and left <= 0,
          left = cd.readyAt and left or math.huge,
          mine = guid == myGUID })
      end
    end
  end
  table.sort(rows, function(a, b)
    if a.guid ~= b.guid then
      if a.mine ~= b.mine then return a.mine end
      return (a.char.name or "") < (b.char.name or "")
    end
    if a.ready ~= b.ready then return a.ready end
    if a.left ~= b.left then return a.left < b.left end
    return a.cd.name < b.cd.name
  end)
  return rows
end

-- Every cooldown any character has learned, for the settings: { key, name, chars = {char...} }
function CR.CooldownKinds()
  local byKey = {}
  for _, c in pairs(DB().chars) do
    for key, cd in pairs(c.cds or {}) do
      local k = byKey[key] or { key = key, name = cd.name, chars = {} }
      table.insert(k.chars, c)
      byKey[key] = k
    end
  end
  local list = {}
  for _, k in pairs(byKey) do
    table.sort(k.chars, function(a, b) return (a.name or "") < (b.name or "") end)
    local names = {}
    for _, c in ipairs(k.chars) do table.insert(names, ClassName(c)) end
    k.who = table.concat(names, ", ")
    table.insert(list, k)
  end
  table.sort(list, function(a, b) return a.name < b.name end)
  return list
end
function CR.CooldownTicked(key) return Ticked(key) end
function CR.SetCooldownTicked(key, on)
  DB().off[key] = (not on) or nil
  if CR.RefreshCooldowns then CR.RefreshCooldowns() end
end
function CR.CooldownPopupOn() return not DB().noPopup end
function CR.SetCooldownPopup(on) DB().noPopup = (not on) or nil end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local win
local ROW_H, WIDTH, VISIBLE = 20, 440, 16

local function Icon(key)
  local kind, id = key:match("^(%a+):(%d+)$")
  id = tonumber(id)
  if kind == "item" then return CR.GetItemIcon and CR.GetItemIcon(id) end
  if C_Spell and C_Spell.GetSpellTexture then return C_Spell.GetSpellTexture(id) end
  return GetSpellTexture and GetSpellTexture(id)
end

local function Build()
  local f = CreateFrame("Frame", "CraftRouteCooldowns", UIParent, "BackdropTemplate")
  f:SetSize(WIDTH, 200)
  f:SetPoint("CENTER", 0, 120)
  f:SetFrameStrata("DIALOG")
  f:SetClampedToScreen(true)
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  if CR.Backdrop then CR.Backdrop(f, 0.05, 0.05, 0.07, 0.97) end
  f:Hide()
  table.insert(UISpecialFrames, "CraftRouteCooldowns")   -- (Escape closes it)

  f.title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  f.title:SetPoint("TOPLEFT", 14, -12)
  f.title:SetText("Crafting cooldowns")
  if CR.ThemeRegisterAccentText then CR.ThemeRegisterAccentText(f.title) end
  f.close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
  f.close:SetPoint("TOPRIGHT", -2, -2)
  f.close:SetScript("OnClick", function() f:Hide() end)

  f.scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
  f.scroll:SetPoint("TOPLEFT", 10, -36)
  f.scroll:SetPoint("BOTTOMRIGHT", -30, 40)
  f.content = CreateFrame("Frame", nil, f.scroll)
  f.content:SetSize(WIDTH - 40, 10)
  f.scroll:SetScrollChild(f.content)
  f.rows = {}

  f.empty = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.empty:SetPoint("TOPLEFT", 14, -40)
  f.empty:SetPoint("RIGHT", -14, 0)
  f.empty:SetJustifyH("LEFT")
  f.empty:SetText("No crafting cooldowns yet. Each character's are added when it logs in.")

  f.settings = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
  f.settings:SetSize(110, 22)
  f.settings:SetPoint("BOTTOMLEFT", 12, 10)
  f.settings:SetText("Settings")
  if CR.ThemeRegisterButton then CR.ThemeRegisterButton(f.settings) end
  f.settings:SetScript("OnClick", function() if CR.OpenSettings then CR.OpenSettings(true) end end)
  f.settings:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText("Settings")
    GameTooltip:AddLine("Click to pick which cooldowns alert.", 1, 1, 1, true)
    GameTooltip:Show()
  end)
  f.settings:SetScript("OnLeave", GameTooltip_Hide)

  -- the times count down while it's open
  local tick = 0
  f:SetScript("OnUpdate", function(self, el)
    tick = tick + el
    if tick < 1 then return end
    tick = 0
    CR.RefreshCooldowns()
  end)
  return f
end

local function Row(f, i)
  local row = f.rows[i]
  if row then return row end
  row = CreateFrame("Frame", nil, f.content)
  row:SetSize(WIDTH - 44, ROW_H)
  row:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
  row.who = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.who:SetPoint("LEFT", 4, 0)
  row.who:SetWidth(110)
  row.who:SetJustifyH("LEFT")
  row.who:SetWordWrap(false)
  row.icon = row:CreateTexture(nil, "ARTWORK")
  row.icon:SetSize(16, 16)
  row.icon:SetPoint("LEFT", 118, 0)
  row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
  row.name:SetPoint("RIGHT", -80, 0)
  row.name:SetJustifyH("LEFT")
  row.name:SetWordWrap(false)
  row.state = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.state:SetPoint("RIGHT", -4, 0)
  row.state:SetWidth(74)
  row.state:SetJustifyH("RIGHT")
  f.rows[i] = row
  return row
end

function CR.RefreshCooldowns()
  if not (win and win:IsShown()) then return end
  local rows = Rows()
  local last
  for i, r in ipairs(rows) do
    local row = Row(win, i)
    row.who:SetText(r.guid ~= last and ClassName(r.char) or "")
    last = r.guid
    row.icon:SetTexture(Icon(r.key))
    row.name:SetText(r.cd.name)
    row.state:SetText(r.ready and CR.ColorText("Ready", "40ff40")
      or CR.ColorText(r.cd.readyAt and Span(r.left) or "?", "aaaaaa"))
    row:Show()
  end
  for i = #rows + 1, #win.rows do win.rows[i]:Hide() end
  win.empty:SetShown(#rows == 0)
  win.content:SetHeight(math.max(1, #rows) * ROW_H)
  win:SetHeight(36 + math.max(1, math.min(#rows, VISIBLE)) * ROW_H + 50)
end

function CR.ShowCooldowns(show)
  win = win or Build()
  if show == nil then show = not win:IsShown() end
  if show then Scan(true) end
  win:SetShown(show)
  CR.RefreshCooldowns()
end

---------------------------------------------------------------------------
-- Alerts
---------------------------------------------------------------------------
-- Once a minute: a ticked cooldown that has come off (on any character) says so in chat, once.
local function CheckReady()
  if not CraftRouteDB then return end
  local now = time()
  local myGUID = UnitGUID and UnitGUID("player")
  for guid, c in pairs(DB().chars) do
    for key, cd in pairs(c.cds or {}) do
      if (cd.readyAt or 0) > 0 and cd.readyAt <= now and not cd.alerted then
        cd.alerted = true
        if Ticked(key) then
          CR.Print(string.format("%s is ready%s.", cd.name, guid == myGUID and "" or (" on " .. ClassName(c))))
          if PlaySound and SOUNDKIT and SOUNDKIT.UI_PROFESSIONS_WINDOW_OPEN then
            pcall(PlaySound, SOUNDKIT.UI_PROFESSIONS_WINDOW_OPEN)
          end
        end
      end
    end
  end
  CR.RefreshCooldowns()
end

-- At login: the window, when a ticked one is ready. Those it shows don't alert again in chat.
local function AtLogin()
  Scan(true)
  local rows, anyReady = Rows(), false
  for _, r in ipairs(rows) do
    if r.ready then anyReady = true r.cd.alerted = true end
  end
  if anyReady and CR.CooldownPopupOn() then CR.ShowCooldowns(true) end
end

local pending, pendingFull = false, false
local function Later(full)
  if full then pendingFull = true end
  if pending or not (C_Timer and C_Timer.After) then return end
  pending = true
  C_Timer.After(2, function()
    pending = false
    local f = pendingFull
    pendingFull = false
    CR.SafeCall(Scan, f)
    CR.SafeCall(SyncCraftCooldowns)
    CR.RefreshCooldowns()
  end)
end
local FULL = { SKILL_LINES_CHANGED = true, LEARNED_SPELL_IN_TAB = true, NEW_RECIPE_LEARNED = true,
  BAG_UPDATE_COOLDOWN = false }

local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "SPELL_UPDATE_COOLDOWN", "BAG_UPDATE_COOLDOWN", "SKILL_LINES_CHANGED",
  "LEARNED_SPELL_IN_TAB", "NEW_RECIPE_LEARNED", "TRADE_SKILL_LIST_UPDATE", "PLAYER_REGEN_ENABLED" }) do
  pcall(ev.RegisterEvent, ev, e)
end
local dirty, dirtyFull = false, false
ev:SetScript("OnEvent", function(_, event, isLogin)
  if not CraftRouteDB then return end
  if event == "PLAYER_ENTERING_WORLD" then
    -- (cooldowns and professions need a few seconds after login; a /reload doesn't pop the window)
    if C_Timer and C_Timer.After then
      C_Timer.After(8, function() if isLogin then CR.SafeCall(AtLogin) else CR.SafeCall(Scan, true) end end)
      if not ev.ticker and C_Timer.NewTicker then
        ev.ticker = C_Timer.NewTicker(60, function()
          CR.SafeCall(CheckReady)
          CR.SafeCall(SyncCraftCooldowns)
        end)
      end
    end
    return
  end
  if InCombatLockdown and InCombatLockdown() then
    dirty = true
    if FULL[event] then dirtyFull = true end
    return
  end
  if event == "PLAYER_REGEN_ENABLED" and not dirty then return end
  local full = FULL[event] or dirtyFull
  dirty, dirtyFull = false, false
  if event == "TRADE_SKILL_LIST_UPDATE" then CR.SafeCall(ScanOpenProfession) end
  Later(full)
end)

-- (tests)
CR._cooldowns = { Scan = Scan, Left = Left, Rows = Rows, CheckReady = CheckReady, AtLogin = AtLogin, Span = Span, Sync = SyncCraftCooldowns }
