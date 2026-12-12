local function run(me, aux)
    local sides = require('sides')
    local degasser = aux[1]['multimachine.purificationunitdegasser'] --update based on name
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
        if entry.fluid and entry.fluid.size < 10000 then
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
        elseif not entry.fluid or not entry.fluid.size > 0 then
            print('    ' .. entry.name .. ' is not present in the ME network')
            viability = false
        end
    end

    if not viability then
        return false
    end

    if degasser.hasWork() then
        gasTransferQuantity = {
            10000,
            7500,
            5000,
            2500
        }
        degasser.setWorkAllowed(false)
        local generalTransposer
        local superconductorTransposer
        local signal
        for k,t in pairs(aux[2]) do
            --update based on geometry
        end
        for k,r in pairs(aux[3]) do
            --update based on geometry
            signal = r.getInput()
        end
        
        if signal & 0 == 0 then
            print('    Overload')
            --generalTransposer.transferFluid(6)
            return true
        elseif signal >> 3 == 1 then
            print('    Settlement')
            return true
        end

        if signal >> 2 == 1 then
            print('    Extraction')
            --generalTransposer.transferFluid(5)
        elseif signal >> 1 == 1 then
            print('    Deionization')
            --superconductorTransposer.transferFluid()
        else
            print('    Sparging')
            local transferFLuid = signal & 6
            --generalTransposer.transferFluid(transferFluid, gasTransferQuantity[transferFluid])
        end        
    else
        degasser.setWorkAllowed(true)
        return true
    end

    return true
end
return run