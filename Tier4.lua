local function run(me, aux)
    local phadjustment = aux[1]['multimachine.purificationunitphadjustment']
    local fluids = me.getFluidsInNetwork({label = 'Hydrochloric Acid'})
    local HCl
    for k,f in pairs(fluids) do
        if f.label == 'Hydrochloric Acid' then
            HCl = f
        end
    end
    local NaOH = me.getItemsInNetwork({label = 'Sodium Hydroxide Dust'})[1]
    
    
    if HCl.size < 10000 or NaOH.size < 100 then
        local cpu = me.getCpus()
        local HClCraft = me.getCraftables({label = 'Hydrochloric Acid'})
        local isHClCrafting = false
        local NaOHCraft = me.getCraftables({label = 'Sodium Hydroxide Dust'})
        local isNaOHCrafting = false

        for i, c in ipairs(cpu) do
            local craftingOutput = c.cpu.finalOutput().label
            if craftingOutput == HClCraft.label then
                isHClCrafting = true
            elseif craftingOutput == NaOH.label then
                isNaOHCrafting = true
            end
        end

        if isHClCrafting or (HCl.size < 10000 and HClCraft.request(1000).isComputing()) then
            print('Hydrochloric Acid is crafting')
        else
            print('Failed to craft hydrochloric acid')
        end
        if isNaOHCrafting or (NaOH.size < 100 and NaOHCraft.request(1000).isComputing()) then
            print('Sodium Hydroxide is crafting')
        else
            print('Failed to craft sodium hydroxide')
        end
    end

    if HCl.size > 0 and NaOH.size > 0 then
        phadjustment.setWorkAllowed(true)
        return true
    else
        print('Not enough chemical present')
        return false
    end
end
return run