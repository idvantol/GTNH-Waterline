local function run(me, aux)
    local ozonation = aux[1]['multimachine.purificationunitozonation']
    ozonation.setWorkAllowed(true)
    return true
end

return run