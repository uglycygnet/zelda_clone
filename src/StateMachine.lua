--[[
    CS50 2D
    Legend of Zelda

    STATEMACHINE.LUA
    Implements a state machine that manages game states and entity states.
    A state machine maintains a current state and can transition between states.
    Each state must implement: init, enter, exit, update, render, and optionally processAI.
]]

StateMachine = Class{}

--[[  
    INIT(STATES)
    Initializes the state machine with a table of available states.
    States are stored as functions that return state instances (lazy instantiation).
    An empty state is defined as a fallback with no-op methods.
]]
function StateMachine:init(states)
	-- Empty state with all required methods as no-ops
	-- Used as initial state before any state is loaded
	self.empty = {
		render = function() end,
		update = function() end,
		processAI = function() end,
		enter = function() end,
		exit = function() end
	}
	-- Table of available states (key = state name, value = function that creates state)
	self.states = states or {}
	-- Currently active state
	self.current = self.empty
end

--[[
    CHANGE(STATENAME, ENTERPARAMS)
    Transitions from the current state to a new state.
    First calls exit() on the current state, then calls enter(enterParams) on the new state.
    Asserts that the requested state exists in the states table.
]]
function StateMachine:change(stateName, enterParams)
	assert(self.states[stateName]) -- state must exist!
	self.current:exit()                       -- cleanup old state
	self.current = self.states[stateName]()   -- instantiate new state
	self.current:enter(enterParams)           -- initialize new state
end

--[[
    UPDATE(DT)
    Updates the current state with the given delta time.
    Called once per frame.
]]
function StateMachine:update(dt)
	self.current:update(dt)
end

--[[
    RENDER()
    Renders the current state.
    Called once per frame after all updates.
]]
function StateMachine:render()
	self.current:render()
end

--[[
	Used for states that can be controlled by the AI to influence update logic. By having this and
	not just bundling the decision-making into :update, we allow ourselves to reuse states between
	the player and agents in our game, rather than create a separate state for each (or at least
	allow the player to use the base state and then call its own inherited version of that state to
	save on code) See how PlayerWalkState calls EntityWalkState.update within :update for an example.
]]
function StateMachine:processAI(params, dt)
	self.current:processAI(params, dt)
end
