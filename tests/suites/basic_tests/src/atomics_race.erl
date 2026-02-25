-module(atomics_race).

-compile(export_all).

scenarios() -> [{T, inf, dpor} || T <- [race_add, race_exchange]].

race_add() ->
    Ref = atomics:new(1, [{signed, true}]),
    spawn(fun() -> atomics:add(Ref, 1, 1) end),
    spawn(fun() -> atomics:add(Ref, 1, 1) end),
    receive after infinity -> ok end.

race_exchange() ->
    Ref = atomics:new(1, [{signed, true}]),
    Parent = self(),
    spawn(fun() ->
                  Old = atomics:exchange(Ref, 1, 1),
                  Parent ! {a, Old}
          end),
    spawn(fun() ->
                  Old = atomics:exchange(Ref, 1, 2),
                  Parent ! {b, Old}
          end),
    receive after infinity -> ok end.
