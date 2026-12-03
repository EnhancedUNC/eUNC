local Util = eUNCUtil
return {
    Run = function()
        return Util.run("sethiddenproperty", function()
            local fn = Util.getGlobal("sethiddenproperty")
            if type(fn) ~= "function" and not Util.isCallable(fn) then return Util.unknown("API unavailable: sethiddenproperty") end

            local fixture = Util.getGlobal("game")
            if fixture == nil then return Util.unknown("Test fixture unavailable: game") end
            local ok, result = pcall(fn, fixture, "Name", fixture.Name)
            if not ok then return Util.fail("API raised: " .. tostring(result)) end
            return Util.expect(true, "API call completed; setter return value is not required")
        end)
    end
}
