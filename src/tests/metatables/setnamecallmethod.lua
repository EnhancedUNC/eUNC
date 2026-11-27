local Util = eUNCUtil

return {
    Run = function()
        return Util.run("setnamecallmethod", function()
            local fn = Util.getGlobal("setnamecallmethod")
            if not Util.isCallable(fn) then
                return Util.unknown("API unavailable: setnamecallmethod")
            end

            -- This API is meaningful in a __namecall context. Calling it from
            -- an ordinary test thread can produce a false failure.
            return Util.unknown("A safe __namecall fixture is required to verify this API")
        end)
    end
}
