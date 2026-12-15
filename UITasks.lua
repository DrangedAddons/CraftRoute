-- The task card: shown in place of the recipe (Craft tab and the profession-window view) when the
-- route is at a step that isn't a craft - train a rank, buy a book, learn a recipe, buy supplies,
-- fish to a skill. What to do, a checklist the game ticks off, the nearest NPCs with a map pin
-- button each, the cost, and "Mark as done" for anything the game can't confirm.
local _, CR = ...

local TICK = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t "
local CROSS = "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14|t "
local MAX_CHECKS, MAX_PLACES = 60, 4

-- Book names, for "Bought ..." lines before the item is cached.
CR.extraNames[16083] = "Expert Fishing - The Bass and You"
CR.extraNames[16072] = "Expert Cookbook"
CR.extraNames[16084] = "Expert First Aid - Under Wraps"

local function Yards(d)
  if d >= 1000 then return string.format("%.1fk yd", d / 1000) end
  return string.format("%d yd", math.floor(d + 0.5))
end

-- width: the card's width (text wraps to it).
function CR.CreateTaskCard(parent, width)
  local card = CreateFrame("Frame", nil, parent)
  card:SetSize(width, 200)
  card:Hide()

  card.icon = card:CreateTexture(nil, "ARTWORK")
  card.icon:SetSize(44, 44)
  card.icon:SetPoint("TOPLEFT", 0, 0)
  card.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  card.kind = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  card.kind:SetPoint("TOPLEFT", card.icon, "TOPRIGHT", 10, -2)
  CR.ThemeRegisterAccentText(card.kind)
  card.title = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
  card.title:SetPoint("TOPLEFT", card.kind, "BOTTOMLEFT", 0, -3)
  card.title:SetJustifyH("LEFT")
  card.title:SetWordWrap(true)

  card.text = card:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  card.text:SetJustifyH("LEFT")
  card.text:SetJustifyV("TOP")
  card.text:SetWordWrap(true)
  if card.text.SetSpacing then card.text:SetSpacing(2) end

  card.checks, card.checkPins, card.checkBuys, card.checkCrafts, card.checkSeps = {}, {}, {}, {}, {}
  for i = 1, MAX_CHECKS do
    local fs = card:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    card.checks[i] = fs
    -- an objective with a place (a fishing spot) gets a Pin of its own
    local pin = CreateFrame("Button", nil, card, "UIPanelButtonTemplate")
    pin:SetSize(40, 18)
    pin:SetText("Pin")
    CR.ThemeRegisterButton(pin)
    pin:SetScript("OnClick", function(self) if self.place then CR.PinPlace(self.place) end end)
    pin:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_TOP")
      GameTooltip:SetText("Map pin")
      local pl = self.place
      if pl and pl.name then
        GameTooltip:AddLine(pl.name .. (pl.zone and (", " .. pl.zone) or ""), 1, 0.82, 0)
      end
      GameTooltip:AddLine("Puts a pin on your map where to get this, and tracks it on screen.", 1, 1, 1, true)
      GameTooltip:Show()
    end)
    pin:SetScript("OnLeave", GameTooltip_Hide)
    pin:Hide()
    card.checkPins[i] = pin
    -- an objective to buy ("Get 7 Bright Baubles"): Vendor pins the nearest seller, Buy while one is open
    local buy = CreateFrame("Button", nil, card, "UIPanelButtonTemplate")
    buy:SetSize(40, 20)
    CR.ThemeRegisterButton(buy)
    buy:Hide()
    card.checkBuys[i] = buy
    -- an item a spec quest wants that you make ("Craft 2 Turtle Scale Helm"): Craft the rest
    local craft = CreateFrame("Button", nil, card, "UIPanelButtonTemplate")
    craft:SetSize(46, 20)
    craft:SetText("Craft")
    CR.ThemeRegisterButton(craft)
    craft:SetScript("OnClick", function(self)
      local c = self.craft
      if c and c.spell then CR.CraftSpell(c.spell, math.max(1, c.need or 1), c.prof) end
    end)
    craft:SetScript("OnEnter", function(self)
      local c = self.craft
      GameTooltip:SetOwner(self, "ANCHOR_TOP")
      GameTooltip:SetText("Craft")
      if c and c.learned == false then
        GameTooltip:AddLine("You haven't learned " .. ((c.recipe and c.recipe.name) or "this recipe") .. " yet.", 1, 0.5, 0.3, true)
      else
        local n = math.max(1, c and c.need or 1)
        GameTooltip:AddLine(string.format("Crafts %d more (what's still needed). Open %s first.", n,
          c and c.prof or "the profession"), 1, 1, 1, true)
      end
      GameTooltip:Show()
    end)
    craft:SetScript("OnLeave", GameTooltip_Hide)
    craft:Hide()
    card.checkCrafts[i] = craft
    -- a thin line above a line that starts a new group (c.sep)
    local sep = card:CreateTexture(nil, "ARTWORK")
    sep:SetHeight(1)
    sep:SetColorTexture(1, 1, 1, 0.15)
    sep:Hide()
    card.checkSeps[i] = sep
  end

  -- skill progress for leveling steps (fishing)
  card.bar = CreateFrame("StatusBar", nil, card, "BackdropTemplate")
  card.bar:SetHeight(14)
  card.bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
  card.bar:SetMinMaxValues(0, 1)
  CR.Backdrop(card.bar, 0, 0, 0, 0.6)
  card.bar.text = card.bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  card.bar.text:SetPoint("CENTER")

  card.whereLabel = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  card.whereLabel:SetText("Where")
  CR.ThemeRegisterAccentText(card.whereLabel)
  card.places = {}
  for i = 1, MAX_PLACES do
    local row = CreateFrame("Frame", nil, card)
    row:SetHeight(24)
    row.pin = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    row.pin:SetSize(46, 20)
    row.pin:SetPoint("LEFT", 0, 0)
    row.pin:SetText("Pin")
    CR.ThemeRegisterButton(row.pin)
    row.pin:SetScript("OnClick", function() if row.place then CR.PinPlace(row.place) end end)
    row.pin:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_TOP")
      GameTooltip:SetText("Map pin")
      GameTooltip:AddLine("Puts a pin on your map here and tracks it on screen.", 1, 1, 1, true)
      GameTooltip:Show()
    end)
    row.pin:SetScript("OnLeave", GameTooltip_Hide)
    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.text:SetPoint("LEFT", row.pin, "RIGHT", 8, 0)
    row.text:SetPoint("RIGHT", 0, 0)
    row.text:SetJustifyH("LEFT")
    row.text:SetWordWrap(false)
    card.places[i] = row
  end
  card.noPlace = card:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  card.noPlace:SetJustifyH("LEFT")
  card.noPlace:SetWordWrap(true)

  card.cost = card:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  card.cost:SetJustifyH("LEFT")

  -- a gathering step's herbs / veins: green = you can gather it now, red = not yet (its skill)
  card.nodesLabel = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  CR.ThemeRegisterAccentText(card.nodesLabel)
  card.nodes = card:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  card.nodes:SetJustifyH("LEFT")
  card.nodes:SetSpacing(3)

  card.done = CreateFrame("Button", nil, card, "UIPanelButtonTemplate")
  card.done:SetSize(130, 22)
  card.done:SetText("Mark as done")
  CR.ThemeRegisterButton(card.done)
  card.done:SetScript("OnClick", function()
    if card.task then CR.MarkTaskDone(card.task, not card.task.manual) end
  end)
  card.done:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    if card.task and card.task.manual then
      GameTooltip:SetText("Not done yet")
      GameTooltip:AddLine("Puts this step back on the route.", 1, 1, 1, true)
      GameTooltip:Show()
      return
    end
    GameTooltip:SetText("Mark as done")
    GameTooltip:AddLine(card.task and card.task.auto and "The game ticks this off by itself when it's done - "
      .. "use this if it hasn't." or "The game can't tell when this is done - click when you have.", 1, 1, 1, true)
    GameTooltip:Show()
  end)
  card.done:SetScript("OnLeave", GameTooltip_Hide)

  -- "Train": while a trainer that teaches this step is open, trains it there
  local trainPin   -- no trainer open that has it: the place the button pins
  card.trainBtn = CreateFrame("Button", nil, card, "UIPanelButtonTemplate")
  card.trainBtn:SetSize(64, 20)
  card.trainBtn:SetText("Train")
  CR.ThemeRegisterButton(card.trainBtn)
  -- no trainer open that has it: "Trainer", which pins the nearest one (like Vendor for reagents)
  card.trainBtn:SetScript("OnClick", function(self)
    local task = card.task
    if not (task and task.train) then return end
    if trainPin then CR.PinPlace(trainPin) else CR.TrainService(task.train) end
  end)
  card.trainBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    local svc, category, cost = CR.TrainerService(card.task and card.task.train)
    if not svc then
      GameTooltip:SetText("Trainer")
      local pl = trainPin
      if pl then
        GameTooltip:AddLine("Click to pin the nearest trainer: " .. pl.name .. (pl.zone and (", " .. pl.zone) or "") .. ".",
          1, 1, 1, true)
      else
        GameTooltip:AddLine("No trainer position known - see Where.", 1, 0.5, 0.3, true)
      end
      GameTooltip:AddLine("Talk to a trainer that teaches it and this becomes a Train button.", 1, 1, 1, true)
      GameTooltip:Show()
      return
    end
    GameTooltip:SetText("Train")
    if category == "available" then
      GameTooltip:AddLine("Learn it from this trainer now" .. ((cost or 0) > 0 and (" for " .. CR.FormatMoney(cost)) or "") .. ".",
        1, 1, 1, true)
    else
      GameTooltip:AddLine("This trainer has it, but can't teach you it yet (skill or level).", 1, 0.5, 0.3, true)
    end
    GameTooltip:Show()
  end)
  card.trainBtn:SetScript("OnLeave", GameTooltip_Hide)

  -- a Prerequisites card: one shopping list of everything its lines still need (at its first line)
  card.cartBtn = CreateFrame("Button", nil, card, "UIPanelButtonTemplate")
  card.cartBtn:SetSize(80, 20)
  card.cartBtn:SetText("Buy All")
  CR.ThemeRegisterButton(card.cartBtn)
  CR.AddCartIcon(card.cartBtn)
  card.cartBtn:SetScript("OnClick", function()
    if card.task and CR.CreateTaskShoppingList then CR.CreateTaskShoppingList(card.task) end
  end)
  card.cartBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText("Shopping list")
    GameTooltip:AddLine("Makes an Auctionator shopping list of everything on this card you still need to buy "
      .. "(less what's in your bags). Vendor items are left off - use their Vendor buttons.", 1, 1, 1, true)
    if CR.ShareTipLine then CR.ShareTipLine(GameTooltip) end
    GameTooltip:Show()
  end)
  card.cartBtn:SetScript("OnLeave", GameTooltip_Hide)
  card.cartBtn:Hide()

  local KIND_LABEL = { train = "TRAINING", book = "BOOK", quest = "QUEST", recipe = "LEARN A RECIPE", buy = "SHOPPING",
                       guide = "NEXT STEP" }

  -- Lays the card out top to bottom for this width; returns its height.
  function card:Fill(task, w)
    self.task = task
    w = w or self:GetWidth() or width
    self:SetWidth(w)
    self.icon:SetTexture(task.icon or "Interface\\Icons\\INV_Misc_Note_01")
    self.kind:SetText((KIND_LABEL[task.kind] or "NEXT STEP") .. (task.done and "  -  DONE"
      or (task.waiting and string.format("  -  AT %s %d", (task.skillName or ""):upper(), task.waiting))
      or (task.prep and "  -  GET READY" or "")))
    self.title:SetWidth(w - 54)
    self.title:SetText(task.title or "")
    local y = -math.max(48, 22 + (self.title:GetStringHeight() or 18)) - 10

    self.text:ClearAllPoints()
    self.text:SetPoint("TOPLEFT", 0, y)
    self.text:SetWidth(w)
    self.text:SetText(task.text or "")
    y = y - (self.text:GetStringHeight() or 14) - 12

    -- a trainer that teaches it is open: Train at the end of its "Learn ..." line
    local svc, category = nil, nil
    if task.train and not task.done and CR.TrainerService then svc, category = CR.TrainerService(task.train) end
    -- open trainer has it: Train (grey until it can teach you). Otherwise: Trainer, pinning the
    -- nearest place in Where (grey when there's none).
    local showTrain = task.train ~= nil and not task.done and category ~= "used"
    local trainLine
    if showTrain then
      for i, c in ipairs(task.checks) do if c.train then trainLine = i end end
      trainLine = trainLine or #task.checks
    end
    trainPin = (not svc) and task.places and task.places[1] or nil
    self.trainBtn:SetText(svc and "Train" or "Trainer")
    self.trainBtn:SetShown(showTrain and trainLine ~= nil and trainLine > 0)
    self.trainBtn:SetEnabled((svc and category == "available") or (not svc and trainPin ~= nil))

    local cartLine = (task.cart and not task.done and #task.checks > 0) and 1 or nil
    self.cartBtn:SetShown(cartLine ~= nil)
    -- a checklist with a Pin on any line: a grid (Pins in their own column, text in the next)
    local grid = task.pinColumn
    for _, c in ipairs(task.checks) do if c.place then grid = true end end
    for i, fs in ipairs(self.checks) do
      local c = task.checks[i]
      local pin = self.checkPins[i]
      local buy = self.checkBuys[i]
      pin.place = c and c.place
      pin:SetShown(c and c.place and true or false)
      local buyW = 0
      if c and c.buy and not c.ok and not task.done and CR.SetBuyButton then
        local id, need = c.buy.item, c.buy.need
        local function Short(item) return math.max(0, need - (CR.BagsAndElsewhere(item))) end
        buyW = CR.SetBuyButton(buy, id, function(b) CR.OpenBuy(id, Short(id), b, Short, card) end,
          CR.HasVendorPlaces and CR.HasVendorPlaces(id))
      else
        buy:Hide()
      end
      local craft = self.checkCrafts[i]
      if c and c.craft and not c.ok and not task.done then
        craft.craft = c.craft
        craft:SetEnabled(c.craft.learned ~= false)
        craft:Show()
        buyW = math.max(buyW, 46)
      else
        craft.craft = nil
        craft:Hide()
      end
      local sep = self.checkSeps[i]
      if c and c.sep then
        y = y - 3
        sep:ClearAllPoints()
        sep:SetPoint("TOPLEFT", self, "TOPLEFT", 0, y)
        sep:SetPoint("TOPRIGHT", self, "TOPLEFT", w, y)
        sep:Show()
        y = y - 6
      else
        sep:Hide()
      end
      if c then
        local indent = ((c.place or grid) and 46 or 0) + (c.sub and 16 or 0)
        local hasTrain = self.trainBtn:IsShown() and i == trainLine
        local hasCart = i == cartLine
        fs:ClearAllPoints()
        fs:SetWidth(w - indent - (hasTrain and 70 or 0) - (buyW > 0 and buyW + 6 or 0) - (hasCart and 86 or 0))
        fs:SetText((c.ok and TICK or CROSS) .. c.text)
        fs:SetTextColor(c.ok and 0.6 or 1, c.ok and 1 or 0.85, c.ok and 0.6 or 0.6)
        fs:Show()
        local textH = fs:GetStringHeight() or 14
        if hasTrain then
          self.trainBtn:ClearAllPoints()
          self.trainBtn:SetPoint("TOPRIGHT", self, "TOPLEFT", w, y + (grid and 0 or 2))
          textH = math.max(textH, grid and 17 or 18)
        end
        if hasCart then
          self.cartBtn:ClearAllPoints()
          self.cartBtn:SetPoint("TOPRIGHT", self, "TOPLEFT", w, y + (grid and 0 or 2))
          textH = math.max(textH, grid and 17 or 18)
        end
        if buyW > 0 then
          local btn = craft:IsShown() and craft or buy
          btn:ClearAllPoints()
          btn:SetPoint("TOPRIGHT", self, "TOPLEFT", w, y + (grid and 0 or 2))
          textH = math.max(textH, grid and 17 or 18)
        end
        if grid then
          -- a checklist with pins on its lines: a grid - the Pins in a column of their own on the
          -- left, every line's text in the next column, every row the same height (text centred
          -- on its Pin)
          if c.place then
            pin:ClearAllPoints()
            pin:SetPoint("TOPLEFT", 0, y)
          end
          fs:SetPoint("TOPLEFT", indent, y - 3)
          y = y - math.max(20, textH + 3) - 3
        else
          if c.place then
            pin:ClearAllPoints()
            pin:SetPoint("TOPLEFT", 0, y + 2)
          end
          fs:SetPoint("TOPLEFT", indent, y)
          y = y - math.max(c.place and 20 or 0, textH) - 4
        end
      else
        fs:Hide()
      end
    end

    if task.progress then
      local p = task.progress
      self.bar:ClearAllPoints()
      self.bar:SetPoint("TOPLEFT", 0, y - 4)
      self.bar:SetWidth(w)
      local span = math.max(1, p.to - p.from)
      self.bar:SetValue(math.max(0, math.min(1, (p.cur - p.from) / span)))
      self.bar:SetStatusBarColor(CR.ProfessionColor(task.skillName))
      self.bar.text:SetText(string.format("%s %d / %d", task.skillName or "", p.cur, p.to))
      self.bar:Show()
      y = y - 26
    else
      self.bar:Hide()
    end

    y = y - 6
    self.whereLabel:ClearAllPoints()
    self.whereLabel:SetPoint("TOPLEFT", 0, y)
    y = y - 20
    local shown = 0
    for i, row in ipairs(self.places) do
      local pl = task.places[i]
      if pl then
        shown = shown + 1
        row.place = pl
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, y)
        row:SetWidth(w)
        local where = pl.dist and (pl.zone .. CR.ColorText("  " .. Yards(pl.dist), "aaaaaa"))
          or (pl.far and (pl.zone .. CR.ColorText("  (another continent)", "aaaaaa")) or pl.zone)
        row.text:SetText(pl.name .. CR.ColorText("  -  ", "888888") .. where)
        row:Show()
        y = y - 26
      else
        row:Hide()
      end
    end
    -- a checklist that pins on its own lines has no Where list
    local noWhere = shown == 0 and task.pinColumn
    self.whereLabel:SetShown(not noWhere)
    if noWhere then
      self.noPlace:Hide()
      y = y + 20
    elseif shown == 0 then
      self.noPlace:ClearAllPoints()
      self.noPlace:SetPoint("TOPLEFT", 0, y)
      self.noPlace:SetWidth(w)
      self.noPlace:SetText(TrainerSpellsProfessionTrainers and "Follow the directions above - no map position known."
        or "Install the TrainerSpells addon to see where trainers and vendors are, with map pins.")
      self.noPlace:Show()
      y = y - (self.noPlace:GetStringHeight() or 14) - 6
    else
      self.noPlace:Hide()
    end

    y = y - 6
    if task.cost and task.cost > 0 then
      self.cost:ClearAllPoints()
      self.cost:SetPoint("TOPLEFT", 0, y)
      self.cost:SetText(CR.ColorText("Cost: ", "ffd100") .. CR.FormatMoney(task.cost))
      self.cost:Show()
      y = y - 22
    else
      self.cost:Hide()
    end

    if task.nodes and #task.nodes.list > 0 then
      self.nodesLabel:ClearAllPoints()
      self.nodesLabel:SetPoint("TOPLEFT", 0, y)
      self.nodesLabel:SetText(task.nodes.label or "Gather")
      self.nodesLabel:Show()
      y = y - 20
      local lines = {}
      for _, n in ipairs(task.nodes.list) do
        local col = n.ok and "40ff40" or "ff4040"
        table.insert(lines, CR.ColorText(n.name, col) .. CR.ColorText("  " .. n.skill, n.ok and "aaaaaa" or "ff8080"))
      end
      self.nodes:ClearAllPoints()
      self.nodes:SetPoint("TOPLEFT", 0, y)
      self.nodes:SetWidth(w)
      self.nodes:SetText(table.concat(lines, "\n"))
      self.nodes:Show()
      y = y - (self.nodes:GetStringHeight() or 14) - 10
    else
      self.nodesLabel:Hide()
      self.nodes:Hide()
    end

    -- done by the game: nothing to click; ticked by hand: can be undone
    self.done:ClearAllPoints()
    self.done:SetPoint("TOPLEFT", 0, y - 4)
    self.done:SetText(task.manual and "Not done yet" or "Mark as done")
    self.done:SetShown(not task.done or task.manual)
    y = y - 30
    self:SetHeight(-y)
    self:Show()
    return -y
  end

  return card
