QBCore = exports['qb-core']:GetCoreObject()

local lasttimeupdated = GetGameTimer()
local nozzle, nozzlePump
local fuelingReady, isFueling, nozzleInHand = false, false, false
local fuelingVehicle, lastAmount, lastFinalCost = nil, 0, 0

--------------------------------------
-- FUEL CORE
--------------------------------------
function GetFuel(vehicle)
    return DecorExistOn(vehicle, Config.FuelDecor) and DecorGetFloat(vehicle, Config.FuelDecor) or 0.0
end

function SetFuel(vehicle, fuel)
    if type(fuel) == 'number' and fuel >= 0 and fuel <= 100 then
        SetVehicleFuelLevel(vehicle, fuel + 0.0)
        DecorSetFloat(vehicle, Config.FuelDecor, GetVehicleFuelLevel(vehicle))
    end
    -- sync garage mods mỗi 5 phút
    if GetGameTimer() - lasttimeupdated > 300000 and GetPedInVehicleSeat(vehicle, -1) == PlayerPedId() then
        lasttimeupdated = GetGameTimer()
        TriggerServerEvent('origen_garages:server:UpdateMods', json.encode(QBCore.Functions.GetVehicleProperties(vehicle)), GetVehicleNumberPlateText(vehicle))
    end
end

-- giảm resmon: mỗi 5s mới tick
CreateThread(function()
    DecorRegister(Config.FuelDecor, 1)
    while true do
        Wait(5000)
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) then
            local veh = GetVehiclePedIsIn(ped, false)
            if GetPedInVehicleSeat(veh, -1) == ped then
                if not DecorExistOn(veh, Config.FuelDecor) then
                    SetFuel(veh, math.random(200, 800) / 10)
                end
                if IsVehicleEngineOn(veh) then
                    local rpm = Round(GetVehicleCurrentRpm(veh), 1)
                    local usage = Config.FuelUsage[rpm] or 1.0
                    local classMult = Config.Classes[GetVehicleClass(veh)] or 1.0
                    SetFuel(veh, GetFuel(veh) - usage * classMult / 10)
                end
            end
        end
    end
end)

function Round(num, numDecimalPlaces)
    local mult = 10^(numDecimalPlaces or 0)
    return math.floor(num * mult + 0.5) / mult
end

--------------------------------------
-- NOZZLE FLOW
--------------------------------------
function GrabNozzle(pumpObj)
    local ped = PlayerPedId()
    nozzlePump = pumpObj
    nozzle = CreateObject(`prop_cs_fuel_nozle`, 0, 0, 0, true, true, true)
    AttachEntityToEntity(nozzle, ped, GetPedBoneIndex(ped, 0x49D9), 0.11, 0.02, 0.02, -80.0, -90.0, 15.0, true, true, false, true, 1, true)
    nozzleInHand = true

    -- bật UI nhập số lượng
    SetNuiFocus(true, true)
    SendNUIMessage({action = 'onPanel', fuel = 0})
end

RegisterNUICallback("close", function()
    SetNuiFocus(false, false)
    SendNUIMessage({action = 'offPanel'})
end)

RegisterNUICallback("getPrice", function(data, cb)
    local fuelToAdd = 2
    if not data.amount or data.amount == "" then
        lastAmount, lastFinalCost = 0, 0
        cb(0)
        return
    end
    local cost = fuelToAdd / 1.5 * Config.CostMultiplier
    local finalCost = data.amount * cost
    lastFinalCost = math.floor(finalCost) + 1
    lastAmount = tonumber(data.amount)
    cb(lastFinalCost)
end)

RegisterNUICallback("acceptBuy", function(data, cb)
    if lastFinalCost > 0 and lastAmount > 0 then
        QBCore.Functions.TriggerCallback('origen_fuel:server:hasMoney', function(result)
            if result then
                cb('ok')
                fuelingReady = true -- đã sẵn sàng để bơm
                SetNuiFocus(false, false)
                QBCore.Functions.Notify("Mang vòi ra xe để bơm", "success")
            else
                QBCore.Functions.Notify("Không đủ tiền", "error")
                DropNozzle()
            end
        end, lastFinalCost)
    end
end)

-- gần xe -> nhấn E để bơm
CreateThread(function()
    while true do
        Wait(0)
        if fuelingReady and nozzleInHand then
            local ped = PlayerPedId()
            local veh = GetClosestVehicle(GetEntityCoords(ped), 3.0, 0, 71)
            if veh ~= 0 and veh ~= nil then
                local vehCoords = GetEntityCoords(veh)
                DrawText3D(vehCoords.x, vehCoords.y, vehCoords.z+0.5, "[E] Bơm xăng")
                if IsControlJustReleased(0, 38) then
                    AttachNozzleToVehicle(veh)
                end
            end
        end
    end
end)

