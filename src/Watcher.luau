--!strict

const Types = require("./Types")
local Watcher = {}

--[[
	Creates a new watcher connection that observes `.Destroying` events on instances to self clean up.
	@param `instance` Instance that will be observed.
]]
function Watcher.Create(self: Types.StatusifyInternal, instance: Instance)
	self._watcher._Cancel(self, instance)

	self._connections._watcher[instance] = instance.Destroying:Connect(function()
		self._watcher._Cancel(self, instance)
		self._threads._Cancel(self, instance, "all")
		self._execution._Cancel(self, instance, "all")
	end)
end

--[[
	Destroy and disconnect a watcher connection for a instance.
	@param `instance` Instance to remove connection from.
]]
function Watcher.Cancel(self: Types.StatusifyInternal, instance: Instance)
	local connection = self._connections._watcher[instance]
	if connection then
		connection:Disconnect()
		self._connections._watcher[instance] = nil
	end
end

return table.freeze(Watcher)
