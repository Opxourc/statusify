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
	GetActive: (self: Statusify, args: { Humanoid: Humanoid, EffectName: string }) -> Execution?,
	GetRegistered: (self: Statusify, effectName: string) -> Definition?,
	GetActiveCount: (self: Statusify, humanoid: Humanoid) -> number,
	Apply: (self: Statusify, args: { Humanoid: Humanoid, EffectName: string }) -> (),
	Unregister: (self: Statusify, args: { EffectName: string, Terminate: boolean }) -> (),
	Register: (self: Statusify, args: { EffectName: string, Definition: Definition }) -> (),
	Destroy: (self: Statusify) -> nil,
	Remove: (
		self: Statusify,
		args: { Action: "effect" | "all" | "decrement", EffectName: string?, Humanoid: Humanoid }
	) -> (),

	_CreateWatcher: (self: Statusify, humanoid: Humanoid) -> (),
	_DestroyWatcher: (self: Statusify, humanoid: Humanoid) -> (),
	_AddThread: (self: Statusify, args: { Humanoid: Humanoid, EffectName: string, Thread: thread }) -> (),
	_CancelThread: (self: Statusify, args: { Humanoid: Humanoid, EffectName: string?, Action: "all" | "effect" }) -> (),
	_CreateRuntime: (self: Statusify) -> (),
	_DestroyRuntime: (self: Statusify) -> (),
	_MutateStack: (self: Statusify, args: { Effect: Execution, Humanoid: Humanoid, ApplyValue: number }) -> (),
	_RunCallback: (self: Statusify, args: { Effect: Execution, Message: EventMessage, Humanoid: Humanoid }) -> (),
	_AddEffect: (self: Statusify, args: { Humanoid: Humanoid, Effect: Execution }) -> (),
	_RemoveEffect: (self: Statusify, args: { Humanoid: Humanoid, EffectName: string?, Action: "all" | "effect" }) -> (),
	_Replicate: (
		self: Statusify,
		args: { Definition: Definition, Message: EventMessage, Humanoid: Humanoid, EffectName: string }
	) -> (),
	_GetActiveEffects: (
		self: Statusify,
		args: { Humanoid: Humanoid, EffectName: string? }
	) -> ({ [string]: Execution? }?, Execution?),
	_GetActiveThreads: (
		self: Statusify,
		args: { Humanoid: Humanoid, EffectName: string?, Thread: thread? }
	) -> ({ [string]: { [thread]: boolean? }? }?, { [thread]: boolean? }?, boolean?),

	_connections: {
		_watcher: { [Humanoid]: RBXScriptConnection? },
		_runtime: RBXScriptConnection?,
	},
	_active: {
		_registry: { [string]: Definition? },
		_executions: { [Humanoid]: { [string]: Execution? }? },
		_threads: { [Humanoid]: { [string]: { [thread]: boolean? }? }? },
	},
	_config: {
		_effectCap: number,
		_replicator: RemoteEvent?,
	},
}

export type EventMessage = "apply" | "tick" | "remove" | "update"
export type StackBehavior = "refresh" | "stack" | "ignore" | "stack_refresh"

return table.freeze({})
