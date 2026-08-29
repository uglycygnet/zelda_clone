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

BaseState = {}

function BaseState_new()
    local instance = {}
    instance.enter = BaseState_enter
    instance.exit = BaseState_exit
    instance.update = BaseState_update
    instance.render = BaseState_render
    BaseState_init(instance)
    return instance
end

--[[ INIT() - Called when state is instantiated ]]
function BaseState_init(state) end

--[[ ENTER() - Called when transitioning INTO this state ]]
function BaseState_enter(state, params) end

--[[ EXIT() - Called when transitioning OUT OF this state ]]
function BaseState_exit(state) end

--[[ UPDATE(DT) - Called every frame to update state logic ]]
function BaseState_update(state, dt) end

--[[ RENDER() - Called every frame to draw the state ]]
function BaseState_render(state) end