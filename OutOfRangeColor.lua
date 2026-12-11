local bars = {
    MainActionBar, MultiBarBottomLeft, MultiBarBottomRight, MultiBarRight,
    MultiBarLeft, MultiBar5, MultiBar6, MultiBar7,
}
local ours = {}

local function paint(button, outOfRange)
    local isUsable, noMana = C_ActionBar.IsUsableAction(button.action)
    local icon = button.icon
    if outOfRange and noMana then
        icon:SetVertexColor(0.7, 0.2, 1.0)
    elseif outOfRange then
        icon:SetVertexColor(0.8, 0.1, 0.1)
    -- Blizzard's UpdateUsable colors.
    elseif isUsable then
        icon:SetVertexColor(1.0, 1.0, 1.0)
    elseif noMana then
        icon:SetVertexColor(0.5, 0.5, 1.0)
    else
        icon:SetVertexColor(0.4, 0.4, 0.4)
    end
end

local function onUpdateUsable(button)
    if C_ActionBar.IsActionInRange(button.action) == false then
        paint(button, true)
    end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
    for _, bar in ipairs(bars) do
        for _, button in ipairs(bar.actionButtons) do
            ours[button] = true
            hooksecurefunc(button, "UpdateUsable", onUpdateUsable)
        end
    end
    -- Undoes Blizzard's red keybind text.
    hooksecurefunc("ActionButton_UpdateRangeIndicator", function(button, checksRange, inRange)
        if ours[button] then
            button.HotKey:SetVertexColor(ACTIONBAR_HOTKEY_FONT_COLOR:GetRGB())
            paint(button, checksRange and not inRange)
        end
    end)
end)
