local Util = eUNCUtil
return {
    Run = function()
        return Util.run("getdescendants", function()
            local fn = Util.getGlobal("getdescendants")
            if type(fn) ~= "function" and not Util.isCallable(fn) then return Util.unknown("API unavailable: getdescendants") end

            local fixture = Util.getGlobal("game")
            if fixture == nil then return Util.unknown("Test fixture unavailable: game") end
            local ok, result = pcall(fn, fixture)
            if not ok then return Util.fail("API raised: " .. tostring(result)) end
            return Util.expect(type(result) == "table", "Expected a table result; received " .. type(result))
        end)
    end
}
