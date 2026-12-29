-- Size of each demon (%). Kept in each save. 100% is not stored.
local save = infinifusion.save
local percents = {}                 -- { [demon id as a text] = % }

local sizes = {}

function sizes.load()               -- when a save was loaded
    percents = {}
    for id, percent in pairs(save.get("percents") or {}) do
        if type(percent) == "number" then percents[tostring(id)] = math.max(10, math.min(500, percent)) end
    end
end

function sizes.get(id) return percents[tostring(id)] or 100 end

function sizes.set(id, percent)
    percents[tostring(id)] = percent ~= 100 and percent or nil
    save.set("percents", next(percents) and percents or nil)
end

return sizes
