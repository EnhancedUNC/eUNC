local Util = eUNCUtil
return {
    Run = function()
        return Util.run("gethiddenproperty", function()
            local fn = Util.getGlobal("gethiddenproperty")
            if type(fn) ~= "function" and not Util.isCallable(fn) then return Util.unknown("API unavailable: gethiddenproperty") end

            local fixture = Util.getGlobal("game")
            if fixture == nil then return Util.unknown("Test fixture unavailable: game") end
            local ok, result = pcall(fn, fixture, "Name")
            if not ok then return Util.fail("API raised: " .. tostring(result)) end
            return Util.expect(result ~= nil, "API returned a non-nil result")
        end)
    end
}
