-- Build a compact browse-menu index from the generated JSON data.
--
-- The menu needs labels and links only, not full class/race/talent details.
-- Keeping this separate lets the client render every branch immediately and
-- load the detailed data only when the matching page is opened.

local json = require 'lib.json4lua.json.json'

tip = tip or {}
require 'tip.utils'

local version = arg[1]
local output_dir = (arg[2] or 'html/data/' .. version) .. '/'

local function read_json(filename)
    local file = assert(io.open(output_dir .. filename, 'r'))
    local data = file:read('*a')
    file:close()
    return json.decode(data)
end

local function sort_types(types)
    table.sort(types, function(a, b)
        local an, bn = a.name:upper(), b.name:upper()
        if an ~= bn then return an < bn end
        return a.type < b.type
    end)
end

-- Classes -> subclasses
local classes_nav = {}
local classes = read_json('classes.json')
for _, class_id in ipairs(classes.class_list) do
    local class = classes.classes[class_id]
    local children = {}
    for _, subclass_id in ipairs(class.subclass_list) do
        local subclass = classes.subclasses[subclass_id]
        children[#children + 1] = {
            short_name = subclass.short_name,
            display_name = subclass.display_name,
        }
    end
    classes_nav[#classes_nav + 1] = {
        short_name = class.short_name,
        display_name = class.display_name,
        children = children,
    }
end

-- Races -> subraces
local races_nav = {}
local races = read_json('races.json')
for _, race_id in ipairs(races.race_list) do
    local race = races.races[race_id]
    local children = {}
    for _, subrace_id in ipairs(race.subrace_list) do
        local subrace = races.subraces[subrace_id]
        children[#children + 1] = {
            short_name = subrace.short_name,
            display_name = subrace.display_name,
        }
    end
    races_nav[#races_nav + 1] = {
        short_name = race.short_name,
        display_name = race.display_name,
        children = children,
    }
end

-- Talent categories -> talent types, per mastery.
local talents_nav = {}
for _, filename in ipairs(tip.util.scandir(output_dir)) do
    local mastery_suffix = filename:match('^talents%..+%-([%d%.]+)%.json$')
    if mastery_suffix then
        local mastery = (mastery_suffix == '1') and '1.0' or mastery_suffix
        local categories = talents_nav[mastery] or {}
        talents_nav[mastery] = categories

        for _, talent_type in ipairs(read_json(filename)) do
            local category = talent_type.type:match('^([^/]+)/')
            local types = categories[category] or {}
            categories[category] = types
            types[#types + 1] = {
                type = talent_type.type,
                name = talent_type.name,
            }
        end
    end
end

for _, categories in pairs(talents_nav) do
    for _, types in pairs(categories) do
        sort_types(types)
    end
end

local output = {
    classes = classes_nav,
    races = races_nav,
    talents = talents_nav,
}

local file = assert(io.open(output_dir .. 'browse.json', 'w'))
file:write(json.encode(output, { sort_keys = true }))
file:close()
