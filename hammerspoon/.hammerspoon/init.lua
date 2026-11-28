local function toggleWezTerm()
    local appName = "WezTerm"
    local app = hs.application.get(appName)

    if app then
        if app:isFrontmost() then
            -- 如果 WezTerm 已经在最前面，则隐藏它
            app:hide()
        else
            -- 如果 WezTerm 在后台，则激活并推到最前面
            app:activate()
        end
    else
        -- 如果 WezTerm 没有运行，则启动它
        hs.application.launchOrFocus(appName)
    end
end

hs.hotkey.bind({"cmd"}, "return", toggleWezTerm)
hs.hotkey.bind({"ctrl", "cmd"}, "return", toggleWezTerm)

hs.hotkey.bind({"ctrl", "cmd", "shift"}, "return", function()
    local browserBundleID = hs.urlevent.getDefaultHandler("https")
    if browserBundleID then
        hs.application.launchOrFocusByBundleID(browserBundleID)
    end
end)
