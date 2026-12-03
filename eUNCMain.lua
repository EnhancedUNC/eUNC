local WindUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"
))()

local Env = (getgenv and getgenv()) or _G

local EUNC_URL = "https://raw.githubusercontent.com/EnhancedUNC/eUNC/main/src/main.lua"

local Defaults = {
    printindividualresults = true,
    printsubtests = false,
    printsubtestdetails = false,
    printtestdetails = false,
    delaybetweentests = 0,
    printtesttimetaken = false,
    savetodevice = false,
}

local GUISettings = {
    openconsole = false,
}

local Config = Env.eUNCDebug or {}
local SavedGUISettings = Env.eUNCGUIConfig or {}

for key, value in pairs(Defaults) do
    if Config[key] == nil then
        Config[key] = value
    end
end

for key, value in pairs(GUISettings) do
    if SavedGUISettings[key] == nil then
        SavedGUISettings[key] = value
    end
end

Env.eUNCDebug = Config
Env.eUNCGUIConfig = SavedGUISettings

local State = {
    Running = false,
    ConsoleOpened = false,
    LastConsoleMethod = nil,
}

local ProgressCallback

local function notify(title, message, duration)
    WindUI:Notify({
        Title = title,
        Content = message,
        Duration = duration or 3,
    })
end

local function updateConfig(key, value)
    Config[key] = value
    Env.eUNCDebug = Config
end

local function updateGUISetting(key, value)
    SavedGUISettings[key] = value
    Env.eUNCGUIConfig = SavedGUISettings
end

local function copyText(value)
    if type(setclipboard) ~= "function" then
        return false
    end

    return pcall(setclipboard, value)
end

local function getFunction(name)
    local success, result = pcall(function()
        return Env[name] or _G[name]
    end)

    if success and type(result) == "function" then
        return result
    end

    return nil
end

local function openDeveloperConsole()
    local StarterGui = game:GetService("StarterGui")

    for attempt = 1, 10 do
        local success, err = pcall(function()
            StarterGui:SetCore("DevConsoleVisible", true)
        end)

        if success then
            State.ConsoleOpened = true
            State.LastConsoleMethod = "Roblox Developer Console"
            print("[eUNC GUI] Roblox Developer Console opened.")
            return true
        end

        warn("[eUNC GUI] Developer Console attempt " .. attempt .. " failed: " .. tostring(err))
        task.wait(0.2)
    end

    State.ConsoleOpened = false
    State.LastConsoleMethod = nil
    notify("Console Unavailable", "Could not open the Roblox Developer Console. You can press F9.")
    return false
end

local function openConsole()
    -- Always open Roblox's in-game F9 Developer Console. Never open rconsole.
    return openDeveloperConsole()
end

local function getExecutorInformation()
    local name = "Unknown"
    local version = "Unknown"

    local identify = getFunction("identifyexecutor")

    if identify then
        local success, executorName, executorVersion = pcall(identify)

        if success then
            name = tostring(executorName or "Unknown")
            version = tostring(executorVersion or "Unknown")
        end
    else
        local getName = getFunction("getexecutorname")

        if getName then
            local success, executorName = pcall(getName)

            if success then
                name = tostring(executorName or "Unknown")
            end
        end
    end

    return name, version
end

local ExecutorName, ExecutorVersion = getExecutorInformation()

local function serializeConfiguration()
    local output = "getgenv().eUNCDebug = {\n"

    for key, value in pairs(Defaults) do
        output ..= string.format(
            '    ["%s"] = %s,\n',
            key,
            tostring(Config[key])
        )
    end

    output ..= "}\n\ngetgenv().eUNCGUIConfig = {\n"

    for key, value in pairs(GUISettings) do
        output ..= string.format(
            '    ["%s"] = %s,\n',
            key,
            tostring(SavedGUISettings[key])
        )
    end

    output ..= "}"

    return output
end

local function resetConfiguration()
    for key, value in pairs(Defaults) do
        Config[key] = value
    end

    for key, value in pairs(GUISettings) do
        SavedGUISettings[key] = value
    end

    Env.eUNCDebug = Config
    Env.eUNCGUIConfig = SavedGUISettings
