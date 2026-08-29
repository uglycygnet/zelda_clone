--[[
    CS50 2D
    Legend of Zelda

    BASESTATE.LUA
    Abstract base class for all game states. Provides empty interface methods
    that all states must implement. This ensures the state machine can reliably
    call the same methods on any state without checking if they exist.
    Subclasses override these methods to implement state-specific behavior.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

BaseState = Class{}

--[[ INIT() - Called when state is instantiated ]]
function BaseState:init() end

--[[ ENTER() - Called when transitioning INTO this state ]]
function BaseState:enter() end

--[[ EXIT() - Called when transitioning OUT OF this state ]]
function BaseState:exit() end

--[[ UPDATE(DT) - Called every frame to update state logic ]]
function BaseState:update(dt) end

--[[ RENDER() - Called every frame to draw the state ]]
function BaseState:render() end