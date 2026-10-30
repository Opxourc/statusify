--!strict

const Types = require("./Types")
local Utilities = {}

--[[
	Creates a context that callbacks can use.
	@param `execution` Execution of the ability.
	@return `Types.Context`
]]
function Utilities.context(execution: Types.Execution): Types.Context
	return {
		Stacks = execution.Stacks,
		Instance = execution.Instance,
		StartTime = execution.StartTime,
		EffectName = execution.EffectName,
		ExpireTime = execution.ExpireTime,
	}
end

--[[
	Normalizes the effect names to lowercase so they're case-insensitive.
	@param `effectName` The effect name string to normalize.
	@return `string`
]]
function Utilities.normalize(effectName: string): string
	return string.lower(effectName)
end

--[[
	Returns nil if the provided table has no entries.

	@param `t` Table that will be checked.
	@return `table`
	@return `nil`
]]
function Utilities.presence<T, E>(t: { [T]: E }): { [T]: E }?
	if next(t) == nil then
		return nil
	end

	return t
end

return table.freeze(Utilities)
