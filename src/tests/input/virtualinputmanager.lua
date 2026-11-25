local Util = require(script.Parent.Parent._util)

return Util.run("VirtualInputManager", function()
    local gameObject = game

    if gameObject == nil then
        return Util.unknown("game object unavailable")
    end

    local ok, service = pcall(function()
        return gameObject:GetService("VirtualInputManager")
    end)

    if not ok then
        return Util.unknown(
            "VirtualInputManager service unavailable: " .. tostring(service)
        )
    end

    if service == nil then
        return Util.fail("VirtualInputManager returned nil")
    end

    local expectedMethods = {
        "SendMouseButtonEvent",
        "SendMouseMoveEvent",
        "SendMouseWheelEvent",
        "SendKeyEvent",
    }

    local available = 0
    local missing = {}

    for _, method in ipairs(expectedMethods) do
        local methodOk, methodValue = pcall(function()
            return service[method]
        end)

        if methodOk and type(methodValue) == "function" then
            available = available + 1
        else
            missing[#missing + 1] = method
        end
    end

    if available == 0 then
        return Util.fail("No expected VirtualInputManager methods found")
    end

    if #missing > 0 then
        return Util.fail(
            "Missing methods: " .. table.concat(missing, ", ")
        )
    end

    return Util.expect(
        true,
        "VirtualInputManager service and expected methods verified"
    )
end)
