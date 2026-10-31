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
	Stacks: number,
	StartTime: number,
	EffectName: string,
	Instance: Instance,
	ExpireTime: number,
	NextTickTime: number,
	Definition: Definition,
	NextOkApplyTime: number,
}

export type Context = {
	Stacks: number,
	StartTime: number,
	Instance: Instance,
	EffectName: string,
	ExpireTime: number,
}

export type Statusify = {
	IsExecuting: (self: StatusifyInternal, instance: Instance, name: string) -> boolean,
	EffectCount: (self: StatusifyInternal, instance: Instance) -> number,
	IsRegistered: (self: StatusifyInternal, name: string) -> boolean,

	Destroy: (self: StatusifyInternal) -> nil,
	Apply: (self: StatusifyInternal, instance: Instance, name: string) -> (),
	Remove: (self: StatusifyInternal, instance: Instance, option: "effect" | "all" | "decrement", name: string?) -> (),

	Unregister: (self: StatusifyInternal, name: string, terminate: boolean?) -> (),
	Register: (self: StatusifyInternal, name: string, definition: Definition) -> (),
}

export type StatusifyInternal = Statusify & {
	_Stack: (self: StatusifyInternal, execution: Execution, applyValue: number) -> (),
	_Callback: (self: StatusifyInternal, execution: Execution, message: EventMessage) -> (),
	_Replicate: (self: StatusifyInternal, execution: Execution, message: string) -> (),

	_watcher: {
		_Create: (self: StatusifyInternal, instance: Instance) -> (),
		_Cancel: (self: StatusifyInternal, instance: Instance) -> (),
	},

	_threads: {
		_Create: (self: StatusifyInternal, instance: Instance, name: string, thread: thread) -> (),
		_Cancel: (self: StatusifyInternal, instance: Instance, option: "all" | "effect", name: string?) -> (),
		_Fetch: (
			self: StatusifyInternal,
			instance: Instance,
			name: string?,
			thread: thread?
		) -> (EffectThreads, ActiveThreads, boolean?),
	},

	_runtime: {
		_Create: (self: StatusifyInternal) -> (),
		_Cancel: (self: StatusifyInternal) -> (),
	},

	_execution: {
		_Create: (self: StatusifyInternal, execution: Execution) -> (),
		_Cancel: (self: StatusifyInternal, instance: Instance, option: "all" | "effect", name: string?) -> (),
		_Fetch: (self: StatusifyInternal, instance: Instance, name: string?) -> (ActiveExecutions, Execution?),
	},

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

export type EffectThreads = { [string]: ActiveThreads }?
export type ActiveThreads = { [thread]: boolean? }?
export type ActiveExecutions = { [string]: Execution? }?

return table.freeze({})
