local function run(me, aux)
    local sides = require('sides')
    local degasifier = aux[1]['multimachine.purificationunitdegasifier']
    local viability = true
    local fluids = {
        { label = 'Helium', name = 'helium' },
        { label = 'Neon', name = 'neon' },
        { label = 'Krypton', name = 'krypton' },
        { label = 'Xenon', name = 'xenon' },
        { label = 'Molten Superconductor Base UHV', name = 'molten.longasssuperconductornameforuhvwire' },
        { label = 'Molten Neutronium', name = 'molten.neutronium' },
        { label = 'Super Coolant', name = 'supercoolant' }
    }

    for i, f in ipairs(fluids) do
        print('    ' .. f.label .. ' level check')
        f.fluid = me.getFluidInNetwork(f.name)
        if f.fluid.size < 10000 and me.getCraftables({label = f.label}) then
            print('    Attempting to craft ' .. f.label)
            local cpu = me.getCpus()
            local fluidCraft = me.getCraftables({label = f.label})[1]
            local isFluidCrafting = false

            if fluidCraft then
                for j, c in ipairs(cpu) do
                    local output = c.cpu.finalOutput()
                    if output and output.label == fluidCraft.label then
                        isFluidCrafting = true
                        break
                    end
                end

                local isRequestComputing = false
                if not isFluidCrafting then
                    isRequestComputing = fluidCraft.request(10000).isComputing()
                end

                if isFluidCrafting or isRequestComputing then
                    print('    ' .. f.label .. ' is crafting')
                else
                    print('    Failed to craft ' .. f.label)
                end
            else
                print('    ' .. f.label .. ' is not craftable')
            end
        end
        if f.fluid.size == 0 then
            print('    ' .. f.label .. ' is not present in the ME network')
            viability = false
        end
    end

    if not viability then
        return false
    end

    if degasifier.hasWork() then
        local gasTransferQuantity = {
            10000, --Helium
            7500, --Neon
            5000, --Krypton
            2500 --Xenon
        }
        degasifier.setWorkAllowed(false)
        local generalTransposer
        local superconductorTransposer
        local signal
        for k,t in pairs(aux[2]) do
            local fluid = t.getFluidInTank(sides.down)
            if fluid and fluid[1] and fluid[1].label == 'Helium' then
                generalTransposer = t
                --print('generalTransposer: ' .. generalTransposer.address)
            elseif fluid and fluid[1] and fluid[1].label == 'Molten Superconductor Base UHV' then
                superconductorTransposer = t
                --print('superconductorTransposer: ' .. superconductorTransposer.address)
            end
        end
        for k,r in pairs(aux[3]) do
            if r.getInput(sides.down) > 0 then
                signal = r.getInput(sides.up)
            end
        end
        
        if signal == 0 then
            print('    Overload')
            generalTransposer.transferFluid(sides.down, sides.up, 10000, 5)
            return true
        elseif signal >> 3 == 1 then
            print('    Settlement')
            return true
        end

        if signal & 4 == 4 then
            print('    Extraction')
            generalTransposer.transferFluid(sides.down, sides.up, 4608, 4)
        end
        if signal & 2 == 2 then
            print('    Deionization')
            superconductorTransposer.transferFluid(sides.down, sides.up, 1440)
        end
        if signal & 1 == 1 then
            print('    Sparging')
            local transferFluid = (signal & 6) >> 1
            print('transferFluid: ' .. transferFluid)
            generalTransposer.transferFluid(sides.down, sides.up, gasTransferQuantity[transferFluid + 1], transferFluid)
        end
        return true
    else
        degasifier.setWorkAllowed(true)
        return true
    end

    return true
end
return run