end

-- The card in a scrolling box, for when there's more than fits (long guide text, many
-- objectives). Anchor the box's top and bottom; :Fill(task, w) / :Hide() as on the card.
-- Mouse wheel scrolls; a slim bar on the right shows where you are.
function CR.CreateTaskScroll(parent, width)
  local box = CreateFrame("Frame", nil, parent)
  box:SetWidth(width + 12)
  box:Hide()
  local sf = CreateFrame("ScrollFrame", nil, box)
  sf:SetPoint("TOPLEFT", 0, 0)
  sf:SetPoint("BOTTOMRIGHT", -12, 0)
  -- (the card's buttons - Pin, the places, Mark as done - are frames: clipped to the box too, so
  -- nothing runs past it; the rest is reached by scrolling)
  if sf.SetClipsChildren then sf:SetClipsChildren(true) end
  local card = CR.CreateTaskCard(sf, width)
  card:SetPoint("TOPLEFT", 0, 0)
  sf:SetScrollChild(card)
  box.card = card

  local track = CreateFrame("Frame", nil, box, "BackdropTemplate")
  track:SetWidth(5)
  track:SetPoint("TOPRIGHT", 0, 0)
  track:SetPoint("BOTTOMRIGHT", 0, 0)
  CR.Backdrop(track, 0.1, 0.1, 0.1, 0.8)
  track.crOwnBorder = true
  local thumb = track:CreateTexture(nil, "OVERLAY")
  thumb:SetColorTexture(0.6, 0.6, 0.6, 0.9)
  thumb:SetWidth(5)

  local function MaxScroll() return math.max(0, (card:GetHeight() or 0) - (sf:GetHeight() or 0)) end
  local function Update()
    local max = MaxScroll()
    if (sf:GetVerticalScroll() or 0) > max then sf:SetVerticalScroll(max) end
    track:SetShown(max > 0)
    if max <= 0 then return end
    local vis, total = sf:GetHeight() or 1, card:GetHeight() or 1
    local h = math.max(16, vis * vis / total)
    thumb:SetHeight(h)
    thumb:ClearAllPoints()
    thumb:SetPoint("TOP", track, "TOP", 0, -(vis - h) * ((sf:GetVerticalScroll() or 0) / max))
  end
  sf:EnableMouseWheel(true)
  sf:SetScript("OnMouseWheel", function(_, delta)
    sf:SetVerticalScroll(math.max(0, math.min(MaxScroll(), (sf:GetVerticalScroll() or 0) - delta * 40)))
    Update()
  end)
  sf:SetScript("OnSizeChanged", Update)

  function box:Fill(task, w)
    w = w or width
    self:SetWidth(w + 12)
    -- a different step starts at the top
    if self.lastKey ~= task.key then sf:SetVerticalScroll(0) end
    self.lastKey = task.key
    card:Fill(task, w)
    self:Show()
    Update()
    if C_Timer then C_Timer.After(0, Update) end   -- once the box has its size
    return card:GetHeight()
  end
  return box
end
