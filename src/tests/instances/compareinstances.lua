local Util = eUNCUtil
return {
    Run = function()
        return Util.run("compareinstances", function()
            local fn = Util.getGlobal("compareinstances")
            if type(fn) ~= "function" and not Util.isCallable(fn) then return Util.unknown("API unavailable: compareinstances") end

            local fixture = Util.getGlobal("game")
            if fixture == nil then return Util.unknown("Test fixture unavailable: game") end
            local ok, result = pcall(fn, fixture, fixture)
            if not ok then return Util.fail("API raised: " .. tostring(result)) end
            return Util.expect(type(result) == "boolean", "Expected a boolean comparison result")
        end)
    end
}
