local function run(me, aux)
    local flocculator = aux[1]['multimachine.purificationunitflocculator']
    local polyAlCl
    for k,a in pairs(aux[2]) do
        if type(a) == 'transposer' and a.getFluidInTank(sides.north)[1].label == 'Polyaluminium Chloride' then
            polyAlCl = a
        end
    end

    --Remove any existing pAlCl from the input hatch
    polyAlCl.transferFluid(sides.south, sides.north, 1024000)

    if polyAlCl.getTankLevel(sides.north) >= 10^6 then
        polyAlCl.transferFluid(sides.north, sides.south, 10^6)
        flocculator.setWorkAllowed(true)
        return true
    else
        print('Polyaluminium Chloride is replenishing')
        return false
    end
end

return run