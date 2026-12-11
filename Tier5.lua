local function run(me, aux)
    local sides = require('sides')
    local plasmaheater = aux[1]['multimachine.purificationunitplasmaheater']
    local plasma = me.getFluidsInNetwork({label = 'Helium Plasma'})[1]
    local coolant = me.getFluidsInNetwork({label = 'Super Coolant'})[1]

    -- Helium Plasma check
    if plasma and plasma.size < 10000 then
        local cpu = me.getCpus()
        local plasmaCraft = me.getCraftables({label = 'Helium Plasma'})[1]
        local isPlasmaCrafting = false

        for i, c in ipairs(cpu) do
            local craftingOutput = c.cpu.finalOutput().label
            if craftingOutput == plasmaCraft.label then
                isPlasmaCrafting = true
                break
            end
        end

        if isPlasmaCrafting or (plasma.size < 10000 and plasmaCraft.request(1000).isComputing()) then
            print('Helium Plasma is crafting')
        else
            print('Failed to craft Helium Plasma')
        end
    end

    -- Coolant check
    if coolant and coolant.size < 10000 then
        local cpu = me.getCpus()
        local coolantCraft = me.getCraftables({label = 'Super Coolant'})[1]
        local isCoolantCrafting = false

        for i, c in ipairs(cpu) do
            local craftingOutput = c.cpu.finalOutput().label
            if craftingOutput == coolantCraft.label then
                isCoolantCrafting = true
                break
            end
        end

        if isCoolantCrafting or (coolant.size < 10000 and coolantCraft.request(1000).isComputing()) then
            print('Super Coolant is crafting')
        else
            print('Failed to craft Super Coolant')
        end
    end

    if coolant.size > 0 and plasma.size > 0 then
        if plasmaheater.hasWork() then
            plasmaheater.setWorkAllowed(false)
            local plasmaTransposer
            local coolantTransposer
            for k,t in pairs(aux[2]) do
                local fluid = t.getFluidInTank(sides.down)
                if fluid and fluid[1] then
                    local fluidLabel = fluid[1].label
                    if fluidLabel == 'Helium Plasma' then
                        plasmaTransposer = t
                    elseif fluidLabel == 'Super Coolant' then
                        coolantTransposer = t
                    end
                end
            end

            plasmaTransposer.transferFluid(sides.up, sides.down, 10^6)
            coolantTransposer.transferFluid(sides.up, sides.down, 10^6)
            for i = 1,3 do
                plasmaTransposer.transferFluid(sides.down, sides.up, 100)
                if debug then
                    print('Heating cycle ' .. i)
                end
                os.sleep(11)
                coolantTransposer.transferFluid(sides.down, sides.up, 2000)
                if debug then
                    print('Cooling cycle ' .. i)
                end
                os.sleep(22)
            end
        else
            plasmaheater.setWorkAllowed(true)
            return true
        end
    end
end
return run