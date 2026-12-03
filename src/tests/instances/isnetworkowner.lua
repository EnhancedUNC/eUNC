local Util = eUNCUtil
return {
    Run = function()
        return Util.run("isnetworkowner", function()
            local fn = Util.getGlobal("isnetworkowner")
            if type(fn) ~= "function" and not Util.isCallable(fn) then return Util.unknown("API unavailable: isnetworkowner") end

            local fixture = Util.getGlobal("workspace")
            if fixture == nil then return Util.unknown("Test fixture unavailable: workspace") end
            local ok, result = pcall(fn, fixture)
            if not ok then return Util.fail("API raised: " .. tostring(result)) end
            return Util.expect(result ~= nil, "API returned a non-nil result")
        end)
    end
}
