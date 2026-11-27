local Util = eUNCUtil

return {
    Run = function()
        return Util.run("isreadonly", function()
            local fn = Util.getGlobal("isreadonly")
            if not Util.isCallable(fn) then
                return Util.unknown("API unavailable: isreadonly")
            end

            local fixture = {}
            local ok, result = pcall(fn, fixture)
            if not ok then
                return Util.fail("API raised with a table fixture: " .. tostring(result))
            end

            return Util.expect(type(result) == "boolean",
                "Expected a boolean result; received " .. type(result))
        end)
    end
}
