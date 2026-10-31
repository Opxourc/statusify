--!strict

const Utilities = require("./Utilities")
const Types = require("./Types")
const Logger = require("./Logger")

local Threads = {}

--[[
	Returns active thread(s) depending on provided arguments.

	@param Humanoid The humanoid to get threads from.
	@param EffectName The effect to grab threads from. This is optional.
	@param Thread The specific thread to look for that's under an effect. This is optional.

	@return Tuple of ActiveThreads (for all under humanoid), Threads (for effect name), and boolean (for if the specific thread exists).
]]
function Threads.GetActiveThreads(
	self: Types.Statusify,
	args: {
		Humanoid: Humanoid,
		EffectName: string?,
		Thread: thread?,
	}
): ({ [string]: { [thread]: boolean? }? }?, { [thread]: boolean? }?, boolean?)
	local thread = args.Thread
	local humanoid = args.Humanoid
	local effectName = args.EffectName

	local activeThreads = self._activeThreads[humanoid]
	if not activeThreads then
		return nil, nil, nil
	end

	local threads = nil
	local found = nil

	if effectName then
		threads = activeThreads[effectName]

		if thread and threads then
			found = threads[thread]
		end
	end

	return activeThreads, threads, found
end

--[[
	Adds a new thread so it can be stored and be referenced later.

	@param Humanoid The humanoid to check from.
	@param EffectName The effect name is hosting the thread.
	@param Thread The thread that will be stored.
]]
function Threads.Create(self: Types.Statusify, instance: Instance, name: string, thread: thread)
	local activeThreads = self._activeThreads[humanoid]
	if not activeThreads then
		activeThreads = {}
		self._activeThreads[humanoid] = activeThreads
	end
	assert(activeThreads ~= nil)

	local threads = activeThreads[effectName]
	if not threads then
		threads = {}
		activeThreads[effectName] = threads
	end
	assert(threads ~= nil)

	threads[thread] = true
	Logger.info(`Added a thread for ({effectName}) status effect by ({humanoid:GetFullName()}).`)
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
