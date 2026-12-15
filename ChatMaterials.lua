-- Shift-right-click on a shopping list button: what it takes, as chat text with item links, for
-- players without ShoppingDock ("Black Dragonscale Helm needs: 20x [Rugged Leather], ...").
-- One message when it fits in the 255 characters chat allows: straight into the chat box. Longer:
-- a window with each part to send, split between materials (an amount always stays with its
-- material), each with a Send button that sends it to the chat you're typing in. A link's hidden
-- markup counts toward the 255 (about 50 characters each), so the splitting measures the full text.
local _, CR = ...
local GetItemInfo = CR.GetItemInfo   -- (C_Item.GetItemInfo: Forever has no global GetItemInfo)

local MAX = 255   -- characters in one chat message

-- The parts: "Title needs (1/3): a, b, c," ... every one at most MAX long, never cutting an entry.
function CR.ChatMaterialParts(title, entries)
  local one = title .. " needs: " .. table.concat(entries, ", ")
  if #one <= MAX then return { one } end
  -- the "(i/n)" in each heading depends on how many parts there are: split until n stops changing
  local n, parts = 2, nil
  for _ = 1, 5 do
    parts = {}
    local cur, head = nil, nil
    local function Head(i) return string.format("%s needs (%d/%d): ", title, i, n) end
    for _, e in ipairs(entries) do
      if not cur then
        head = Head(#parts + 1)
        cur = head .. e
      elseif #cur + 2 + #e + 1 <= MAX then   -- (+1: the "," a part ends with when another follows)
        cur = cur .. ", " .. e
      else
        table.insert(parts, cur .. ",")
        head = Head(#parts + 1)
        cur = head .. e
      end
    end
    if cur then table.insert(parts, cur) end
    if #parts == n then break end
    n = #parts
  end
  -- the last pass may have numbered for a different count: put the right total in
  for i, p in ipairs(parts) do
    parts[i] = p:gsub("%((%d+)/%d+%)", "(" .. i .. "/" .. #parts .. ")", 1)
  end
  return parts
end

-- The chat you're typing in (or last typed in): chatType, target, and a label for it.
local function ChatTarget()
  local eb = (ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow())
    or (ChatEdit_GetLastActiveWindow and ChatEdit_GetLastActiveWindow())
    or (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox)
  local ok, chatType = pcall(function() return eb and eb:GetAttribute("chatType") end)
  chatType = ok and chatType or "SAY"
  if chatType == "EMOTE" then chatType = "SAY" end
  if chatType == "WHISPER" or chatType == "BN_WHISPER" then
    local target = eb:GetAttribute("tellTarget")
    if not target or target == "" then return nil, nil, "no whisper target" end
    return chatType, target, "Whisper: " .. target
  elseif chatType == "CHANNEL" then
    local channel = tonumber(eb:GetAttribute("channelTarget"))
    if not channel then return nil, nil, "no channel picked" end
    local _, name = GetChannelName and GetChannelName(channel)
    return "CHANNEL", channel, string.format("%d. %s", channel, name or "Channel")
  end
  local names = { SAY = "Say", YELL = "Yell", PARTY = "Party", RAID = "Raid", GUILD = "Guild", OFFICER = "Officer",
    INSTANCE_CHAT = "Instance", RAID_WARNING = "Raid Warning" }
  return chatType, nil, names[chatType] or chatType
end

-- Into the chat box: added where you're typing, or the box opened with it.
local function IntoChatBox(text)
  local util = ChatFrameUtil
  if util and util.InsertLink and util.InsertLink(text) then return end
  if ChatEdit_InsertLink and ChatEdit_InsertLink(text) then return end
  if util and util.OpenChat then util.OpenChat(text) elseif ChatFrame_OpenChat then ChatFrame_OpenChat(text) end
end

local function Send(text)
  local chatType, target, label = ChatTarget()
  if not chatType then
    CR.Print("Can't send it: " .. label .. ".")
    return false
  end
  local ok, err
  if chatType == "BN_WHISPER" then
    local id = (BNet_GetBNetIDAccount and BNet_GetBNetIDAccount(target))
      or (GetAutoCompletePresenceID and GetAutoCompletePresenceID(target))
    if not id then
      IntoChatBox(text)   -- (no account ID to send to: the box has it, Enter sends it)
      return true
    end
    ok, err = pcall((C_BattleNet and C_BattleNet.SendWhisper) or BNSendWhisper, id, text)
  else
    local send = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
    ok, err = pcall(send, text, chatType, nil, target)
  end
  if not ok then CR.Print("Couldn't send it: " .. tostring(err)) end
  return ok
end

-- items: { {id, qty, name}, ... } in order. Each entry is "20x " and the item's link; items the
-- game hasn't loaded yet are asked for and waited on (up to 2 seconds), then go in by name.
function CR.ShowChatMaterialItems(title, items)
  if #items == 0 then
    CR.Print("Nothing on it to put in chat.")
    return
  end
  for _, it in ipairs(items) do
    if not select(2, GetItemInfo(it.id)) and C_Item and C_Item.RequestLoadItemDataByID then
      pcall(C_Item.RequestLoadItemDataByID, it.id)
    end
  end
  local waited = 0
  local function Make()
    local entries, missing = {}, false
    for _, it in ipairs(items) do
      local name, link = GetItemInfo(it.id)
      if not link then missing = true end
      table.insert(entries, it.qty .. "x " .. (link or name or it.name or CR.ItemName(it.id)))
    end
    if missing and waited < 2 and C_Timer then
      waited = waited + 0.2
      C_Timer.After(0.2, Make)
      return
    end
    CR.ShowChatMaterials(title, entries)
  end
  Make()
end

-- The window: a part per row, its text (selectable, for copying) and a Send button.
local win
local ROW_H, ROW_GAP, WIDTH, VISIBLE = 58, 6, 520, 6

local function Build()
  local f = CreateFrame("Frame", "CraftRouteChatMaterials", UIParent, "BackdropTemplate")
  f:SetSize(WIDTH, 200)
  f:SetPoint("CENTER", 0, 60)
  f:SetFrameStrata("FULLSCREEN_DIALOG")
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  if CR.Backdrop then CR.Backdrop(f, 0.05, 0.05, 0.07, 0.97) end
  f:Hide()
  table.insert(UISpecialFrames, "CraftRouteChatMaterials")   -- (Escape closes it)

  f.title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  f.title:SetPoint("TOPLEFT", 14, -12)
  f.title:SetPoint("RIGHT", -36, 0)
  f.title:SetJustifyH("LEFT")
  f.title:SetWordWrap(false)
  if CR.ThemeRegisterAccentText then CR.ThemeRegisterAccentText(f.title) end
  f.close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
  f.close:SetPoint("TOPRIGHT", -2, -2)
  f.close:SetScript("OnClick", function() f:Hide() end)

  f.sub = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.sub:SetPoint("TOPLEFT", f.title, "BOTTOMLEFT", 0, -6)
  f.sub:SetPoint("RIGHT", -14, 0)
  f.sub:SetJustifyH("LEFT")

  f.scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
  f.scroll:SetPoint("TOPLEFT", 10, -52)
  f.scroll:SetPoint("BOTTOMRIGHT", -30, 12)
  f.content = CreateFrame("Frame", nil, f.scroll)
  f.content:SetSize(WIDTH - 40, 10)
  f.scroll:SetScrollChild(f.content)
  f.rows = {}

  -- who Send goes to, kept current while the window is open (you can switch chats meanwhile)
  local tick = 0
  f:SetScript("OnUpdate", function(self, el)
    tick = tick + el
    if tick < 0.3 then return end
    tick = 0
    local chatType, _, label = ChatTarget()
    self.sub:SetText(chatType and ("Send puts each part in " .. CR.ColorText(label, "40ff40")
      .. ". Change chat (open the chat box, /w name, /p, /g) to send it somewhere else.")
      or CR.ColorText("Can't send: " .. label .. ". Open the chat box and pick where to send it.", "ff6060"))
  end)
  return f
end

local function Row(f, i)
  local row = f.rows[i]
  if row then return row end
  row = CreateFrame("Frame", nil, f.content, "BackdropTemplate")
  row:SetSize(WIDTH - 44, ROW_H)
  row:SetPoint("TOPLEFT", 0, -(i - 1) * (ROW_H + ROW_GAP))
  if CR.Backdrop then CR.Backdrop(row, 0.1, 0.1, 0.12, 0.9) end
  -- the text: selectable for copying; typing in it is undone
  row.edit = CreateFrame("EditBox", nil, row)
  row.edit:SetPoint("TOPLEFT", 6, -5)
  row.edit:SetPoint("BOTTOMRIGHT", -84, 5)
  row.edit:SetMultiLine(true)
  row.edit:SetAutoFocus(false)
  row.edit:SetFontObject("GameFontHighlightSmall")
  row.edit:SetScript("OnTextChanged", function(self, user)
    if user and self.text then self:SetText(self.text) self:HighlightText() end
  end)
  row.edit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  row.edit:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
  row.send = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
  row.send:SetSize(72, 22)
  row.send:SetPoint("RIGHT", -6, 0)
  if CR.ThemeRegisterButton then CR.ThemeRegisterButton(row.send) end
  row.send:SetScript("OnClick", function(self)
    if Send(row.edit.text) then
      row.sent = true
      self:SetText("Sent")
    end
  end)
  row.send:SetScript("OnEnter", function(self)
    local _, _, label = ChatTarget()
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText("Send")
    GameTooltip:AddLine("Click to send this part to " .. label .. ".", 1, 1, 1, true)
    GameTooltip:Show()
  end)
  row.send:SetScript("OnLeave", GameTooltip_Hide)
  f.rows[i] = row
  return row
end

-- title: what it's for; entries: { "20x Rugged Leather", ... } in order.
function CR.ShowChatMaterials(title, entries)
  if #entries == 0 then
    CR.Print("Nothing on it to put in chat.")
    return
  end
  local parts = CR.ChatMaterialParts(title, entries)
  if #parts == 1 then
    IntoChatBox(parts[1])
    return
  end
  win = win or Build()
  win.title:SetText(string.format("%s - %d chat messages", title, #parts))
  for i, text in ipairs(parts) do
    local row = Row(win, i)
    row.edit.text = text
    row.edit:SetText(text)
    row.edit:SetCursorPosition(0)
    row.sent = nil
    row.send:SetText(string.format("Send %d", i))
    row:Show()
  end
  for i = #parts + 1, #win.rows do win.rows[i]:Hide() end
  win.content:SetHeight(#parts * (ROW_H + ROW_GAP))
  win:SetHeight(52 + math.min(#parts, VISIBLE) * (ROW_H + ROW_GAP) + 12)
  win.scroll:SetVerticalScroll(0)
  win:Show()
end

-- Shopping list buttons: shift-right-click is this, so they take right clicks - a right click
-- without shift does nothing. Use in place of SetScript("OnClick", fn). CR.shopClickButton
-- says which button the click was, for Pricing.
function CR.ShopOnClick(btn, fn)
  btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  btn:SetScript("OnClick", function(self, button, ...)
    if button == "RightButton" and not IsShiftKeyDown() then return end
    CR.shopClickButton = button
    local ok, err = pcall(fn, self, button, ...)
    CR.shopClickButton = nil
    if not ok then
      CR.Print("Shopping list button failed: " .. tostring(err))   -- (seen even with Lua errors hidden)
      error(err, 0)
    end
  end)
end
