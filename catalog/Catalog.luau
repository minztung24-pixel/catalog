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
local iconProviders
function Catalog.iconFor(item)
    if item.category~="Skills"then return item end
    if not iconProviders then
        local ok,value=pcall(function()return {config=require(game.ReplicatedStorage.ItemConfig),images=require(game.ReplicatedStorage.Modules.Asset.ImageUtil),sheets=require(game.ReplicatedStorage.Spritesheets)}end)
        if ok then iconProviders=value end
    end
    if iconProviders then
        local ok,result=pcall(function()
            local native=iconProviders.config.tryGet(tonumber(item.id))
            local sprite=native and native.Display and native.Display.Sprite
            if not sprite then sprite=iconProviders.images.getImageFromItemId(tonumber(item.id))end
            if not sprite then sprite=iconProviders.sheets.MAP[item.storageKey]end
            if type(sprite)~="table"then return end
            sprite=sprite.Icon or sprite.Sprite or sprite
            if type(sprite.Image)~="string"or sprite.Image==""or sprite.Image:find("Block@",1,true)then return end
            local row=table.clone(item);row.icon=sprite.Image
            row.iconRectOffset=typeof(sprite.ImageRectOffset)=="Vector2"and {sprite.ImageRectOffset.X,sprite.ImageRectOffset.Y}or {0,0}
            row.iconRectSize=typeof(sprite.ImageRectSize)=="Vector2"and {sprite.ImageRectSize.X,sprite.ImageRectSize.Y}or {0,0}
            return row
        end)
        if ok and result then return result end
    end
    return item
end
return Catalog
