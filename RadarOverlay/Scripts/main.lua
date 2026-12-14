-- ============================================================
--  The Alters - Expedition Radar (data exporter)
--  Reads game state only; writes radar.txt for the overlay window.
--  Requires UE4SS. No other mod required.
-- ============================================================

local function L(msg)
    print("[FL] " .. tostring(msg) .. "\n")
end

local function safe(fn, ...)
    local ok, res = pcall(fn, ...)
    if ok then return res end
    return nil
end

-- 对象存活检查：关卡切换/回主菜单后，缓存里的指针会失效，直接访问会崩溃
local function isAlive(o)
    if not o then return false end
    local ok, v = pcall(function() return o:IsValid() end)
    if ok then return v == true end
    return true
end

local function findAllClasses(name)
    local out = {}
    local classClass = safe(function() return StaticFindObject("/Script/CoreUObject.Class") end)
    if not classClass then return out end
    local classes = safe(function() return FindObjects(0, classClass, nil, nil, false) end)
    if not classes then return out end
    for _, c in pairs(classes) do
        local full = safe(function() return c:GetFullName() end)
        if full and string.find(full, name, 1, true) then
            table.insert(out, c)
        end
    end
    return out
end

-- 类查找缓存：全量遍历 7000+ 个类很贵，同一个查询 60 秒内只做一次
local classCache = {}
local CLASS_CACHE_TTL = 60

