--[[
    CS50 2D
    Legend of Zelda

    DEPENDENCIES.LUA
    Central file for loading all required libraries, modules, and assets.
    This file requires all game classes before main.lua runs, ensuring everything
    is initialized in the correct order. It also creates global tables for textures,
    frames (sprite quads), fonts, and sounds that are used throughout the game.
]]

-- =============================================================================
-- LIBRARY REQUIRES (Third-party and custom utility libraries)
-- =============================================================================

-- Object-oriented programming library for creating classes and inheritance
Class = require 'lib.class'

-- Event/messaging system for dispatching and listening to game events
Event = require 'lib.knife.event'

-- Virtual resolution scaling library for handling window resizing
push = require 'lib.push'

-- Timer library for managing tweens and delayed functions
Timer = require 'lib.knife.timer'

-- =============================================================================
-- CORE GAME CLASS REQUIRES (Must be loaded in dependency order)
-- =============================================================================

require 'src.Animation'           -- Animation system for sprite animations
require 'src.constants'           -- Game-wide constant values (screen size, speeds, tile IDs)
require 'src.Entity'              -- Base class for all moving entities (player, enemies)
require 'src.entity_defs'         -- Definitions for all entity types (animations, speeds)
require 'src.GameObject'          -- Static/interactive game objects (switches, pots, etc.)
require 'src.game_objects'        -- Definitions for game objects
require 'src.Hitbox'              -- Simple collision detection boxes for weapons
require 'src.Player'              -- Player character class
require 'src.StateMachine'        -- State machine for managing game states
require 'src.Util'                -- Utility functions (quad generation, table printing)

-- =============================================================================
-- WORLD SYSTEM REQUIRES (Dungeon, rooms, doors)
-- =============================================================================

require 'src.world.Doorway'       -- Doorway class for room transitions
require 'src.world.Dungeon'       -- Dungeon manager for all rooms and transitions
require 'src.DungeonMaker'        -- Procedural dungeon generation
require 'src.world.Room'          -- Individual room class with tiles, entities, objects

-- =============================================================================
-- STATE CLASS REQUIRES (Game state machine states)
-- =============================================================================

-- Base state class that all states inherit from
require 'src.states.BaseState'

-- Entity AI states
require 'src.states.entity.EntityIdleState'      -- AI idle state (waiting with random movement)
require 'src.states.entity.EntityWalkState'      -- AI walk state (movement and collision)

-- Player-specific states (extend entity states with player input)
require 'src.states.entity.player.PlayerIdleState'       -- Player standing still, checks for input
require 'src.states.entity.player.PlayerSwingSwordState' -- Player attacking with sword
require 'src.states.entity.player.PlayerWalkState'       -- Player movement with direction input

-- Game-level states
require 'src.states.game.GameOverState'  -- Game over screen
require 'src.states.game.PlayState'      -- Main gameplay state
require 'src.states.game.StartState'     -- Title/start menu screen

-- =============================================================================
-- GLOBAL TEXTURE TABLE (Sprite images)
-- =============================================================================
gTextures = {
    ['tiles'] = love.graphics.newImage('graphics/tilesheet.png'),                   -- Tileset for room backgrounds
    ['background'] = love.graphics.newImage('graphics/background.png'),             -- Start screen background
    ['character-walk'] = love.graphics.newImage('graphics/character_walk.png'),     -- Player walking sprite sheet
    ['character-swing-sword'] = love.graphics.newImage('graphics/character_swing_sword.png'), -- Player sword attack sprite sheet
    ['hearts'] = love.graphics.newImage('graphics/hearts.png'),                     -- Health display icons
    ['switches'] = love.graphics.newImage('graphics/switches.png'),                 -- Switch/button sprites
    ['entities'] = love.graphics.newImage('graphics/entities.png')                  -- Enemy sprite sheet
}

-- =============================================================================
-- GLOBAL FRAMES TABLE (Sprite quads for animation frames)
-- =============================================================================
-- Each texture is subdivided into quads by the GenerateQuads function.
-- These quads reference specific areas of each texture for rendering.
gFrames = {
    ['tiles'] = GenerateQuads(gTextures['tiles'], 16, 16),                         -- 16x16 tiles
    ['character-walk'] = GenerateQuads(gTextures['character-walk'], 16, 32),       -- 16x32 player walking
    ['character-swing-sword'] = GenerateQuads(gTextures['character-swing-sword'], 32, 32), -- 32x32 player sword
    ['entities'] = GenerateQuads(gTextures['entities'], 16, 16),                   -- 16x16 enemies
    ['hearts'] = GenerateQuads(gTextures['hearts'], 16, 16),                       -- 16x16 heart icons
    ['switches'] = GenerateQuads(gTextures['switches'], 16, 18)                    -- 16x18 switches
}

-- =============================================================================
-- GLOBAL FONT TABLE (Text rendering fonts)
-- =============================================================================
gFonts = {
    ['small'] = love.graphics.newFont('fonts/font.ttf', 8),              -- Small font for debug/UI
    ['medium'] = love.graphics.newFont('fonts/font.ttf', 16),            -- Medium font for text
    ['large'] = love.graphics.newFont('fonts/font.ttf', 32),             -- Large font for text
    ['gothic-medium'] = love.graphics.newFont('fonts/GothicPixels.ttf', 16), -- Gothic style medium
    ['gothic-large'] = love.graphics.newFont('fonts/GothicPixels.ttf', 32),  -- Gothic style large
    ['zelda'] = love.graphics.newFont('fonts/zelda.otf', 64),            -- Zelda-style large font for titles
    ['zelda-small'] = love.graphics.newFont('fonts/zelda.otf', 32)       -- Zelda-style small font
}

-- =============================================================================
-- GLOBAL SOUNDS TABLE (Audio effects and music)
-- =============================================================================
gSounds = {
    ['music'] = love.audio.newSource('sounds/music.mp3', 'static'),           -- Background music
    ['sword'] = love.audio.newSource('sounds/sword.wav', 'static'),           -- Player sword swing sound
    ['hit-enemy'] = love.audio.newSource('sounds/hit_enemy.wav', 'static'),   -- Sound when player hits enemy
    ['hit-player'] = love.audio.newSource('sounds/hit_player.wav', 'static'), -- Sound when player takes damage
    ['door'] = love.audio.newSource('sounds/door.wav', 'static')              -- Door opening sound
}