end

local function executeBenchmark()
    if State.Running then
        notify("eUNC", "A benchmark is already running.")
        return
    end

    State.Running = true
    Env.eUNCDebug = Config

    if SavedGUISettings.openconsole then
        openConsole()
    end

    notify("eUNC", "Preparing benchmark...")

    task.spawn(function()
        local success, err = pcall(function()
            local source = game:HttpGet(EUNC_URL)

            assert(
                type(source) == "string" and #source > 0,
                "Failed to download eUNC source."
            )

            local execute, compileError = loadstring(source)

            assert(
                type(execute) == "function",
                "Compilation failed: " .. tostring(compileError)
            )

            execute()
        end)

        State.Running = false

        if not success then
            warn("[eUNC GUI] Benchmark failed: " .. tostring(err))

            notify(
                "Execution Error",
                tostring(err),
                6
            )
        else
            notify("eUNC", "Benchmark execution finished.")
        end
    end)
end

local Window = WindUI:CreateWindow({
    Title = "eUNC Benchmarking",
    Icon = "clipboard",
    Author = "EnhancedUNC Organization",
    Folder = "eUNC",

    Size = UDim2.fromOffset(580, 460),
    MinSize = Vector2.new(560, 350),
    MaxSize = Vector2.new(850, 560),

    ToggleKey = Enum.KeyCode.LeftShift,
    Transparent = true,
    Theme = "Dark",
    Resizable = true,
    SideBarWidth = 200,
    BackgroundImageTransparency = 0.42,
    HideSearchBar = true,
    ScrollBarEnabled = false,
    
    OpenButton = {
        Title = "Open eUNC",
        Icon = "clipboard",
        CornerRadius = UDim.new(1, 0),
        StrokeThickness = 3,
        Enabled = true,
        Draggable = false,
        OnlyMobile = false,
        Scale = 1,
        Color = ColorSequence.new(
            Color3.fromHex("#000000"),
            Color3.fromHex("#000000")
        ),
    },

    User = {
        Enabled = false,
        Anonymous = false,
    },
})

local Dashboard = Window:Tab({
    Title = "Dashboard",
    Icon = "layout-dashboard",
})

Dashboard:Section({
    Title = "Benchmark Information",
})

Dashboard:Paragraph({
    Title = "eUNC Benchmark",
    Desc = "Open-source Roblox executor benchmark by EnhancedUNC Organization.",
})

Dashboard:Paragraph({
    Title = "Executor Information",
    Desc = "Name: " .. ExecutorName .. "\nVersion: " .. ExecutorVersion,
})

Dashboard:Section({
    Title = "Project Links",
})

Dashboard:Button({
    Title = "GitHub Repository",
    Icon = "github",
    Callback = function()
        if copyText("https://github.com/EnhancedUNC/eUNC") then
            notify("Copied", "GitHub URL copied.")
        else
            notify("GitHub", "https://github.com/EnhancedUNC/eUNC")
        end
    end,
})

Dashboard:Button({
    Title = "GitLab Repository",
    Icon = "git-branch",
    Callback = function()
        if copyText("https://gitlab.com/EnhancedUNC/eUNC") then
            notify("Copied", "GitLab URL copied.")
        else
            notify("GitLab", "https://gitlab.com/EnhancedUNC/eUNC")
        end
    end,
})

Dashboard:Section({
    Title = "Interface",
})

Dashboard:Button({
    Title = "Unload UI",
    Icon = "power",
    Callback = function()
        if Env.eUNCOnProgress == ProgressCallback then
            Env.eUNCOnProgress = nil
        end
        Window:Destroy()
    end,
})

local Execute = Window:Tab({
    Title = "Execute",
    Icon = "play",
})

Execute:Section({
    Title = "Benchmark Execution",
})

Execute:Paragraph({
    Title = "Ready to Run",
    Desc = "Run the original eUNC benchmark using your current configuration.",
})