local function findClassesCached(key, query)
    local now = os.time()
    local e = classCache[key]
    if e and (now - e.at) < CLASS_CACHE_TTL then
        -- 关卡切换后蓝图类会被回收，缓存里可能是野指针：逐个验活
        local live = {}
        for _, c in ipairs(e.list) do
            if isAlive(c) then live[#live + 1] = c end
        end
        if #live > 0 then return live end
        classCache[key] = nil          -- 全部失效，强制重扫
    end
    local list = findAllClasses(query)
    if #list > 0 then
        classCache[key] = { list = list, at = now }
        return list
    end
    return list
end

-- ===================== 雷达数据导出 =====================
-- 每 0.5 秒把玩家坐标与附近异常坐标写入 radar.txt，供外部叠加层读取。
-- 格式：
--   P px py pz
--   A ax ay
--   A ax ay
-- 只读游戏数据，不修改任何东西。

-- 只用绝对路径：相对路径的 io.open 失败时开销约 10 ms/次，每 tick 都试是纯浪费
-- Resolve the mod folder once. UE4SS normally reports the script's full
-- path; fall back to a CWD-relative path if debug.getinfo is unavailable.
local function getModDir()
    if debug and debug.getinfo then
        local ok, info = pcall(function() return debug.getinfo(1, "S") end)
        if ok and info and type(info.source) == "string"
           and info.source:sub(1, 1) == "@" then
            local path = info.source:sub(2):gsub("\\", "/")
            local parent = path:match("^(.*)/[^/]+/[^/]+$")
            if parent and parent ~= "" then return parent end
        end
    end
    return "ue4ss/Mods/RadarOverlay"
end

local MOD_DIR = getModDir()
local RADAR_PATHS = {
    MOD_DIR .. "/radar.txt",
    "ue4ss/Mods/RadarOverlay/radar.txt",
}

local locApiUsed = nil

local function getLocation(actor)
    local tries = { "K2_GetActorLocation", "GetActorLocation" }
    for _, fn in ipairs(tries) do
        local ok, v = pcall(function() return actor[fn](actor) end)
        if ok and v and v.X then
            locApiUsed = fn
            return v
        end
    end
    return nil
end

-- FindFirstOf("PlayerController") 会遍历全部对象，单次 10~25 ms。
-- 缓存引用、每 8 个 tick（约 1.2 秒）强制重查一次，其余直接用缓存。
local pawnCache, pcCache, pawnTick = nil, nil, 0

local function getPlayerPawn()
    pawnTick = pawnTick + 1
    if pawnCache and pcCache and (pawnTick % 8) ~= 0 then
        local ok, alive = pcall(function() return pawnCache:IsValid() end)
        if ok and alive == true then return pawnCache, pcCache end
    end

    local pc = safe(function() return FindFirstOf("PlayerController") end)
    if not pc then
        pawnCache, pcCache = nil, nil
        return nil, nil
    end
    local pawn = safe(function() return pc:K2_GetPawn() end)
    if not pawn then pawn = safe(function() return pc.Pawn end) end
    if pawn then pawnCache, pcCache = pawn, pc end
    return pawn, pc
end

local rotApiUsed = nil
local lastYaw = nil
local yawLogCount = 0

local function getCameraYaw(pc, pawn)
    if not pc then return nil end

    -- 优先取相机朝向：第三人称下控制器的 ControlRotation 可能不随视角更新
    local pcm = safe(function() return pc:GetPlayerCameraManager() end)
    if not pcm then pcm = safe(function() return pc.PlayerCameraManager end) end
    if pcm then
        local r = safe(function() return pcm:GetCameraRotation() end)
        if r and r.Yaw then rotApiUsed = "CameraManager"; return r.Yaw end
        r = safe(function() return pcm.CameraRotation end)
        if r and r.Yaw then rotApiUsed = "CameraManager.Rotation"; return r.Yaw end
    end

    local r = safe(function() return pc:GetControlRotation() end)
    if r and r.Yaw then rotApiUsed = "GetControlRotation"; return r.Yaw end
    r = safe(function() return pc.ControlRotation end)
    if r and r.Yaw then rotApiUsed = "ControlRotation"; return r.Yaw end

    if pawn then
        r = safe(function() return pawn:K2_GetActorRotation() end)
        if r and r.Yaw then rotApiUsed = "Pawn.K2_GetActorRotation"; return r.Yaw end
    end
    r = safe(function() return pc:K2_GetActorRotation() end)
    if r and r.Yaw then rotApiUsed = "PC.K2_GetActorRotation"; return r.Yaw end
    return nil
end

-- 朝向来源：
--   相机朝向可用 → 直接用它（跟随视角，实测会实时更新）
--   相机接口取不到 → 退回移动方向推算
local yawState = { heading = 0.0, lastPos = nil }
local yawSource = "?"

local function updateYaw(pc, pawn, p, tick)
    local cam = getCameraYaw(pc, pawn)

    if yawState.lastPos then
        local dx = p.X - yawState.lastPos.X
        local dy = p.Y - yawState.lastPos.Y
        if (dx * dx + dy * dy) > 400 then          -- 移动超过 20 单位才更新
            yawState.heading = math.deg(math.atan(dy, dx))
        end
    end
    yawState.lastPos = { X = p.X, Y = p.Y }

    if cam then
        yawSource = "camera"
        return cam
    end
    yawSource = "movement"
    return yawState.heading
end

local anomalyCache = { objs = nil, tick = 0 }
local radarTick = 0
local timeScaleNow = 1.0        -- 当前世界时间膨胀倍率（时间加速模块维护）
local lineBuild = { active = false }   -- 坐标行分帧重建状态
local perfA, perfB = 0, 0
local anomalyLinesCache = ""
local anomalyLinesTick = 0

-- 样本层：DLC 异常样本实体（BP_*_AnomalySample*），约 5 秒刷新一次类列表
local sampleCache = { objs = nil, tick = 0 }
local sampleClasses = nil
local anomalyLinesCount = 0
local loggedApi = false
local anomalyScanLogged = nil
local overlaySpawned = false
local lastPawnName = nil
local worldSettle = 0
-- 这两个缓存也存 UClass，必须在世界切换时一起作废，故提前声明
local capClassMap = nil
local pylonState = nil

-- 排除不是「场上异常实体」的类
local function isRealAnomalyClass(full)
    if string.find(full, "Default__", 1, true) then return false end
    local blacklist = {
        "Detector", "Shield", "Sample", "Area", "Icon", "Effect", "Config",
        -- 实测污染项：AI 控制器、生成点、UI/道具/研究类
        "Controller", "Component", "Manager", "Volume", "Spawner",
        "Trigger", "Movement", "Marker", "Sound", "Mesh",
        "Item", "Unlock", "Technology", "Research", "Achievement",
        "HUD", "Widget", "Significance", "Timer",
    }
    for _, b in ipairs(blacklist) do
        if string.find(full, b, 1, true) then return false end
    end
    return true
end

-- 对象存活检查：关卡切换/实体销毁后，缓存里的指针会失效，直接访问会崩溃
-- 分帧扫描：一次遍历 141 个类、326 个实体会占用主线程 60~100 ms，
-- 在游戏快进（工作加速）时表现为明显卡顿。改为每 tick 只扫 14 个类。
local scanState = { classes = nil, idx = 1, list = {}, raw = {}, scanned = 0, kept = 0, doneTick = 0 }

local function refreshAnomaliesStep()
    if not scanState.classes then
        -- 冷却 25 tick（约 3.8 秒）：给坐标构建留出窗口，
        -- 否则扫描一结束就重启，scanState.classes 几乎总是非 nil，坐标永远不更新
        if (radarTick - scanState.doneTick) < 25 then return end
        local classes = findClassesCached("anom", "Anomaly")
        if #classes == 0 then return end
        scanState.classes = classes
        scanState.idx = 1
        scanState.list = {}
        scanState.raw = {}
        scanState.scanned = 0
        scanState.kept = 0
    end

    local classes = scanState.classes
    local budget = 14
    while scanState.idx <= #classes and budget > 0 do
        local cls = classes[scanState.idx]
        local cname = safe(function() return cls:GetFullName() end) or ""
        if not string.find(cname, "Default__", 1, true) then
            scanState.scanned = scanState.scanned + 1
            local objs = safe(function() return FindObjects(0, cls, nil, nil, true) end)
            for _, o in pairs(objs or {}) do
                if scanState.kept >= 600 then break end
                local oname = safe(function() return o:GetFullName() end) or ""
                if string.find(oname, ":PersistentLevel.", 1, true) then
                    table.insert(scanState.raw, o)
                    if isRealAnomalyClass(oname) then
                        table.insert(scanState.list, o)
                        scanState.kept = scanState.kept + 1
                    end
                end
            end
        end
        scanState.idx = scanState.idx + 1
        budget = budget - 1
    end

    if scanState.idx > #classes then
        anomalyCache.objs = scanState.list
        anomalyCache.raw = scanState.raw

        -- 读档/切图的过渡期会扫到一份残缺的类表，缓存它会让雷达空转 60 秒
        if scanState.kept == 0 and scanState.scanned > 0 then classCache = {} end

        if anomalyScanLogged ~= scanState.scanned .. "/" .. scanState.kept then
            anomalyScanLogged = scanState.scanned .. "/" .. scanState.kept
            L(string.format("异常扫描: 类 %d 个, 场景实体 %d 个", scanState.scanned, scanState.kept))
        end
        scanState.classes = nil
        scanState.doneTick = radarTick
    end
end

-- 样本类只扫一次，之后只枚举实例；关卡切换后类失效则重扫
local function refreshSamples()
    if not sampleClasses then
        local classClass = safe(function() return StaticFindObject("/Script/CoreUObject.Class") end)
        local all = safe(function() return FindObjects(0, classClass, nil, nil, false) end) or {}
        sampleClasses = {}
        for _, c in pairs(all) do
            local n = safe(function() return c:GetFullName() end) or ""
            local isDlcPickable = string.find(n, "Pickable_DLC1", 1, true) ~= nil
            local isAnomalySample = string.find(n, "AnomalySample", 1, true) ~= nil
                and not string.find(n, "SampleAnal", 1, true)
            if not string.find(n, "Default__", 1, true)
                and (isDlcPickable or isAnomalySample) then
                table.insert(sampleClasses, c)
            end
        end
        if #sampleClasses == 0 then
            -- 世界还在加载，类表尚未就绪：不缓存，下一轮重扫
            sampleClasses = nil
            return
        end
        L("样本类: " .. #sampleClasses .. " 个")
    end

    local list = {}
    local stale = false
    for _, c in ipairs(sampleClasses) do
        local cname = safe(function() return c:GetFullName() end)
        if isAlive(c) and cname and cname ~= "" then
            local objs = safe(function() return FindObjects(0, c, nil, nil, true) end) or {}
            for _, o in ipairs(objs) do
                if isAlive(o) then
                    -- 采集物被拾取后不会销毁，只把 bHidden 置 true
                    local hidden = safe(function() return o.bHidden end)
                    if hidden ~= true then table.insert(list, o) end
                end
            end
        else
            stale = true
        end
    end
    if stale then sampleClasses = nil end
    sampleCache.objs = list

end

-- 世界重建（读档 / 切图 / 回主菜单）后，所有缓存的 UClass 与 Actor 指针都会失效。
-- 这里统一作废，并让出若干 tick 等世界稳定，避免在销毁过程中扫描。
local function clearWorldCaches(reason)
    local had = #(anomalyCache.objs or {}) > 0 or sampleClasses ~= nil or capClassMap ~= nil
    anomalyCache.objs = nil
    anomalyCache.raw = nil
    anomalyCache.tick = 0
    classCache = {}
    sampleCache.objs = nil
    sampleCache.tick = 0
    sampleClasses = nil
    capClassMap = nil
    if pylonState then pylonState.cls = nil end
    worldSettle = 20
    if had then L("世界切换: 清空全部缓存（" .. reason .. "）") end
end

local function writeRadar()
    local tWrite = os.clock()
    radarTick = radarTick + 1

    local tA = os.clock()
    local pawn, pc = getPlayerPawn()
    if tA then perfA = (os.clock() - tA) * 1000 end
    if not pawn or not isAlive(pawn) or (pc and not isAlive(pc)) then
        clearWorldCaches("无 Pawn")
        return
    end

    -- 读档/切图后 Pawn 会换成新对象：名字变了说明世界重建
    local pawnName = safe(function() return pawn:GetFullName() end)
    if pawnName and lastPawnName and pawnName ~= lastPawnName then
        clearWorldCaches("Pawn 已更换")
    end
    lastPawnName = pawnName

    -- 世界刚重建时先等一会儿，别在销毁/生成过程中枚举对象
    if worldSettle > 0 then
        worldSettle = worldSettle - 1
        return
    end

    local p = getLocation(pawn)
    if not p then return end

    local tB = os.clock()
    local yaw = updateYaw(pc, pawn, p, radarTick)
    perfB = (os.clock() - tB) * 1000

    -- 朝向变化留痕（最多 20 条），用于判断这个接口是否真的在更新
    if yaw then
        if lastYaw == nil then
            lastYaw = yaw
            if yawLogCount < 20 then
                yawLogCount = yawLogCount + 1
                L(string.format("朝向初值: %.1f （来源 %s/%s）", yaw, yawSource, tostring(rotApiUsed)))
            end
        elseif math.abs(yaw - lastYaw) > 10 then
            if yawLogCount < 20 then
                yawLogCount = yawLogCount + 1
                L(string.format("朝向变化: %.1f -> %.1f （来源 %s/%s）", lastYaw, yaw, yawSource, tostring(rotApiUsed)))
            end
            lastYaw = yaw
        end
    end

    -- 时间加速期间不枚举对象：20 倍速下异常会快速生成/销毁，
    -- 缓存里的指针在两次扫描之间就可能失效，而 pcall 拦不住引擎层访问违规。
    local speedUp = timeScaleNow > 1.5

    -- 异常对象列表每 ~5 秒刷新一次（34 tick），避免每帧全量扫描拖慢帧率
    if not speedUp then
        refreshAnomaliesStep()
    end

    local lines = {}
    if yaw then
        table.insert(lines, string.format("P %.1f %.1f %.1f %.1f", p.X, p.Y, p.Z, yaw))
    else
        table.insert(lines, string.format("P %.1f %.1f %.1f", p.X, p.Y, p.Z))
    end

    -- 异常坐标行缓存：分帧重建（每 tick 最多 70 个对象），
    -- 单次遍历 326 个对象要 40~60 ms，直接做完会让游戏快进时顿一下。
    if not speedUp then
        local due = (anomalyLinesTick == 0) or ((radarTick - anomalyLinesTick) >= 25)
        -- 与分帧扫描互斥：扫描进行中不启动坐标构建，避免互相打断
        if due and not lineBuild.active and scanState.classes == nil then
            lineBuild.active = true
            lineBuild.idx = 1
            lineBuild.buf = {}
            lineBuild.seen = {}
            lineBuild.written = 0
            lineBuild.src = anomalyCache.objs
        end

        if lineBuild.active then
            if lineBuild.src ~= anomalyCache.objs then
                -- 列表已被替换：从头重建，不要放弃（放弃会让缓存永远停在旧值）
                lineBuild.idx = 1
                lineBuild.buf = {}
                lineBuild.seen = {}
                lineBuild.written = 0
                lineBuild.src = anomalyCache.objs
            end
            do
                local objs = anomalyCache.objs or {}
                local budget = 70
                while lineBuild.idx <= #objs and budget > 0 do
                    local o = objs[lineBuild.idx]
                    if isAlive(o) then
                        local op = getLocation(o)
                        if op then
                            -- 跳过局部坐标（地图跨度数万单位，小于 500 的必是未初始化对象）
                            if not (math.abs(op.X) < 500.0 and math.abs(op.Y) < 500.0) then
                                local key = string.format("%d_%d", math.floor(op.X), math.floor(op.Y))
                                if not lineBuild.seen[key] then
                                    lineBuild.seen[key] = true
                                    table.insert(lineBuild.buf, string.format("A %.1f %.1f %.1f", op.X, op.Y, op.Z or 0.0))
                                    lineBuild.written = lineBuild.written + 1
                                end
                            end
                        end
                    end
                    lineBuild.idx = lineBuild.idx + 1
                    budget = budget - 1
                end

                if lineBuild.idx > #objs then
                    -- 样本层（对象数少，一次做完）
                    if not sampleCache.objs or (radarTick - sampleCache.tick) >= 100 then
                        refreshSamples()
                        sampleCache.tick = radarTick
                    end
                    local sampleWritten = 0
                    for _, o in ipairs(sampleCache.objs or {}) do
                        if isAlive(o) then
                            local op = getLocation(o)
                            if op and not (math.abs(op.X) < 500.0 and math.abs(op.Y) < 500.0) then
                                local skey = string.format("s%d_%d", math.floor(op.X), math.floor(op.Y))
                                if not lineBuild.seen[skey] then
                                    lineBuild.seen[skey] = true
                                    table.insert(lineBuild.buf, string.format("S %.1f %.1f %.1f", op.X, op.Y, op.Z or 0.0))
                                    sampleWritten = sampleWritten + 1
                                end
                            end
                        end
                    end
                    sampleCache.count = sampleWritten

                    anomalyLinesCache = table.concat(lineBuild.buf, "\n")
                    anomalyLinesCount = lineBuild.written
                    anomalyLinesTick = radarTick
                    lineBuild.active = false
                end
            end
        end
    end

    local written = anomalyLinesCount
    if anomalyLinesCache ~= "" then
        table.insert(lines, anomalyLinesCache)
    end

    local msTotal = (os.clock() - tWrite) * 1000
    if msTotal > 25 then
        L(string.format("性能: 雷达写入 %.0f ms（异常 %d）| pawn %.1f | yaw %.1f | 处理 %.1f",
            msTotal, #(anomalyCache.objs or {}), perfA or -1, perfB or -1,
            msTotal - (perfA or 0) - (perfB or 0)))
    end

    local payload = table.concat(lines, "\n") .. "\n"
    for _, path in ipairs(RADAR_PATHS) do
        local ok, f = pcall(function() return io.open(path, "w") end)
        if ok and f then
            f:write(payload)
            f:close()
            if not loggedApi and locApiUsed then
                loggedApi = true
                L(string.format("雷达已开始输出 | 坐标接口=%s | 朝向接口=%s | 异常对象=%d | 有效点位=%d",
                    tostring(locApiUsed), tostring(rotApiUsed), #(anomalyCache.objs or {}), written))
            end
            spawnOverlay()
            return
        end
    end
end

-- 游戏内直接拉起叠加层（只一次；叠加层自身在数据过期后退出）
function spawnOverlay()
    if overlaySpawned then return end
    overlaySpawned = true

    local exe = MOD_DIR .. "/RadarOverlay.exe"
    -- Pass the exact data path to the exe so both sides agree even when
    -- the game's working directory differs from the mod folder.
    local dataPath = MOD_DIR .. "/radar.txt"
    local cmd = 'start "" "' .. exe .. '" "' .. dataPath .. '"'
    local ok, err = pcall(function() return os.execute(cmd) end)
    if ok then
        L("Radar overlay launched")
    else
        L("Radar overlay launch failed -> " .. tostring(err))
    end
end

LoopAsync(150, function()
    local ok, err = pcall(writeRadar)
    if not ok then L("雷达写入失败: " .. tostring(err)) end
    return false
end)

LoopAsync(20000, function()
    if not loggedApi then
        L("雷达诊断: 20 秒内未取得玩家坐标（可能仍在主菜单）")
    end
    return true
end)
