local function run(me, aux)
    local sides = require('sides')
    local uvtreatment = aux[1]['multimachine.purificationunituvtreatment']
    if uvtreatment.hasWork() then
        uvtreatment.setWorkAllowed(false)
        local lensTransposer
        local swapSensor
        for k,t in pairs(aux[2]) do
            local stacks = t.getAllStacks(sides.up)
            if stacks and stacks.getAll() then
                lensTransposer = t
                --print(lensTransposer)
                break
            end
        end
        for k,r in pairs(aux[3]) do
            if r.getOutput(sides.up) > 0 then
                swapSensor = r
                break
            end
        end

        local i = 1
        while uvtreatment.hasWork() do
            --print(swapSensor.getInput(sides.down))
            if swapSensor.getInput(sides.down) > 0 then
                lensTransposer.transferItem(sides.down, sides.up)
                os.sleep(0.05)
                print('    Adding lens ' .. i)
                lensTransposer.transferItem(sides.up, sides.down, 1, i)
                if i < 9 then
                    i = i + 1
                else
                    lensTransposer.transferItem(sides.down, sides.up)
                    break
                end
            end
            os.sleep(2)
        end
        return true
    else
        uvtreatment.setWorkAllowed(true)
        return true
    end
    
end
return run