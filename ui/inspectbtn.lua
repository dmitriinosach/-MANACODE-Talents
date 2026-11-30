local ADDON, ns = ...
local button
local function snapshot()
    local unit = InspectFrame and InspectFrame.unit
    if not unit or not UnitExists(unit) then return nil end
    local _, class = UnitClass(unit)
    return ns.InspectSnapshot(UnitName(unit), class), UnitName(unit)
end
local function onClick()
    local data, name = snapshot()
    if not name then return end
    if not data then
        ns.warn(ns.T("msg.target_empty", name))
        return
    end
    ns.ShowInspected(data)
end
local redirect = CreateFrame("Frame")
redirect:Hide()
local waitLeft = 0
local WAIT = 5
local readyName
local function tryRedirect()
    if not (InspectTalentFrame and InspectTalentFrame:IsVisible() and ns.WideMode()) then return true end
    local data, name = snapshot()
    if not data or name ~= readyName then return false end
    ns.ShowInspected(data)
    HideUIPanel(InspectFrame)
    return true
end
redirect:SetScript("OnUpdate", function(self, elapsed)
    waitLeft = waitLeft - elapsed
    if tryRedirect() or waitLeft <= 0 then self:Hide() end
end)
redirect:RegisterEvent("INSPECT_TALENT_READY")
redirect:SetScript("OnEvent", function(self)
    local unit = InspectFrame and InspectFrame:IsShown() and InspectFrame.unit
    if not (unit and UnitExists(unit)) then return end
    readyName = UnitName(unit)
    if self:IsShown() then tryRedirect() end
end)
local function onTalentsShow()
    if not ns.WideMode() then return end
    waitLeft = WAIT
    redirect:Show()
end
local function attach()
    if button or not InspectFrame then return end
    button = CreateFrame("Button", nil, InspectFrame)
    button:SetWidth(32); button:SetHeight(32)
    local close = InspectFrameCloseButton
    if close then
        button:SetPoint("RIGHT", close, "LEFT", 8, 0)
    else
        button:SetPoint("CENTER", InspectFrame, "TOPRIGHT", -70, -25)
    end
    button:SetFrameLevel(InspectFrame:GetFrameLevel() + 5)
    button:SetNormalTexture("Interface\\Buttons\\UI-Panel-BiggerButton-Up")
    button:SetPushedTexture("Interface\\Buttons\\UI-Panel-BiggerButton-Down")
    button:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight", "ADD")
    button:SetScript("OnClick", onClick)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(ns.T("act.inspect_trees"), 1, 1, 1)
        GameTooltip:AddLine(ns.T("tip.inspect_trees"), nil, nil, nil, true)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    if InspectTalentFrame then InspectTalentFrame:HookScript("OnShow", onTalentsShow) end
    InspectFrame:HookScript("OnShow", function() readyName = nil end)
end
local boot = CreateFrame("Frame")
boot:RegisterEvent("ADDON_LOADED")
boot:RegisterEvent("PLAYER_LOGIN")
boot:SetScript("OnEvent", function(_, event, name)
    if event == "PLAYER_LOGIN" or name == "Blizzard_InspectUI" then
        if IsAddOnLoaded("Blizzard_InspectUI") then attach() end
    end
end)
