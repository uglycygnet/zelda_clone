--[[
    CS50 2D
    Legend of Zelda

    STATEMACHINE.LUA
    Implements a state machine that manages game states and entity states.
    A state machine maintains a current state and can transition between states.
    Each state must implement: init, enter, exit, update, render, and optionally processAI.
]]

StateMachine = {}

function StateMachine_new(states)
    local instance = {}
    StateMachine_init(instance, states)
    return instance
end

--[[
    INIT(STATES)
    Initializes the state machine with a table of available states.
]]
function StateMachine_init(stateMachine, states)
    stateMachine.empty = {
        render = function() end,
        update = function() end,
        processAI = function() end,
        enter = function() end,
        exit = function() end
    }
    stateMachine.states = states or {}
    stateMachine.current = stateMachine.empty
end

--[[
    CHANGE(STATENAME, ENTERPARAMS)
    Transitions from the current state to a new state.
    First calls exit() on the current state, then calls enter(enterParams) on the new state.
    Asserts that the requested state exists in the states table.
]]
function StateMachine_change(stateMachine, stateName, enterParams)
    assert(stateMachine.states[stateName])
    if stateMachine.current and stateMachine.current.exit then
        stateMachine.current.exit(stateMachine.current)
    end
    stateMachine.current = stateMachine.states[stateName]()
    if stateMachine.current and stateMachine.current.enter then
        stateMachine.current.enter(stateMachine.current, enterParams)
    end
end

--[[
    UPDATE(DT)
    Updates the current state with the given delta time.
    Called once per frame.
]]
function StateMachine_update(stateMachine, dt)
    stateMachine.current.update(stateMachine.current, dt)
end

--[[
    RENDER()
    Renders the current state.
    Called once per frame after all updates.
]]
function StateMachine_render(stateMachine)
    stateMachine.current.render(stateMachine.current)
end

--[[
    Used for states that can be controlled by the AI to influence update logic.
    This keeps the interfaces plain and explicit instead of relying on method lookup.
]]
function StateMachine_processAI(stateMachine, params, dt)
    stateMachine.current.processAI(stateMachine.current, params, dt)
end
