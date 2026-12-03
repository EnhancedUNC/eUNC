 
local Runner = {}

local VALID_STATUSES = {
    pass = true,
    not_passed = true,
    unknown = true,
    skipped = true
}

local function classify(value)
    if value == true then
        return "pass"
    elseif value == false then
        return "not_passed"
    end

    return "unknown"
end

local function normalizeResult(value, detail)
    if type(value) == "table" then
        local status = value.status or "unknown"
        return {
            status = VALID_STATUSES[status] and status or "unknown",
            detail = value.detail or detail
        }
    end

    return {
        status = classify(value),
        detail = detail
    }
end

local function executeSubtest(subtest)
    local started = os.clock()

    local result = {
        name = subtest.name or "Unnamed subtest",
        status = "unknown",
        duration = 0,
        detail = nil
    }

    if type(subtest.run) ~= "function" then
        result.detail = "Missing Run function"
        return result
    end

    local ok, value, detail = pcall(subtest.run)

    result.duration = os.clock() - started

    if not ok then
        result.detail = tostring(value)
        return result
    end

    local normalized = normalizeResult(value, detail)

    result.status = normalized.status
    result.detail = normalized.detail

    return result
end

local function classifySubtests(subtests)
    local passed = 0
    local notPassed = 0
    local unknown = 0
    local skipped = 0

    for _, subtest in ipairs(subtests) do
        if subtest.status == "pass" then
            passed += 1
        elseif subtest.status == "not_passed" then
            notPassed += 1
        elseif subtest.status == "skipped" then
            skipped += 1
        else
            unknown += 1
        end
    end

    local status
    if #subtests == 0 then
        status = "unknown"
    elseif notPassed > 0 then
        status = "not_passed"
    elseif unknown > 0 then
        status = "unknown"
    elseif passed == 0 and skipped > 0 then
        status = "skipped"
    else
        status = "pass"
    end

    return status, passed, notPassed, unknown, skipped
end

