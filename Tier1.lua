local function run(me, aux)
    local clarifier = aux[1]['multimachine.purificationunitclarifier']
    if clarifier.hasWork() then
        clarifier.setWorkAllowed(false)
        return true
    end

    local carbonMesh = me.getItemsInNetwork({label = 'Activated Carbon Filter Mesh'})[1]

    if carbonMesh.size < 10 then
        local carbonMeshCraft = me.getCraftables({label = 'Activated Carbon Filter Mesh'})[1]
        local cpu = me.getCpus()
        local isAlreadyCrafting = false
        for i, c in ipairs(cpu) do
            if c.cpu.finalOutput().label == carbonMeshCraft.label then
                isAlreadyCrafting = true
                break
            end
        end
        if isAlreadyCrafting or not carbonMeshCraft.request(10).hasFailed() then
            print('    Carbon mesh is crafting')
            if carbonMesh.size > 0 then
                clarifier.setWorkAllowed(true)
                return true
            else
                print('    Carbon mesh not available yet')
                return false
            end
        else
            print('    Carbon mesh is not crafting')
            return false
        end
    else
        clarifier.setWorkAllowed(true)
        return true
    end
end

return run