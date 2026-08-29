--[[
    CS50 2D
    Legend of Zelda

    STARTSTATE.LUA
    Title/menu screen state. Displays the game title and waits for the player to
    press Enter to start the game. Player can also quit from this screen.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

StartState = Class{__includes = BaseState}

--[[
    UPDATE(DT)
    Handles input on the start screen: quit or begin the game.
]]
function StartState:update(dt)
    -- Quit the game when Escape is pressed
    if love.keyboard.wasPressed('escape') then
        love.event.quit()
    end

    -- Start the game when Enter is pressed
    if love.keyboard.wasPressed('enter') or love.keyboard.wasPressed('return') then
        gStateMachine:change('play')
    end
end

--[[
    RENDER()
    Draws the start screen with background image and game title.
]]
function StartState:render()
    -- Draw scaled background image
    love.graphics.draw(gTextures['background'], 0, 0, 0, 
        VIRTUAL_WIDTH / gTextures['background']:getWidth(),
        VIRTUAL_HEIGHT / gTextures['background']:getHeight())

    -- Alternative font options (commented out):
    -- love.graphics.setFont(gFonts['gothic-medium'])
    -- love.graphics.printf('Legend of', 0, VIRTUAL_HEIGHT / 2 - 32, VIRTUAL_WIDTH, 'center')
    -- love.graphics.setFont(gFonts['gothic-large'])
    -- love.graphics.printf('50', 0, VIRTUAL_HEIGHT / 2 - 16, VIRTUAL_WIDTH, 'center')

    -- Draw game title in Zelda font with shadow effect
    love.graphics.setFont(gFonts['zelda'])
    
    -- Shadow text in dark color offset by 2 pixels
    love.graphics.setColor(34/255, 34/255, 34/255, 1)
    love.graphics.printf('Legend of 50', 2, VIRTUAL_HEIGHT / 2 - 30, VIRTUAL_WIDTH, 'center')

    -- Main title text in Zelda red
    love.graphics.setColor(175/255, 53/255, 42/255, 1)
    love.graphics.printf('Legend of 50', 0, VIRTUAL_HEIGHT / 2 - 32, VIRTUAL_WIDTH, 'center')

    -- Draw instructions in white
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(gFonts['zelda-small'])
    love.graphics.printf('Press Enter', 0, VIRTUAL_HEIGHT / 2 + 64, VIRTUAL_WIDTH, 'center')
end