local Util = eUNCUtil

return {
    Run = function()
        return Util.run("getrenderproperty", function()
            local getRenderProperty = Util.getGlobal("getrenderproperty")
            local drawing = Util.getGlobal("Drawing")

            if not Util.isCallable(getRenderProperty) then
                return Util.unknown("API unavailable: getrenderproperty")
            end
            if drawing == nil or not Util.isCallable(drawing.new) then
                return Util.unknown("Drawing.new is unavailable for a valid render-object fixture")
            end

            local created, object = pcall(drawing.new, "Square")
            if not created or object == nil then
                return Util.unknown("Could not create a Drawing Square fixture")
            end

            local ok, value = pcall(getRenderProperty, object, "Visible")

            local remove = object.Remove or object.remove
            if Util.isCallable(remove) then
                pcall(remove, object)
            end

            if not ok then
                return Util.fail("API raised with a Drawing object: " .. tostring(value))
            end

            return Util.expect(type(value) == "boolean",
                "Expected Visible to return a boolean; received " .. type(value))
        end)
    end
}
