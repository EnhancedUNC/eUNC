local Results = {}

local PREFIX = "[eUNC]"
local SEPARATOR = "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

local STATUS = {
    pass = { label = "PASS", symbol = "✅" },
    not_passed = { label = "NOT PASSED", symbol = "❌" },
    unknown = { label = "UNKNOWN", symbol = "⏺️" },
    skipped = { label = "SKIPPED", symbol = "🔳" }
}

local function printLine(message)
    print(PREFIX .. " " .. tostring(message))
end

local function getStatus(status)
    return STATUS[status] or STATUS.unknown
end

local function formatNumber(value, format)
    local number = tonumber(value) or 0
    return string.format(format or "%d", number)
end

function Results.printBanner()
    printLine("   ________  ________   _______   _______")
    printLine("  /        \\/    /   \\//   /   \\//       \\")
    printLine(" /         /         //        //        /")
    printLine("/        _/        //         /       --/")
    printLine("\\________/\\_______//\\__/_____/\\________/")

    printLine("Enhanced UNC Benchmark")
    printLine("No spoof, just proof.")
    printLine(SEPARATOR)
end

function Results.printExecutor(information)
    information = type(information) == "table" and information or {}

    printLine("Executor: " .. tostring(information.name or "Unknown"))
    printLine("Version: " .. tostring(information.version or "Unknown"))

    if information.identified then
        printLine("Identification: Confirmed")
    else
        printLine("Identification: Unavailable")
    end
end

function Results.printTest(result, settings)
    result = type(result) == "table" and result or {}
    settings = type(settings) == "table" and settings or {}

    local status = getStatus(result.status)
    local name = tostring(result.name or "Unnamed test")
    local category = result.category

    if category and category ~= "" then
        printLine(string.format("%s %s (%s)", status.symbol, name, tostring(category)))
    else
        printLine(string.format("%s %s", status.symbol, name))
    end

    if settings.printsubtests == true then
        for _, subtest in ipairs(result.subtests or {}) do
            local subtestStatus = getStatus(subtest.status)

            printLine(string.format(
                "  %s %s",
                subtestStatus.symbol,
                tostring(subtest.name or "Unnamed subtest")
            ))

            if settings.printsubtestdetails == true and subtest.detail ~= nil then
                printLine("    ↳ " .. tostring(subtest.detail))
            end
        end
    end

    if settings.printtestdetails == true and result.detail ~= nil then
        printLine("  ↳ " .. tostring(result.detail))
    end
end

function Results.printReport(report)
    report = type(report) == "table" and report or {}

    printLine(SEPARATOR)
    printLine("Benchmark complete")
    printLine("Executor: " .. tostring(report.executor or "Unknown"))
    printLine("Duration: " .. tostring(report.duration or "0.00s"))

    printLine(string.format(
        "Tests: %s | Passed: %s | Failed: %s | Unknown: %s | Skipped: %s",
        formatNumber(report.total),
        formatNumber(report.passed),
        formatNumber(report.notPassed),
        formatNumber(report.unknown),
        formatNumber(report.skipped)
    ))

    printLine("Score: " .. string.format("%.2f%%", tonumber(report.score) or 0))

    local categories = report.categories

    if type(categories) == "table" then
        local names = {}

        for name in pairs(categories) do
            names[#names + 1] = name
        end

        table.sort(names)

        if #names > 0 then
            printLine(SEPARATOR)
            printLine("Category scores")

            for _, name in ipairs(names) do
                local category = categories[name]

                if type(category) == "table" then
                    printLine(string.format(
                        "%s: %s/%s passed (%.2f%%)",
                        tostring(name),
                        formatNumber(category.passed),
                        formatNumber(category.total),
                        tonumber(category.score) or 0
                    ))
                end
            end
        end
    end

    local totals = report.subtestTotals

    if type(totals) == "table" and (tonumber(totals.total) or 0) > 0 then
        printLine(SEPARATOR)

        printLine(string.format(
            "Subtests: %s | Passed: %s | Failed: %s | Unknown: %s | Skipped: %s",
            formatNumber(totals.total),
            formatNumber(totals.passed),
            formatNumber(totals.notPassed),
            formatNumber(totals.unknown),
            formatNumber(totals.skipped)
        ))
    end

    printLine(SEPARATOR)
end

function Results.printError(message)
    printLine("ERROR: " .. tostring(message))
end

function Results.printWarning(message)
    printLine("WARNING: " .. tostring(message))
end

return Results
