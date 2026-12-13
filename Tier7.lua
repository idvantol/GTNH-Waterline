local function run(me, aux)
    local sides = require('sides')
    local degasifier = aux[1]['multimachine.purificationunitdegasifier']
    local helium = me.getFluidsInNetwork({label = 'Helium'})[1]
    local neon = me.getFluidsInNetwork({label = 'Neon'})[1]
    local krypton = me.getFluidsInNetwork({label = 'Krypton'})[1]
    local xenon = me.getFluidsInNetwork({label = 'Xenon'})[1]
    local superconductor = me.getFluidsInNetwork({label = 'Molten Superconductor Base UHV'})[1]
    local neutronium = me.getFluidsInNetwork({label = 'Molten Neutronium'})[1]
    local coolant = me.getFluidsInNetwork({label = 'Super Coolant'})[1]
    local viability = true

    local fluids = {
        { name = 'Helium', fluid = helium },
        { name = 'Neon', fluid = neon },
        { name = 'Krypton', fluid = krypton },
        { name = 'Xenon', fluid = xenon },
        { name = 'Molten Superconductor Base UHV', fluid = superconductor },
        { name = 'Molten Neutronium', fluid = neutronium },
        { name = 'Super Coolant', fluid = coolant }
    }

    for i, entry in ipairs(fluids) do
        print('    ' .. entry.name .. ' level check')
        if entry.fluid and entry.fluid.size < 10000 then
            print('    Attempting to craft ' .. entry.name)
            local cpu = me.getCpus()
            local fluidCraft = me.getCraftables({label = entry.name})[1]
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
                    isRequestComputing = fluidCraft.request(1000).isComputing()
                end

                if isFluidCrafting or isRequestComputing then
                    print('    ' .. entry.name .. ' is crafting')
                else
                    print('    Failed to craft ' .. entry.name)
                end
            else
                print('    ' .. entry.name .. ' is not craftable')
            end
        end
        if not entry.fluid or entry.fluid.size == 0 then
            print('    ' .. entry.name .. ' is not present in the ME network')
            viability = false
        end
    end

    if not viability then
        return false
    end

    if degasifier.hasWork() then
        local gasTransferQuantity = {
            10000,
            7500,
            5000,
            2500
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