Execute:Button({
    Title = "Run eUNC",
    Icon = "play",
    Callback = executeBenchmark,
})

local AdvancedResults = Window:Tab({
    Title = "Advanced Results",
    Icon = "list-checks",
})

AdvancedResults:Section({
    Title = "Result Filters",
})

local AdvancedShowStatus = {
    pass = true,
    not_passed = true,
    unknown = true,
    skipped = true,
}

local AdvancedStatusInfo = {
    pass = { title = "✅ Passed", label = "Passed" },
    not_passed = { title = "❌ Failed", label = "Failed" },
    unknown = { title = "⏺️ Unknown", label = "Unknown" },
    skipped = { title = "🔳 Skipped", label = "Skipped" },
}

local AdvancedSummary = AdvancedResults:Paragraph({
    Title = "Benchmark Results",
    Desc = "Run eUNC to populate results. Completed checks will appear here.",
})

local AdvancedResultCache = {}
local AdvancedSections = {}
local AdvancedResetAt = 0

local function clearAdvancedSections()
    for _, section in ipairs(AdvancedSections) do
        if section and type(section.Destroy) == "function" then
            pcall(function()
                section:Destroy()
            end)
        end
    end

    AdvancedSections = {}
end

local function getAdvancedCounts(results)
    local counts = {
        pass = 0,
        not_passed = 0,
        unknown = 0,
        skipped = 0,
    }

    for _, result in ipairs(results) do
        local status = AdvancedStatusInfo[result.status] and result.status or "unknown"
        counts[status] += 1
    end

    return counts
end

local function renderAdvancedResults()
    clearAdvancedSections()

    local grouped = {}

    for _, result in ipairs(AdvancedResultCache) do
        local status = AdvancedStatusInfo[result.status] and result.status or "unknown"

        if AdvancedShowStatus[status] then
            local category = tostring(result.category or "uncategorized")
            grouped[status] = grouped[status] or {}
            grouped[status][category] = grouped[status][category] or {}
            table.insert(
                grouped[status][category],
                tostring(result.name or "Unnamed function")
            )
        end
    end

    local statusOrder = { "pass", "not_passed", "unknown", "skipped" }

    for _, status in ipairs(statusOrder) do
        local categories = grouped[status]

        if categories then
            local categoryNames = {}
            for category in pairs(categories) do
                table.insert(categoryNames, category)
            end
            table.sort(categoryNames)

            if #categoryNames > 0 then
                local statusSection = AdvancedResults:Section({
                    Title = AdvancedStatusInfo[status].title,
                    Opened = true,
                    Box = true,
                })
                table.insert(AdvancedSections, statusSection)

                for _, category in ipairs(categoryNames) do
                    statusSection:Paragraph({
                        Title = category,
                        Desc = table.concat(categories[category], "\n"),
                    })
                end
            end
        end
    end

    local counts = getAdvancedCounts(AdvancedResultCache)
    local visibleTotal = 0

    for status, count in pairs(counts) do
        if AdvancedShowStatus[status] then
            visibleTotal += count
        end
    end

    local progress = Env.eUNCProgress
    local running = type(progress) == "table" and progress.running == true

    AdvancedSummary:SetDesc(string.format(
        "Showing %d of %d stored results.\n✅ %d Passed | ❌ %d Failed | ⏺️ %d Unknown | 🔳 %d Skipped\n%s",
        visibleTotal,
        #AdvancedResultCache,
        counts.pass,
        counts.not_passed,
        counts.unknown,
        counts.skipped,
        running and "Benchmark running..." or "Latest results loaded."
    ))
end

local function appendAdvancedResult(result)
    if type(result) ~= "table" then
        return
    end

    table.insert(AdvancedResultCache, {
        name = result.name,
        category = result.category,
        status = result.status,
    })

    renderAdvancedResults()
end

local function loadAdvancedResults(report)
    report = type(report) == "table" and report or {}
    local results = type(report.results) == "table" and report.results or {}

    AdvancedResultCache = {}
    for _, result in ipairs(results) do
        table.insert(AdvancedResultCache, {
            name = result.name,
            category = result.category,
            status = result.status,
        })
    end

    AdvancedResetAt = #results
    renderAdvancedResults()
