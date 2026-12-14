-- ============================================================
--  The Alters - Flashlight No Drain
--  Keeps the flashlight battery from draining.
--  Requires UE4SS (tested on v4.0.0).
-- ============================================================

local CLASS_QUERY = "P9ExplorationConfig"
local PROP        = "FlashlightEnergyCostPerSecond"
local VALUE       = 0.0
local RECHECK_MS  = 10000

local function L(msg)
    print("[NoDrain] " .. tostring(msg) .. "\n")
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

-- Class lookup is expensive (full object scan). Cache it, but re-validate
-- every entry because blueprint classes are recycled on level transitions.
local classCache, cacheAt = nil, 0

local function findClasses()
    local now = os.time()
    if classCache and (now - cacheAt) < 60 then
        local live = {}
        for _, c in ipairs(classCache) do
            if isAlive(c) then live[#live + 1] = c end
        end
        if #live > 0 then return live end
        classCache = nil
    end

    local classClass = safe(function() return StaticFindObject("/Script/CoreUObject.Class") end)
    if not classClass then return {} end
    local all = safe(function() return FindObjects(0, classClass, nil, nil, false) end) or {}

    local out = {}
    for _, c in pairs(all) do
        local n = safe(function() return c:GetFullName() end)
        if n and string.find(n, CLASS_QUERY, 1, true) then
            table.insert(out, c)
        end
    end

    if #out > 0 then
        classCache, cacheAt = out, now
    end
    return out
end

-- 读档 / 回主菜单期间 Pawn 不存在，此时蓝图类正在被销毁重建。
-- 原版脚本用 worldSettle 静默期避开这个窗口，精简版用更轻的方式：
-- 拿不到 Pawn 就整轮跳过，不碰任何类指针。
local function playerReady()
    local pc = safe(function() return FindFirstOf("PlayerController") end)
    if not pc then return false end
    return safe(function() return pc:K2_GetPawn() end) ~= nil
end

local appliedOnce = false

local function apply()
    if not playerReady() then return 0 end
    local classes = findClasses()
    if #classes == 0 then return 0 end

    local n = 0
    for _, cls in ipairs(classes) do
        local objs = safe(function() return FindObjects(0, cls, nil, nil, true) end)
        for _, o in pairs(objs or {}) do
            if isAlive(o) then
                local ok = safe(function()
                    o:SetPropertyValue(PROP, VALUE)
                    return true
                end)
                if ok then n = n + 1 end
            end
        end
    end

    if n > 0 and not appliedOnce then
        appliedOnce = true
        local cur = safe(function() return FindObjects(0, classes[1], nil, nil, true) end)
        L(string.format("applied %s = %.1f on %d object(s)", PROP, VALUE, n))
    end
    return n
end

L("Flashlight No Drain loaded")

-- Retry on startup: the config object may not exist until the save is loaded.
local tries = 0
LoopAsync(3000, function()
    tries = tries + 1
    apply()
    if tries >= 10 then return true end
    return false
end)

-- Keep re-applying: the config object is recreated after level transitions.
LoopAsync(RECHECK_MS, function()
    apply()
    return false
end)
