-- Trình quản lý giữ Script khi Server Hop / Rejoin
-- Đảm bảo không bị xung đột khi nhiều script cùng muốn giữ lại.

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- Khởi tạo biến toàn cục để lưu trữ tập trung (chỉ chạy 1 lần dù script được load nhiều lần)
if not _G.TeleportQueueManager then
    _G.TeleportQueueManager = {
        -- Tìm hàm queue_on_teleport phù hợp với Executor của bạn
        QueueFunc = queue_on_teleport or 
                    (syn and syn.queue_on_teleport) or 
                    (fluxus and fluxus.queue_on_teleport) or 
                    (KRNL_LOADED and queue_on_teleport),
        Scripts = {}, -- Danh sách các đoạn mã cần chạy ở server mới
        HasHooked = false,
        IsTeleporting = false
    }
end

local Manager = _G.TeleportQueueManager

-- Hàm dùng để thêm script vào hàng đợi
local function AutoExecuteOnTeleport(scriptString)
    if not Manager.QueueFunc then
        warn("[TeleportManager]: Executor của bạn không hỗ trợ queue_on_teleport!")
        return false
    end

    -- Thêm script vào danh sách
    table.insert(Manager.Scripts, scriptString)

    -- Nếu chưa tạo sự kiện lắng nghe Teleport thì tạo ngay
    if not Manager.HasHooked then
        Manager.HasHooked = true

        LocalPlayer.OnTeleport:Connect(function(teleportState)
            -- Ngăn chặn việc gọi nhiều lần khi đang dịch chuyển
            if Manager.IsTeleporting then return end
            Manager.IsTeleporting = true

            -- Gom tất cả các script trong danh sách lại thành một kịch bản duy nhất
            local CombinedScript = ""
            
            for i, code in ipairs(Manager.Scripts) do
                -- Bọc mỗi script trong một task.spawn và pcall để nếu 1 script lỗi, các script khác vẫn chạy bình thường
                CombinedScript = CombinedScript .. string.format([[
                    task.spawn(function()
                        local success, err = pcall(function()
                            %s
                        end)
                        if not success then
                            warn("Lỗi khi load lại script phần %d:", err)
                        end
                    end)
                ]], code, i)
            end

            -- Đưa toàn bộ kịch bản đã gom vào hàng đợi của Executor
            Manager.QueueFunc(CombinedScript)
        end)
    end
    
    print("[TeleportManager]: Đã thêm 1 script vào hàng đợi dịch chuyển.")
    return true
end

-- ================================================================= --
-- CÁCH SỬ DỤNG (VÍ DỤ KẾT HỢP NHIỀU SCRIPT CÙNG LÚC)
-- ================================================================= --

-- Ví dụ 1: Bạn muốn giữ lại Infinite Yield
local IY_Script = [[
    loadstring(game:HttpGet('https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source'))()
]]
AutoExecuteOnTeleport(IY_Script)

-- Ví dụ 2: Bạn muốn giữ lại thêm một script Auto Farm nào đó mà không làm mất IY
local AutoFarm_Script = [[
    -- Code load auto farm của bạn ở đây
    print("Auto Farm đã tự động load lại ở server mới!")
]]
AutoExecuteOnTeleport(AutoFarm_Script)

-- Ví dụ 3: Giữ thêm một script ESP (nhìn xuyên tường)
local ESP_Script = [[
    -- Code ESP
    print("ESP đã tự động kích hoạt!")
]]
AutoExecuteOnTeleport(ESP_Script)

-- Chạy thử các script ở server hiện tại (nếu cần)
-- loadstring(IY_Script)()
-- loadstring(AutoFarm_Script)()