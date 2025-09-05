local event = require('event')
local component = require('component')
local computer = component.computer
local Commands = {}

local function onKeyboard(eventName, keyboardAddress, charNum, codeNum, playerName)
    -- Exit if 'q' was pressed
    if charNum == 113 then
        print('===== !!! ===== !!! ===== !!! =====')
        Commands.exit = true
        computer.beep(1000, 1)
        return false -- Unregister this event listener
    end
end

function Commands.initialize()
    Commands.exit = false
    event.listen("key_up", onKeyboard)
end

return Commands
