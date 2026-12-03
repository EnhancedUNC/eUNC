local Util = eUNCUtil

return {
    Run = function()
        return Util.run("setreadonly", function()
            local setreadonly = Util.getGlobal("setreadonly")
            local isreadonly = Util.getGlobal("isreadonly")

            if not Util.isCallable(setreadonly) then
                return Util.unknown("API unavailable: setreadonly")
            end
            if not Util.isCallable(isreadonly) then
                return Util.unknown("Cannot verify setreadonly: isreadonly unavailable")
            end

            local fixture = {}
            local okBefore, before = pcall(isreadonly, fixture)
            if not okBefore or type(before) ~= "boolean" then
                return Util.unknown("Could not determine fixture's initial readonly state")
            end

            local desired = not before
            local changed, changeError = pcall(setreadonly, fixture, desired)
            if not changed then
                return Util.fail("setreadonly raised: " .. tostring(changeError))
            end

            local checked, after = pcall(isreadonly, fixture)

            -- Restore the fixture even if verification fails.
            pcall(setreadonly, fixture, before)

            if not checked or type(after) ~= "boolean" then
                return Util.unknown("Could not verify readonly state after setreadonly")
            end

            return Util.expect(after == desired,
                "Readonly state did not change to the requested value")
        end)
    end
}
