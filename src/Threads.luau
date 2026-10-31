--!strict

const Utilities = require("./Utilities")
const Types = require("./Types")
const Logger = require("./Logger")

local Threads = {}

--[[
	Returns active thread(s) depending on provided arguments.

	@param `instance` Instance to search under
	@param `name` Optional effect name to find threads under an effect.
	@param `thread` Optional thread to check if it exists under a effect.

	@return `Types.EffectThreads` Effects that have threads running.
	@return `Types.ActiveThreads?` Threads under an effect.
	@return `boolean?` Whether the provided thread exists.
]]
function Threads.Fetch(
	self: Types.StatusifyInternal,
	instance: Instance,
	name: string?,
	thread: thread?
): (Types.EffectThreads, Types.ActiveThreads?, boolean?)
	local effectThreads = self._active._threads[instance]
	if not effectThreads then
		return nil, nil, nil
	end

	local activeThreads = nil
	local found = nil

	if name then
		activeThreads = effectThreads[name]
		if thread and activeThreads then
			found = activeThreads[thread]
		end
	end

	return effectThreads, activeThreads, found
end

--[[
	Adds a new thread so it can be stored and be referenced later.

	@param `instance` Instance to check from.
	@param `name` Effect name hosting the thread.
	@param `thread` Thread that will be stored.
]]
function Threads.Create(self: Types.StatusifyInternal, instance: Instance, name: string, thread: thread)
	local effectThreads = self._active._threads[instance]
	if not effectThreads then
		effectThreads = {}
		self._active._threads[instance] = effectThreads
	end
	assert(effectThreads ~= nil, "")

	local activeThreads = effectThreads[name]
	if not activeThreads then
		activeThreads = {}
		effectThreads[name] = activeThreads
	end
	assert(activeThreads ~= nil, "")

	activeThreads[thread] = true
	Logger.info(`Added a thread for "{name}" status effect by "{instance:GetFullName()}."`)
end

--[[
	Cancels thread(s) that are running so they can stop execution. 

	#### Actions:

	- `all` All running threads under the humanoid will be cancelled.
	- `effect` All running threads under an active effect under the provided instance will be cancelled.

	@param `instance` Instance to cancel from.
	@param `option` Determines how cancellation works.
	@param `name` The effect name that hosted the threads.
]]
function Threads.Cancel(self: Types.StatusifyInternal, instance: Instance, option: "all" | "effect", name: string?)
	local function cancel(t: Types.ActiveThreads)
		if t then
			for thread in t do
				if coroutine.status(thread) ~= "dead" then
					task.cancel(thread)
				end
			end
		end
	end

	if option == "effect" then
		if not name then
			Logger.severe("Attempted to cancel a thread when an effect name wasn't provided.")
			return
		end

		local effectThreads, activeThreads = self._threads._Fetch(self, instance)
		if not effectThreads then
			return
		end

		cancel(activeThreads)
		effectThreads[name] = nil
		self._active._threads[instance] = Utilities.presence(effectThreads)
		Logger.info(`Cancelled a thread under "{name}" status effect for "{instance:GetFullName()}."`)
	elseif option == "all" then
		local effectThreads = self._threads._Fetch(self, instance)
		if not effectThreads then
			return
		end

		for n, t in effectThreads do
			cancel(t)
			effectThreads[n] = nil
		end

		self._active._threads[instance] = nil
		Logger.info(`Cancelled all threads for "{instance:GetFullName()}."`)
	else
		Logger.info(`Unknown option provided for cancelling threads: "{option}."`)
	end
end

return table.freeze(Threads)