end

local function refreshAdvancedResults()
    local progress = Env.eUNCProgress
    local report = Env.eUNCResults

    if type(progress) == "table" and type(progress.results) == "table" then
        report = {
            results = progress.results,
            passed = progress.passed,
            notPassed = progress.notPassed,
            unknown = progress.unknown,
            skipped = progress.skipped,
            total = progress.completed,
        }
    end

    if type(report) ~= "table" then
        AdvancedSummary:SetDesc("No results yet. Run eUNC first.")
        return
    end

    loadAdvancedResults(report)
    notify("Advanced Results", "Results refreshed.")
end

local function resetAdvancedResults()
    local progress = Env.eUNCProgress
    AdvancedResetAt = type(progress) == "table"
        and tonumber(progress.completed)
        or 0

    AdvancedResultCache = {}
    renderAdvancedResults()
    AdvancedSummary:SetDesc(
        "Results view cleared. New completed checks will appear here. Existing benchmark results are preserved."
    )
    notify("Advanced Results", "Results view has been reset.")
end

AdvancedResults:Toggle({
    Title = "Show Failed",
    Desc = "Display failed checks in Advanced Results.",
    Value = true,
    Callback = function(value)
        AdvancedShowStatus.not_passed = value
        renderAdvancedResults()
    end,
})

AdvancedResults:Toggle({
    Title = "Show Unknown",
    Desc = "Display unknown checks in Advanced Results.",
    Value = true,
    Callback = function(value)
        AdvancedShowStatus.unknown = value
        renderAdvancedResults()
    end,
})

AdvancedResults:Toggle({
    Title = "Show Skipped",
    Desc = "Display skipped checks in Advanced Results.",
    Value = true,
    Callback = function(value)
        AdvancedShowStatus.skipped = value
        renderAdvancedResults()
    end,
})

AdvancedResults:Section({
    Title = "Results",
})

AdvancedResults:Button({
    Title = "Refresh Results",
    Icon = "refresh-cw",
    Callback = refreshAdvancedResults,
})

AdvancedResults:Button({
    Title = "Reset Results",
    Icon = "trash-2",
    Callback = resetAdvancedResults,
})

ProgressCallback = function(report, result)
    if type(report) ~= "table" then
        return
    end

    if result and type(report.results) == "table" then
        local completed = tonumber(report.total) or #report.results

        if completed > AdvancedResetAt then
            appendAdvancedResult(result)
        end
    elseif type(report.results) == "table" then
        -- Final report callback: keep the existing view unless it was not populated.
        if #AdvancedResultCache == 0 and #report.results > 0 and AdvancedResetAt == 0 then
            loadAdvancedResults(report)
        end
    end

    local counts = getAdvancedCounts(AdvancedResultCache)
    local running = Env.eUNCProgress and Env.eUNCProgress.running == true

    AdvancedSummary:SetDesc(string.format(
        "%d displayed results | ✅ %d Passed | ❌ %d Failed | ⏺️ %d Unknown | 🔳 %d Skipped\n%s",
        #AdvancedResultCache,
        counts.pass,
        counts.not_passed,
        counts.unknown,
        counts.skipped,
        running and "Benchmark running..." or "Latest results loaded."
    ))
end

Env.eUNCOnProgress = ProgressCallback

-- Populate the page if a previous run already produced results.
if type(Env.eUNCProgress) == "table" and type(Env.eUNCProgress.results) == "table" then
    loadAdvancedResults(Env.eUNCProgress)
elseif type(Env.eUNCResults) == "table" then
    loadAdvancedResults(Env.eUNCResults)
end

local Customize = Window:Tab({
    Title = "Customize",
    Icon = "sliders-horizontal",
})

Customize:Section({
    Title = "Result Settings",
})