function AttachNozzleToVehicle(vehicle)
    local ped = PlayerPedId()
    DetachEntity(nozzle, true, true)
    AttachEntityToEntity(nozzle, vehicle, GetEntityBoneIndexByName(vehicle, "petrolcap"), 0.0, 0.0, 0.1, 0, 0, 0, true, true, false, true, 1, true)
    fuelingVehicle = vehicle
    isFueling = true
    nozzleInHand = false
    StartFuelFlow()
end

function StartFuelFlow()
    CreateThread(function()
        local added = 0
        while isFueling and added < lastAmount do
            Wait(1500) -- mỗi tick 1.5s
            if not fuelingVehicle or not DoesEntityExist(fuelingVehicle) then break end
            local currentFuel = GetFuel(fuelingVehicle)
            if currentFuel >= 100 then
                QBCore.Functions.Notify("Bình đầy!", "success")
                DetachNozzleFromVehicle()
                break
            end
            SetFuel(fuelingVehicle, currentFuel + 1.0)
            added = added + 1

            local coords = GetEntityCoords(fuelingVehicle)
            DrawText3D(coords.x, coords.y, coords.z+0.6, "[E] Gỡ vòi - "..added.."L")

            if IsControlJustReleased(0, 38) then
                DetachNozzleFromVehicle()
            end
        end
    end)
end

function DetachNozzleFromVehicle()
    DetachEntity(nozzle, true, true)
    isFueling = false
    fuelingReady = false
    fuelingVehicle = nil
    nozzleInHand = true
    QBCore.Functions.Notify("Quay lại trụ để trả vòi", "info")
end

-- Trả lại vòi ở trụ
CreateThread(function()
    while true do
        Wait(0)
        if nozzleInHand and nozzlePump then
            local pumpCoords = GetEntityCoords(nozzlePump)
            if #(GetEntityCoords(PlayerPedId()) - pumpCoords) < 2.0 then
                DrawText3D(pumpCoords.x, pumpCoords.y, pumpCoords.z+1.0, "[E] Trả vòi bơm")
                if IsControlJustReleased(0, 38) then
                    DropNozzle()
                end
            end
        end
    end
end)

function DropNozzle()
    if nozzle then DeleteEntity(nozzle) end
    nozzle, nozzlePump = nil, nil
    nozzleInHand, fuelingReady, isFueling = false, false, false
    fuelingVehicle = nil
    SendNUIMessage({action = 'offPanel'})
end

--------------------------------------
-- DRAW 3D TEXT
--------------------------------------
function DrawText3D(x, y, z, text)
    SetDrawOrigin(x, y, z, 0)
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(0.0, 0.0)
    local factor = (string.len(text)) / 370
    DrawRect(0.0, 0.0+0.0125, 0.017+ factor, 0.03, 0, 0, 0, 75)
    ClearDrawOrigin()
end

--------------------------------------
-- OX_TARGET OPTIONS
--------------------------------------
CreateThread(function()
    exports.ox_target:addModel(Config.PumpModels, {
        {
            name = 'origen_fuel_nozzle',
            icon = 'fas fa-gas-pump',
            label = 'Đổ xăng',
            onSelect = function(data)
                GrabNozzle(data.entity)
            end
        },
        {
            name = 'origen_fuel_jerry',
            icon = 'fas fa-gas-pump',
            label = 'Mua can xăng',
            onSelect = function(data)
                TriggerServerEvent('origen_fuel:server:buyJerrycan')
            end
        }
    })
end)

function CreateBlip(coords)
    local blip = AddBlipForCoord(coords)
    SetBlipSprite(blip, 361) -- icon trạm xăng
    SetBlipScale(blip, 0.5)
    SetBlipColour(blip, 1)
    SetBlipDisplay(blip, 4)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Cửa Hàng Xăng Dầu")
    EndTextCommandSetBlipName(blip)
    return blip
end

if Config.ShowNearestGasStationOnly then
	Citizen.CreateThread(function()
		local currentGasBlip = 0
		while true do
			local coords = GetEntityCoords(PlayerPedId())
			local closest = 1000
			local closestCoords
			for _, gasStationCoords in pairs(Config.GasStations) do
				local dstcheck = #(coords - gasStationCoords)

				if dstcheck < closest then
					closest = dstcheck
					closestCoords = gasStationCoords
				end
			end
			if DoesBlipExist(currentGasBlip) then
				RemoveBlip(currentGasBlip)
			end
			currentGasBlip = CreateBlip(closestCoords)
			Citizen.Wait(10000)
		end
	end)
elseif Config.ShowAllGasStations then
	Citizen.CreateThread(function()
		for _, gasStationCoords in pairs(Config.GasStations) do
			CreateBlip(gasStationCoords)
		end
	end)
end