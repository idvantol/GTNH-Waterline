local function run(me, aux)
    local ozonation = aux[1]['multimachine.purificationunitozonation']
    if ozonation.hasWork() then
        ozonation.setWorkAllowed(false)
        return true
    end
    
    ozonation.setWorkAllowed(true)
    return true
end

return run