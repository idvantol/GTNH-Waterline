local function run(me, aux)
    local sides = require('sides')
    local flocculator = aux[1]['multimachine.purificationunitflocculator']
    if flocculator.hasWork() then
        flocculator.setWorkAllowed(false)
        return true
    end
    local polyAlCl
    for k,t in pairs(aux[2]) do
        local fluid = t.getFluidInTank(sides.north)
        if fluid and fluid[1] and fluid[1].label == 'Polyaluminium Chloride' then
            polyAlCl = t
            break
        end
    end

    if not polyAlCl then
        print('    Polyaluminium Chloride not found on the north side of any transposer')
        return false
    end

    -- Remove any existing pAlCl from the input hatch
    polyAlCl.transferFluid(sides.south, sides.north, 1024000)

    if polyAlCl.getTankLevel(sides.north) >= 10^6 then
        polyAlCl.transferFluid(sides.north, sides.south, 10^6)
        flocculator.setWorkAllowed(true)
        return true
    else
        print('    Polyaluminium Chloride is replenishing')
        return false
    end
end

return run