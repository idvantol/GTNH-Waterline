local function run(tier, threshold, debug)
    local component = require('component')
    local computer = require('computer')
    local mainnet = component.me_interface
    local subnet = component.me_controller
    local machines = {}
    local transposers = {}
    local redstones = {}
    local controller
    local energyTier = {1, 1, 2, 2, 3, 3, 4, 5}

    -- Auxiliaries Collection - no looping required
    for address, c in component.list() do
        if c == 'gt_machine' then
            local m = component.proxy(address)
            local name = m.getName()
            if debug then
                print(name, m.address)
            end
            if name == 'multimachine.purificationplant' then
                controller = m
            elseif string.find(name, 'multimachine') ~= nil then
                machines[name] = m
            end
        elseif c == 'transposer' then
            local t = component.proxy(address)
            table.insert(transposers, t)
        elseif c == 'redstone' then
            local r = component.proxy(address)
            table.insert(redstones, r)
        end
    end
    local auxiliaries = { machines, transposers, redstones }

    local startTime = computer.uptime()
    local timer = 120
    local firstRun = true
    while true do
        local currentTime = computer.uptime()
        if debug or currentTime - startTime > timer or firstRun then
            firstRun = false
            -- Water Collection
            local fluids = subnet.getFluidsInNetwork()
            local waters = {}
            local lines = {}
            local unknownWater
            for i = 1, tier do
                lines[i] = require('Tier' .. i)
                    --print('Tier' .. i, lines[i])
                if i <= #fluids then
                    local f = fluids[i]
                    --print(f.label)
                    local waterNumber = tonumber(string.sub(f.label, -2, -2))
                    if waterNumber then
                        waters[waterNumber] = f
                    end
                else
                    unknownWater = { amount = 0, label = 'Unknown Water (Grade ' .. i .. ')' }
                end
            end
            if not unknownWater then
                table.insert(waters, unknownWater)
            end

            -- Machine Disable
            controller.setWorkAllowed(false)
            for name, m in pairs(machines) do
                m.setWorkAllowed(false)
            end

            if debug then
                controller.setWorkAllowed(lines[tier](mainnet, auxiliaries))
                print('Manually running Step ' .. tier)
                os.sleep(1)
                controller.setWorkAllowed(false)
                lines[tier](mainnet, auxiliaries)
                return true
            end
            -- Water Line
            local isRunning = false
            for i, w in ipairs(waters) do
                if controller.hasWork() then
                    controller.setWorkAllowed(false)
                    isRunning = true
                    break
                end
                local amount = w.amount
                print(w.label .. ' level: ' .. amount .. ' mB')
                if amount < threshold * 4^(energyTier[tier] - energyTier[i]) and lines[i](mainnet, auxiliaries) then
                    controller.setWorkAllowed(true)
                    print('Running Step ' .. i)
                    os.sleep(1)
                    controller.setWorkAllowed(false)
                    lines[i](mainnet, auxiliaries) --Management programs as applicable
                    isRunning = true
                    break
                else
                    print('Checking for other available steps')
                end
            end
            if not isRunning then
                print('No makeup required\nChecking again in 5 minutes')
                os.sleep(300)
            end
            startTime = currentTime
        else
            os.sleep(10)
        end
    end
end

return run
