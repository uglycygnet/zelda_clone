--[[
    CS50 2D
    Legend of Zelda

    GAMEOVERSTATE.LUA
    Game over screen state. Displays a game over message and allows the player to
    return to the start state by pressing Enter. Player can also quit the game.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

GameOverState = Class{__includes = BaseState}

--[[
    UPDATE(DT)
    Handles input for returning to the start screen or quitting the game.
]]
function GameOverState:update(dt)
    -- Return to start state when Enter is pressed
    if love.keyboard.wasPressed('enter') or love.keyboard.wasPressed('return') then
        gStateMachine:change('start')
    end

    -- Quit the game when Escape is pressed
    if love.keyboard.wasPressed('escape') then
        love.event.quit()
    end
end

--[[
    RENDER()
    Displays the game over screen with title and instructions.
]]
function GameOverState:render()
    -- Draw title in large Zelda font
    love.graphics.setFont(gFonts['zelda'])
    love.graphics.setColor(175/255, 53/255, 42/255, 1)  -- Zelda red color
    love.graphics.printf('GAME OVER', 0, VIRTUAL_HEIGHT / 2 - 48, VIRTUAL_WIDTH, 'center')
    
    -- Draw instructions in smaller Zelda font
    love.graphics.setFont(gFonts['zelda-small'])
    love.graphics.printf('Press Enter', 0, VIRTUAL_HEIGHT / 2 + 16, VIRTUAL_WIDTH, 'center')
    love.graphics.setColor(1, 1, 1, 1)  -- Reset to white
end