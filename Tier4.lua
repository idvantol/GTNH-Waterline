local function run(me, aux)
    local sides = require('sides')
    local phadjustment = aux[1]['multimachine.purificationunitphadjustment']
    local fluids = me.getFluidsInNetwork({label = 'Hydrochloric Acid'})
    local HCl
    for k,f in pairs(fluids) do
        if f.label == 'Hydrochloric Acid' then
            HCl = f
            break
        end
    end
    local NaOH = me.getItemsInNetwork({label = 'Sodium Hydroxide Dust'})[1]
    
    -- HCl check
    if HCl and HCl.size < 10000 then
        local cpu = me.getCpus()
        local HClCraft = me.getCraftables({label = 'Hydrochloric Acid'})[1]
        local isHClCrafting = false

        for i, c in ipairs(cpu) do
            local craftingOutput = c.cpu.finalOutput().label
            if craftingOutput == HClCraft.label then
                isHClCrafting = true
                break
            end
        end

        if isHClCrafting or (HCl.size < 10000 and HClCraft.request(1000).isComputing()) then
            print('    Hydrochloric Acid is crafting')
        else
            print('    Failed to craft Hydrochloric Acid')
        end
        
    end

    -- NaOH check
    if NaOH and NaOH.size < 100 then
        local cpu = me.getCpus()
        local NaOHCraft = me.getCraftables({label = 'Sodium Hydroxide Dust'})[1]
        local isNaOHCrafting = false

        for i, c in ipairs(cpu) do
            local craftingOutput = c.cpu.finalOutput().label
            if craftingOutput == NaOH.label then
                isNaOHCrafting = true
                break
            end
        end

        if isNaOHCrafting or (NaOH.size < 100 and NaOHCraft.request(1000).isComputing()) then
            print('    Sodium Hydroxide is crafting')
        else
            print('    Failed to craft Sodium Hydroxide')
        end
    end

    if HCl.size > 0 and NaOH.size > 0 then
        --pH adjustment
        local pHSensor
        local HClTransposer
        local NaOHTransposer
        if phadjustment.hasWork() then
            phadjustment.setWorkAllowed(false)
            for k,r in pairs(aux[3]) do
                if r.getInput(sides.east) > 0 or r.getInput(sides.west) > 0 then
                    pHSensor = r
                    break
                end
            end
            for k,t in pairs(aux[2]) do
                local fluid = t.getFluidInTank(sides.east)
                local solid = t.getAllStacks(sides.west)
                if fluid and fluid[1] and fluid[1].label == 'Hydrochloric Acid' then
                    HClTransposer = t
                elseif solid and solid.getAll()[1].label == 'Sodium Hydroxide Dust' then
                    NaOHTransposer = t
                end
            end
        else
            phadjustment.setWorkAllowed(true)
            return true
        end

        while pHSensor and phadjustment.hasWork() do
            local pHLow = pHSensor.getInput(sides.west) > 0
            local pHHigh = pHSensor.getInput(sides.east) > 0
            if debug then
                --print('High', pHHigh, 'Low', pHLow)
            end
            if pHHigh and HClTransposer then
                HClTransposer.transferFluid(sides.east, sides.down, 90)
            elseif pHLow and NaOHTransposer then
                NaOHTransposer.transferItem(sides.west, sides.down, 9)
            else
                print('    pH is balanced')
                return true
            end
            os.sleep(1)
        end
        print('    pH adjustment failed')
        return false
    else
        print('    Not enough chemical present')
        return false
    end
end
return run