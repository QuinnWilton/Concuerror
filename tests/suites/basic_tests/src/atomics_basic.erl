-module(atomics_basic).

-compile(export_all).

scenarios() -> [{T, inf, dpor} || T <- [create_and_read, put_and_get, add_and_sub]].

create_and_read() ->
    Ref = atomics:new(3, [{signed, true}]),
    0 = atomics:get(Ref, 1),
    0 = atomics:get(Ref, 2),
    0 = atomics:get(Ref, 3),
    #{size := 3} = atomics:info(Ref),
    ok.

put_and_get() ->
    Ref = atomics:new(2, [{signed, true}]),
    atomics:put(Ref, 1, 42),
    42 = atomics:get(Ref, 1),
    0 = atomics:get(Ref, 2),
    ok.

add_and_sub() ->
    Ref = atomics:new(1, [{signed, true}]),
    atomics:add(Ref, 1, 10),
    15 = atomics:add_get(Ref, 1, 5),
    15 = atomics:get(Ref, 1),
    atomics:sub(Ref, 1, 3),
    12 = atomics:get(Ref, 1),
    7 = atomics:sub_get(Ref, 1, 5),
    ok.
