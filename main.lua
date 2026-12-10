local function run(tier)
    local component = require('component')
    local mainnet = component.me_interface
    local subnet = component.me_controller
    local machines = {}
    local transposers = {}
    local redstones = {}
    local threshold = 10 ^ 6
    local controller

    --Auxiliaries Collection - no looping required
    for address, c in component.list() do
        if c == 'gt_machine' then
            local m = component.proxy(address)
            local name = m.getName()
            if name == 'multimachine.purifcationplant' then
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

    --Water Collection - no looping required
    local fluids = subnet.getFluidsInNetwork()
    local waters = {}
    local lines = {}
    local unknownWater
    for i = 1, tier do
        lines[i] = require('Tier' .. i)
        if i < #fluids then
            local f = fluids[i]
            local waterNumber = tonumber(string.sub(f.label, -2, -2))
            if waterNumber then
                waters[waterNumber] = f
                --print(f.label)
            end
        else
            unknownWater = { amount = 0, label = 'Unknown Water (Grade ' .. i .. ')' }
        end
    end
    if not unknownWater then
        table.insert(waters, unknownWater)
    end

    
    local startTime = os.time()
    local timer = 120
    while true do
        local currentTime = os.time()
        if os.difftime(currentTime, startTime) > timer then
            --Machine Disable
            for name, m in pairs(machines) do
                m.setWorkAllowed(false)
            end

            --Water Line
            for i, w in ipairs(waters) do
                local amount = w.amount
                print(w.label .. ' level: ' .. amount .. ' mB')
                if amount < threshold and lines[i](mainnet, auxiliaries) then
                    --controller.setWorkAllowed(true)
                    print('Running Step ' .. i)
                    break
                else
                    print('Checking for other available steps')
                end
            end
            print('All steps completed\nWaiting ' .. timer .. ' seconds until the next check')
            startTime = currentTime
        else
            os.sleep(10)
        end
    end
end

return run
