-module(counters_race).

-compile(export_all).

scenarios() -> [{T, inf, dpor} || T <- [race_add]].

race_add() ->
    Ref = counters:new(1, [atomics]),
    spawn(fun() -> counters:add(Ref, 1, 1) end),
    spawn(fun() -> counters:add(Ref, 1, 1) end),
    receive after infinity -> ok end.
