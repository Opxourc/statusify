export type Definition = {
	Replicate: {
		Tick: boolean?,
		Apply: boolean?,
		Remove: boolean?,
		Update: boolean?,
	}?,

	Duration: number?,
	Interval: number?,
	Throttle: number?,
	MaxStacks: number?,
	StackBehavior: StackBehavior?,

	OnTick: ((context: Context) -> ())?,
	OnApply: ((context: Context) -> ())?,
	OnRemove: ((context: Context) -> ())?,
	OnUpdate: ((context: Context) -> ())?,
}

export type Execution = {
	Name: string,
	Stacks: number,
	Actor: Humanoid,
	StartTime: number,
	ExpireTime: number,
	NextTickTime: number,
	Definition: Definition,
	NextOkApplyTime: number,
}

export type Context = {
	Stacks: number,
	Actor: Humanoid,
	StartTime: number,
	EffectName: string,
	ExpireTime: number,
}

export type Statusify = {
	IsExecuting: (self: Statusify, instance: Instance, name: string) -> boolean,
	EffectCount: (self: Statusify, instance: Instance) -> number,
	IsRegistered: (self: Statusify, name: string) -> boolean,

	Destroy: (self: Statusify) -> nil,
	Apply: (self: Statusify, instance: Instance, name: string) -> (),
	Remove: (self: Statusify, instance: Instance, option: "effect" | "all" | "decrement", name: string?) -> (),

	Unregister: (self: Statusify, name: string, terminate: boolean?) -> (),
	Register: (self: Statusify, name: string, definition: Definition) -> (),
}

export type StatusifyInternal = Statusify & {
	_Watcher: {
		_Create: (self: Statusify, instance: Instance) -> (),
		_Cancel: (self: Statusify, instance: Instance) -> (),
	},

	_Threads: {
		_Create: (self: Statusify, instance: Instance, name: string, thread: thread) -> (),
		_Cancel: (self: Statusify, instance: Instance, option: "all" | "effect", name: string?) -> (),
		_Fetch: (
			self: Statusify,
			instance: Instance,
			name: string?,
			thread: thread?
		) -> (EffectThreads, ActiveThreads, boolean?),
	},

	_Runtime: {
		_Create: (self: Statusify) -> (),
		_Cancel: (self: Statusify) -> (),
	},

	_Execution: {
		_Create: (self: Statusify, execution: Execution) -> (),
		_Cancel: (self: Statusify, instance: Instance, option: "all" | "effect", name: string?) -> (),
		_Fetch: (self: Statusify, instance: Instance, name: string?) -> (ActiveExecutions, Execution?),
	},

	_Stack: (self: Statusify, execution: Execution, applyValue: number) -> (),
	_Callback: (self: Statusify, execution: Execution, message: EventMessage) -> (),
	_Replicate: (self: Statusify, execution: Execution, message: string) -> (),

	_connections: {
		_watcher: { [Instance]: RBXScriptConnection? },
		_runtime: RBXScriptConnection?,
	},

	_active: {
		_registry: { [string]: Definition? },
		_executions: { [Instance]: ActiveExecutions },
		_threads: { [Instance]: EffectThreads },
	},

	_config: {
		_effectCap: number,
		_replicator: RemoteEvent?,
	},
}

export type EventMessage = "apply" | "tick" | "remove" | "update"
export type StackBehavior = "refresh" | "stack" | "ignore" | "stack_refresh"

type EffectThreads = { [string]: ActiveThreads }?
type ActiveThreads = { [thread]: boolean? }?
type ActiveExecutions = { [string]: Execution? }?

return table.freeze({})
