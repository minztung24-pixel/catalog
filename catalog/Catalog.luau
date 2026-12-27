local Database = require(script.Parent.Data)
local Catalog = {byId = {}, byToolName = {}, count = 0, databases = Database, categories = {"Fruits", "Permanent", "Fruit Skins", "Premium", "Swords", "Guns", "Skills", "Wardrobe"}}
local function toolName(name, id)
    local previous = Catalog.byToolName[name]
    if previous == nil then Catalog.byToolName[name] = id
    elseif previous ~= id then Catalog.byToolName[name] = false end
end
for _, category in ipairs(Catalog.categories) do
    for _, item in ipairs(Database[category]) do
        if item.id=="460"then item.baseFruitId="1427"end
        assert(not Catalog.byId[item.id], "Duplicate catalog ID")
        Catalog.byId[item.id] = item
        Catalog.count += 1
        if item.idType == "PhysicalMoveset" then
            toolName(item.storageKey .. " Fruit", item.id)
            toolName(item.name .. " Fruit", item.id)
        elseif item.idType == "Moveset" then
            toolName(item.storageKey, item.id); toolName(item.name, item.id)
        end
    end
end
-- Live ItemConfig: North form 1781 -> Dragon moveset 254 -> Permanent 399.
-- Frostbound skin 1780 adorns North moveset 1778; it has no separate Redeemable.
for _,id in ipairs({"1777","1771"})do
    local item=Catalog.byId[id]
    if item then item.permanentId="399";item.fruitForm="North"end
end
if Catalog.byId["1771"]then Catalog.byId["1771"].baseFruitId="1777"end
if Catalog.byId["399"]then Catalog.byId["399"].searchAliases="Permanent Dragon (North) North Dragon Frostbound"end
function Catalog.permanentFor(item)
    if not (item.category=="Fruits"or item.isPhysicalFruit)then return nil end
    if item.permanentId then return Catalog.byId[item.permanentId]end
    local base=item.baseFruitId and Catalog.byId[item.baseFruitId]or item
    if not base then return nil end
    for _,permanent in ipairs(Database.Permanent)do
        if permanent.name=="Permanent "..base.name then return permanent end
    end
    return nil
end
function Catalog.matches(item, query)
    local text = table.concat({item.name, item.id, item.rarity, item.title, item.storageKey, item.skinId or "",item.searchAliases or ""}, " "):lower()
    query = query:match("^%s*(.-)%s*$"):lower()
    return text:find(query, 1, true) ~= nil
end
function Catalog.search(query, category)
    local result = {}
    for _, item in ipairs(Database[category] or {}) do
        if not item.hiddenInCatalog and Catalog.matches(item, query) then table.insert(result, item) end
    end
    return result
end
return Catalog
