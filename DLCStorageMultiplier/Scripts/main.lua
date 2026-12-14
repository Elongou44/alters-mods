-- ============================================================
--  The Alters - DLC Storage Multiplier
--  Raises the capacity of the four DLC storage tanks.
--  Requires UE4SS (tested on v4.0.0) and the DLC.
-- ============================================================
--
--  CHANGE THIS ONE NUMBER TO PICK A MULTIPLIER
--     5  ->  1000 / 1500 / 1000 / 1000
--    10  ->  2000 / 3000 / 2000 / 2000
--    15  ->  3000 / 4500 / 3000 / 3000   (default)
--    20  ->  4000 / 6000 / 4000 / 4000
--
--  Decimals work too (e.g. 2.5). Save the file after editing - the mod
--  reloads itself within a few seconds, no game restart needed.
-- ============================================================

local MULTIPLIER = 15

-- Vanilla capacities. Do not change these - the mod multiplies them.
local TANKS = {
    { cls = "BP_Storage_RapidiumSoda_C", base = 200 },   -- PhasedRapidium Tank
    { cls = "BP_Generator_DLC_C",        base = 300 },   -- Organics Tank
    { cls = "BP_Storage_Proxylium_C",    base = 200 },   -- Proxylium Tank
    { cls = "BP_Storage_MegaFluid_C",    base = 200 },   -- Megafluid Tank
}

local RECHECK_MS = 5000

local function L(msg)
    print("[StorageMul] " .. tostring(msg) .. "\n")
end

local function safe(fn)
    local ok, res = pcall(fn)
    if ok then return res end
    return nil
end

local function isAlive(o)
    if not o then return false end
    local ok, v = pcall(function() return o:IsValid() end)
    if ok then return v == true end
    return true
end

-- 读档 / 回主菜单期间 Pawn 不存在，此时蓝图类正在被销毁重建。
-- 拿不到 Pawn 就整轮跳过，不碰任何类指针。
local function playerReady()
    local pc = safe(function() return FindFirstOf("PlayerController") end)
    if not pc then return false end
    return safe(function() return pc:K2_GetPawn() end) ~= nil
end

-- short name -> UClass
local classMap, mapAt = nil, 0

local function refreshClassMap()
    local classClass = safe(function() return StaticFindObject("/Script/CoreUObject.Class") end)
    if not classClass then return end
    local all = safe(function() return FindObjects(0, classClass, nil, nil, false) end)
    if not all then return end

    local m = {}
    for _, c in pairs(all) do
        local n = safe(function() return c:GetFullName() end) or ""
        local short = string.match(n, "([%w_]+_C)$")
        if short then m[short] = c end
    end
    classMap, mapAt = m, os.time()
end

local function cdoOfClass(cls)
    local cname = safe(function() return cls:GetFullName() end) or ""
    local pkg, short = string.match(cname, "^(.*)%.([^%.]+)$")
    if not pkg then return nil end
    return safe(function() return StaticFindObject(pkg .. ".Default__" .. short) end)
end

local logged = {}

local function targetOf(base)
    local v = base * MULTIPLIER
    return math.floor(v + 0.5)
end

local function apply()
    if not playerReady() then return end
    if not classMap or (os.time() - mapAt) > 30 then
        refreshClassMap()
    end
    if not classMap then return end

    for _, t in ipairs(TANKS) do
        local want = targetOf(t.base)
        local cls = classMap[t.cls]
        if cls and isAlive(cls) then
            local cdo = cdoOfClass(cls)
            if cdo and isAlive(cdo) then
                local cur = safe(function() return cdo.StorageSpace.Decimal end)
                if cur ~= want then
                    local ok = pcall(function() cdo.StorageSpace.Decimal = want end)
                    if ok then
                        L(string.format("%s  %s -> %s", t.cls, tostring(cur), tostring(want)))
                    end
                elseif not logged[t.cls] then
                    logged[t.cls] = true
                    L(string.format("%s  already %s", t.cls, tostring(cur)))
                end
            end
        end
    end
end

L(string.format("DLC Storage Multiplier loaded (x%s)", tostring(MULTIPLIER)))

-- The blueprint class only exists in memory once the DLC content is loaded,
-- so retry for a while at startup and then keep checking after transitions.
local tries = 0
LoopAsync(3000, function()
    tries = tries + 1
    apply()
    if tries >= 10 then return true end
    return false
end)

LoopAsync(RECHECK_MS, function()
    apply()
    return false
end)
