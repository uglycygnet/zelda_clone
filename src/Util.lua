--[[
    CS50 2D
    Legend of Zelda

    UTIL.LUA
    Utility functions for sprite sheet handling and table debugging.
    Provides helper functions used throughout the game for texture management
    and diagnostics.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

--[[
    GENERATEQUADS(ATLAS, TILEWIDTH, TILEHEIGHT)
    Splits a sprite sheet texture into individual quads (sprite frames).
    Given an atlas image and tile dimensions, this function divides the atlas
    evenly into rectangular regions and returns them as LÖVE quads.
    
    Parameters:
        atlas - The texture image to divide
        tilewidth - Width of each sprite in pixels
        tileheight - Height of each sprite in pixels
    
    Returns:
        Table of quads indexed numerically from 1 onward
]]
function GenerateQuads(atlas, tilewidth, tileheight)
    local sheetWidth = atlas:getWidth() / tilewidth
    local sheetHeight = atlas:getHeight() / tileheight

    local sheetCounter = 1
    local spritesheet = {}

    -- Iterate through rows and columns of the sprite sheet
    for y = 0, sheetHeight - 1 do
        for x = 0, sheetWidth - 1 do
            -- Create a quad for this tile position
            spritesheet[sheetCounter] =
                love.graphics.newQuad(x * tilewidth, y * tileheight, tilewidth,
                tileheight, atlas:getDimensions())
            sheetCounter = sheetCounter + 1
        end
    end

    return spritesheet
end

--[[
    PRINT_R(T)
    Recursively prints a table and its contents for debugging purposes.
    Handles nested tables, various data types, and avoids infinite loops.
    Useful for inspecting complex data structures during development.
    
    Source: https://coronalabs.com/blog/2014/09/02/tutorial-printing-table-contents/
]]
function print_r ( t )
    local print_r_cache={}
    local function sub_print_r(t,indent)
        if (print_r_cache[tostring(t)]) then
            print(indent.."*"..tostring(t))
        else
            print_r_cache[tostring(t)]=true
            if (type(t)=="table") then
                for pos,val in pairs(t) do
                    if (type(val)=="table") then
                        print(indent.."["..pos.."] => "..tostring(t).." {")
                        sub_print_r(val,indent..string.rep(" ",string.len(pos)+8))
                        print(indent..string.rep(" ",string.len(pos)+6).."}")
                    elseif (type(val)=="string") then
                        print(indent.."["..pos..'] => "'..val..'"')
                    else
                        print(indent.."["..pos.."] => "..tostring(val))
                    end
                end
            else
                print(indent..tostring(t))
            end
        end
    end
    if (type(t)=="table") then
        print(tostring(t).." {")
        sub_print_r(t,"  ")
        print("}")
    else
        sub_print_r(t,"  ")
    end
    print()
end