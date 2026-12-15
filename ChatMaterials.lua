-- Shift-right-click on a shopping list button: what it takes, as chat text with item links, for
-- players without ShoppingDock ("Black Dragonscale Helm needs: 20x [Rugged Leather], ..."), sent
-- straight to the chat you're typing in (or last typed in): say, party, raid, guild, whisper, a
-- channel. A list too long for one message goes out as several, in order, split between materials
-- so an amount always stays with its material. A link's hidden markup counts toward chat's 255
-- characters (about 50 each), so the splitting measures the full text.
local _, CR = ...
local GetItemInfo = CR.GetItemInfo   -- (C_Item.GetItemInfo: Forever has no global GetItemInfo)

local MAX = 255   -- characters in one chat message
local GAP = 0.3   -- seconds between messages where a timer may send them
-- Say, yell and channels only take messages sent from a click: those all go out in the click itself.
local NEEDS_CLICK = { SAY = true, YELL = true, CHANNEL = true }

-- The parts: "Title needs: a, b," then "c, d," ... then "e" - each at most MAX long, never
-- cutting an entry. Every part but the last ends with ",".
function CR.ChatMaterialParts(title, entries)
  local parts, cur = {}, title .. " needs: "
  local fresh = true   -- nothing on cur yet but the heading
  for _, e in ipairs(entries) do
    local add = fresh and e or (", " .. e)
    if fresh or #cur + #add + 1 <= MAX then   -- (+1: the "," a part ends with when another follows)
      cur, fresh = cur .. add, false
    else
      table.insert(parts, cur .. ",")
      cur = e
    end
  end
  table.insert(parts, cur)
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

local function SendOne(text, chatType, target)
  local ok, err
  if chatType == "BN_WHISPER" then
    local id = (BNet_GetBNetIDAccount and BNet_GetBNetIDAccount(target))
      or (GetAutoCompletePresenceID and GetAutoCompletePresenceID(target))
    if not id then
      CR.Print("Can't send it: " .. target .. " isn't found on Battle.net.")
      return false
    end
    ok, err = pcall((C_BattleNet and C_BattleNet.SendWhisper) or BNSendWhisper, id, text)
  else
    local send = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
    ok, err = pcall(send, text, chatType, nil, target)
  end
  if not ok then CR.Print("Couldn't send it: " .. tostring(err)) end
  return ok
end

-- Every part, in order, to the chat you're in. inClick: still inside the shift-right-click.
local function SendAll(parts, inClick)
  local chatType, target, label = ChatTarget()
  if not chatType then
    CR.Print("Can't send it: " .. label .. ". Open the chat box, pick where it goes, and shift-right-click again.")
    return
  end
  if NEEDS_CLICK[chatType] then
    if not inClick then
      CR.Print("Item info has loaded: shift-right-click again to send it to " .. label .. ".")
      return
    end
    for _, p in ipairs(parts) do
      if not SendOne(p, chatType, target) then return end
    end
    return
  end
  -- elsewhere: spaced out a little, the next only after the last went
  local i = 0
  local function Next()
    i = i + 1
    if SendOne(parts[i], chatType, target) and parts[i + 1] then C_Timer.After(GAP, Next) end
  end
  Next()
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
    SendAll(CR.ChatMaterialParts(title, entries), waited == 0)
  end
  Make()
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
