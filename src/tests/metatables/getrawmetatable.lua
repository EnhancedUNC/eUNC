local Util = eUNCUtil

return {
    Run = function()
        return Util.run("getrawmetatable", function()
            local fn = Util.getGlobal("getrawmetatable")
            if not Util.isCallable(fn) then
                return Util.unknown("API unavailable: getrawmetatable")
            end

            local fixture = setmetatable({}, {})
            local ok, result = pcall(fn, fixture)
            if not ok then
                return Util.fail("API raised with a table fixture: " .. tostring(result))
            end

            return Util.expect(type(result) == "table",
                "Expected a metatable table; received " .. type(result))
        end)
    end
}
