-module(monitor_alias).

-compile(export_all).

-concuerror_options_forced([show_races]).

%%------------------------------------------------------------------------------

scenarios() ->
  [{T, inf, dpor} || T <- [test1, test2, test3, test4]].

%%------------------------------------------------------------------------------

%% A message to an alias arrives while the alias is active, or is dropped
%% once demonitor/2 removes the monitor: it is never left to arrive after
%% the flush has looked.

test1() ->
  Ref = monitor(process, self(), [{alias, demonitor}]),
  spawn(fun() -> Ref ! {hello, Ref} end),
  demonitor(Ref, [flush]),
  receive {hello, Ref} -> ok after 0 -> ok end,
  receive {hello, Ref} -> error(late) after 0 -> ok end.

%% While the monitor stands, the alias reaches its process.

test2() ->
  Ref = monitor(process, self(), [{alias, demonitor}]),
  spawn(fun() -> Ref ! {hello, Ref} end),
  receive {hello, Ref} -> ok end,
  demonitor(Ref).

%% Delivering the monitor's 'DOWN' message removes the monitor, and the
%% alias with it.

test3() ->
  {Pid, _} = spawn_monitor(fun() -> ok end),
  Ref = monitor(process, Pid, [{alias, demonitor}]),
  receive {'DOWN', Ref, process, Pid, _} -> ok end,
  Ref ! {hello, Ref},
  receive {hello, Ref} -> error(impossible) after 0 -> ok end.

%% A reference that names no monitor drops what is sent to it.

test4() ->
  Ref = make_ref(),
  Ref ! {hello, Ref},
  receive {hello, Ref} -> error(impossible) after 0 -> ok end.