Customize:Toggle({
    Title = "Print Individual Results",
    Desc = "Print the result of each benchmark test.",
    Value = Config.printindividualresults,
    Callback = function(value)
        updateConfig("printindividualresults", value)
    end,
})

Customize:Toggle({
    Title = "Print Test Details",
    Desc = "Print additional information about tests.",
    Value = Config.printtestdetails,
    Callback = function(value)
        updateConfig("printtestdetails", value)
    end,
})

Customize:Toggle({
    Title = "Print Time Taken",
    Desc = "Display how long each test takes.",
    Value = Config.printtesttimetaken,
    Callback = function(value)
        updateConfig("printtesttimetaken", value)
    end,
})

Customize:Section({
    Title = "Execution Settings",
})

Customize:Input({
    Title = "Delay Between Test Starts",
    Desc = "Seconds to wait between starting tests. Completed results are still reported immediately.",
    Placeholder = "0",
    Value = tostring(Config.delaybetweentests),
    Callback = function(value)
        local number = tonumber(value)

        if number and number >= 0 then
            updateConfig("delaybetweentests", number)
        else
            notify("Invalid Value", "Enter a non-negative number.")
        end
    end,
})

Customize:Toggle({
    Title = "Save to Device",
    Desc = "Enable eUNC's existing result-saving option.",
    Value = Config.savetodevice,
    Callback = function(value)
        updateConfig("savetodevice", value)
    end,
})

local SubTest = Window:Tab({
    Title = "Sub Test",
    Icon = "list-checks",
})

SubTest:Section({
    Title = "Sub-Test Output",
})

SubTest:Paragraph({
    Title = "About Sub-Tests",
    Desc = "Control sub-test output. The original eUNC runner handles sub-test execution.",
})

SubTest:Toggle({
    Title = "Print Sub-Tests",
    Desc = "Print individual sub-test results.",
    Value = Config.printsubtests,
    Callback = function(value)
        updateConfig("printsubtests", value)
    end,
})

SubTest:Toggle({
    Title = "Print Sub-Test Details",
    Desc = "Print additional information about sub-tests.",
    Value = Config.printsubtestdetails,
    Callback = function(value)
        updateConfig("printsubtestdetails", value)
    end,
})

local Configs = Window:Tab({
    Title = "Configs",
    Icon = "settings",
})

Configs:Section({
    Title = "Interface Settings",
})

Configs:Toggle({
    Title = "Open Console on Execute",
    Desc = "Open the executor console when Run eUNC is pressed.",
    Value = SavedGUISettings.openconsole,
    Callback = function(value)
        updateGUISetting("openconsole", value)
    end,
})

Configs:Button({
    Title = "Test Console",
    Icon = "terminal",
    Callback = function()
        if openConsole() then
            notify(
                "Console Test",
                "Opened using " .. tostring(State.LastConsoleMethod)
            )
        end
    end,
})

Configs:Section({
    Title = "Configuration Management",
})

Configs:Button({
    Title = "Reset to Defaults",
    Icon = "rotate-ccw",
    Callback = function()
        resetConfiguration()

        notify(
            "Configuration",
            "Configuration reset. Reopen the GUI to refresh displayed controls."
        )
    end,
})

Configs:Button({
    Title = "Copy Configuration",
    Icon = "copy",
    Callback = function()
        local output = serializeConfiguration()

        if copyText(output) then
            notify("Configuration", "Configuration copied to clipboard.")
        else
            warn(output)
            notify("Configuration", "Clipboard unavailable. Check console.")
        end
    end,
})

Configs:Button({
    Title = "View Configuration",
    Icon = "terminal",
    Callback = function()
        print("========== eUNC CONFIGURATION ==========")

        for key, value in pairs(Config) do
            print(key .. " = " .. tostring(value))
        end

        print("========== GUI CONFIGURATION ==========")

        for key, value in pairs(SavedGUISettings) do
            print(key .. " = " .. tostring(value))
        end

        print("========================================")

        notify("Configuration", "Configuration printed.")
    end,
})

Window:SelectTab(1)

notify("eUNC GUI", "Interface loaded successfully.")