local function executeTest(testCase)
    local started = os.clock()
    local result = {
        name = testCase.name or "Unnamed test",
        category = testCase.category or "uncategorized",
        status = "unknown",
        duration = 0,
        detail = nil,
        subtests = {},
        subtestTotals = {
            total = 0,
            passed = 0,
            notPassed = 0,
            unknown = 0,
            skipped = 0
        }
    }

    if type(testCase.run) ~= "function" then
        result.detail = "Missing Run function"
        return result
    end

    local ok, value, detail = pcall(testCase.run)

    if not ok then
        result.detail = tostring(value)
        result.duration = os.clock() - started
        return result
    end

    if type(value) == "table" and type(value.subtests) == "table" then
        for _, subtest in ipairs(value.subtests) do
            result.subtests[#result.subtests + 1] =
                executeSubtest(subtest)
        end

        local status, passed, notPassed, unknown, skipped =
            classifySubtests(result.subtests)

        result.status = status
        result.subtestTotals = {
            total = #result.subtests,
            passed = passed,
            notPassed = notPassed,
            unknown = unknown,
            skipped = skipped
        }

        result.detail = value.detail or detail
    else
        local normalized = normalizeResult(value, detail)
        result.status = normalized.status
        result.detail = normalized.detail
    end

    result.duration = os.clock() - started

    return result
end

-- Re-check inconclusive standard tests up to two additional times.
-- A final status is accepted only when at least two of the three attempts agree.
local function executeTestWithRetries(testCase)
    local attempts = {}
    local totalDuration = 0

    local first = executeTest(testCase)
    attempts[#attempts + 1] = first
    totalDuration += first.duration or 0

    if first.status ~= "unknown" then
        return first
    end

    for _ = 1, 2 do
        local retry = executeTest(testCase)
        attempts[#attempts + 1] = retry
        totalDuration += retry.duration or 0
    end

    local counts = {
        pass = 0,
        not_passed = 0,
        unknown = 0,
        skipped = 0
    }

    for _, attempt in ipairs(attempts) do
        counts[attempt.status] = (counts[attempt.status] or 0) + 1
    end

    local finalStatus = "unknown"
    for status, count in pairs(counts) do
        if count >= 2 then
            finalStatus = status
            break
        end
    end

    local finalResult = attempts[#attempts]
    for index = #attempts, 1, -1 do
        if attempts[index].status == finalStatus then
            finalResult = attempts[index]
            break
        end
    end

    finalResult.status = finalStatus
    finalResult.duration = totalDuration
    finalResult.retryAttempts = 2

    if finalStatus == "unknown" then
        finalResult.detail = "Still inconclusive after 2 re-checks"
    end

    return finalResult
end

local function calculateCategoryScores(results)
    local categories = {}

    for _, result in ipairs(results) do
        local category = result.category

        if not categories[category] then
            categories[category] = {
                total = 0,
                passed = 0,
                notPassed = 0,
                unknown = 0,
                skipped = 0,
                score = 0
            }
        end

        local data = categories[category]

        data.total += 1

        if result.status == "pass" then
            data.passed += 1
        elseif result.status == "not_passed" then
            data.notPassed += 1
        elseif result.status == "skipped" then
            data.skipped += 1
        else
            data.unknown += 1
        end
    end

    for _, data in pairs(categories) do
        data.score = data.total > 0
            and (data.passed / data.total) * 100
            or 0
    end

    return categories
end

function Runner.run(tests, settings)
    settings = settings or {}

    local started = os.clock()

    local report = {
        total = 0,
        passed = 0,
        notPassed = 0,
        unknown = 0,
        skipped = 0,
        score = 0,
        duration = 0,
        results = {},
        categories = {},
        subtestTotals = {
            total = 0,
            passed = 0,
            notPassed = 0,
            unknown = 0,
            skipped = 0
        }
    }

    local function recordResult(result)
        -- Results are appended as soon as each test finishes. This keeps
        -- report.results in completion order rather than manifest order.
        report.results[#report.results + 1] = result
        report.total += 1

        if result.status == "pass" then
            report.passed += 1
        elseif result.status == "not_passed" then
            report.notPassed += 1
        elseif result.status == "skipped" then
            report.skipped += 1
        else
            report.unknown += 1
        end

        for key, amount in pairs(result.subtestTotals) do
            report.subtestTotals[key] += amount
        end

        if settings.printtesttimetaken == true then
            print(string.format(
                "⏱️ %s: %.4fs",
                result.name,
                result.duration
            ))
        end

        if type(settings.onResult) == "function" then
            pcall(settings.onResult, result, report)
        end
    end

    local totalTests = #tests
    local scheduler = task
    local canRunConcurrent = scheduler
        and type(scheduler.spawn) == "function"
        and type(scheduler.wait) == "function"

    if not canRunConcurrent then
        -- Compatibility fallback for environments without Roblox task scheduling.
        for _, testCase in ipairs(tests) do
            recordResult(executeTestWithRetries(testCase))
        end
    else
        local maxConcurrent = math.min(6, totalTests)
        local active = 0
        local completed = 0
        local reporting = false
        local delay = tonumber(settings.delaybetweentests) or 0

        if delay ~= delay then
            delay = 0
        end

        delay = math.clamp(delay, 0, 5)

        for index, testCase in ipairs(tests) do
            while active >= maxConcurrent do
                scheduler.wait()
            end

            active += 1

            scheduler.spawn(function()
                local ok, result = pcall(executeTestWithRetries, testCase)

                if not ok then
                    result = {
                        name = testCase.name or "Unnamed test",
                        category = testCase.category or "uncategorized",
                        status = "unknown",
                        duration = 0,
                        detail = tostring(result),
                        subtests = {},
                        subtestTotals = {
                            total = 0,
                            passed = 0,
                            notPassed = 0,
                            unknown = 0,
                            skipped = 0
                        }
                    }
                end

                -- Serialize result callbacks and leave enough time for the
                -- in-game Developer Console to render each line separately.
                -- The first completed result prints immediately; every next
                -- result waits for the previous line's display interval.
                while reporting do
                    scheduler.wait()
                end

                reporting = true
                recordResult(result)

                if settings.printindividualresults ~= false then
                    -- Default pacing for individual result output.
                    scheduler.wait(0.5)
                end

                reporting = false
                active -= 1
                completed += 1
            end)

            -- This setting spaces out test starts. Completed results are
            -- independently serialized above so they remain readable.
            if delay > 0 and index < totalTests then
                scheduler.wait(delay)
            end
        end

        while completed < totalTests do
            scheduler.wait()
        end
    end

    report.duration = os.clock() - started

    report.score = report.total > 0
        and (report.passed / report.total) * 100
        or 0

    report.categories = calculateCategoryScores(report.results)

    return report
end

return Runner
