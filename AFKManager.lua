--[[
    [系統名稱]：AFK 狀態管理器
    [功能描述]：透過 RemoteEvent 接收客戶端信號，即時切換玩家頭頂的「暫離」標籤狀態。
]]

local AFKStatus = {} -- 存儲所有玩家目前的 AFK 狀態
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- 確保 RemoteEvent 存在，若不存在則動態建立
local AFKEvent = ReplicatedStorage:FindFirstChild("AFK") or Instance.new("RemoteEvent")
AFKEvent.Name = "AFK"
AFKEvent.Parent = ReplicatedStorage

-- 更新頭頂標籤 UI 的函式
local function updateAFK(player, enable)
    -- 安全獲取玩家頭部的 UI 元件 (需預先放置於 Character 中)
    local character = player.Character
    if not character then return end
    
    local head = character:WaitForChild("Head")
    local tag = head:FindFirstChild("AFKTag")
    
    if tag then
        local mainFrame = tag:WaitForChild("Frame")
        local textLabel = mainFrame:WaitForChild("AFKTagT")

        if enable then
            -- 啟用暫離狀態：顯示標籤並更改文字透明度
            mainFrame.Visible = true
            textLabel.Text = "~掛機中~"
            textLabel.TextTransparency = 0
            textLabel.Visible = true
        else
            -- 恢復狀態：隱藏標籤
            mainFrame.Visible = false
            textLabel.TextTransparency = 1
        end
    end
end

-- 監聽來自客戶端的狀態切換請求
AFKEvent.OnServerEvent:Connect(function(player, enable)
    AFKStatus[player] = enable -- 更新伺服器端的狀態紀錄
    updateAFK(player, enable)
end)
