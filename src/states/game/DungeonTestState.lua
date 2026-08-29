DungeonTestState = {}

function DungeonTestState_new()
    local instance = {}
    instance.enter = BaseState_enter
    instance.exit = BaseState_exit
    instance.update = function() end
    instance.render = function() end
    BaseState_init(instance)
    return instance
end