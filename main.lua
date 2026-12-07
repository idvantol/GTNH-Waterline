local line = {
    require('Tier 1'),
    require('Tier 2'),
    require('Tier 3'),
    require('Tier 4'),
    require('Tier 5'),
    require('Tier 6'),
    require('Tier 7'),
    require('Tier 8')
}

local component = require("component")
local mainnet = component.me_interface
local subnet = component.me_controller
local machines = {}
local transposers = {}
local redstones = {}
local threshold = 10^6
local controller

--Machine Collection - no looping required
for address, c in component.list() do
    if c == 'gt_machine' then
        local m = component.proxy(address)
        local name = m.getName()
        if name == 'multimachine.purifcationplant' then
            controller = m
        elseif string.find(name, 'multimachine') ~= nil then
            machines[name] = m
        end
    elseif c == 'transposer' then
        local t = component.proxy(address)
        table.insert(transposers, t)
    elseif c == 'redstone' then
        local r = component.proxy(address)
        table.insert(redstones, r)
    end

end

--Water Collection
local fluids = subnet.getFluidsInNetwork()
local waters = {}
for k, f in pairs(fluids) do
    if string.find(f.label, 'Water (', 10, true) then
        table.insert(waters, f)
        print('Added ' .. f.label .. ' to the water list')
    end
end
local function compID(a, b)
    return a.id < b.id
end
table.sort(waters, compID)

--Machine Disable  
for name, m in pairs(machines) do
    m.setWorkAllowed(false)
end

--Water Line
for i, w in ipairs(waters) do
    local amount = w.amount
    print(w.label .. ' level: ' .. amount .. ' mB')
    local auxiliaries = {machines, transposers, redstones}
    if amount < threshold and line[i](mainnet, auxiliaries) then
        --controller.setWorkAllowed(true)
        print('Running Step ' .. i)
        break
    else
        print('Checking for other available steps')
    end
end