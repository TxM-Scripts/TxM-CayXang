-- server.lua
QBCore = exports['qb-core']:GetCoreObject()

-- Thanh toán trước khi bơm
QBCore.Functions.CreateCallback("origen_fuel:server:hasMoney", function(source, cb, price)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player or type(price) ~= 'number' or price <= 0 then cb(false) return end

    -- ưu tiên tiền mặt
    if Player.Functions.RemoveMoney('cash', price) then
        cb(true)
        return
    end

    -- nếu không đủ tiền mặt → dùng bank
    if Player.Functions.RemoveMoney('bank', price) then
        cb(true)
        return
    end

    cb(false)
end)

-- Ví dụ mua can xăng (nếu bạn dùng items)
RegisterNetEvent('origen_fuel:server:buyJerrycan', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local price = Config.JerrycanPrice or 500
    if Player.Functions.RemoveMoney('cash', price) or Player.Functions.RemoveMoney('bank', price) then
        if Player.Functions.AddItem('weapon_petrolcan', 1) then
            TriggerClientEvent('QBCore:Notify', src, 'Đã mua can xăng', 'success')
        else
            -- hoàn tiền nếu add item fail
            Player.Functions.AddMoney('cash', price)
            TriggerClientEvent('QBCore:Notify', src, 'Túi đồ đầy!', 'error')
        end
    else
        TriggerClientEvent('QBCore:Notify', src, 'Không đủ tiền', 'error')
    end
end)
