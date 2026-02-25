-module(counters_basic).

-compile(export_all).

scenarios() -> [{T, inf, dpor} || T <- [create_and_read, put_and_get, add_and_sub]].

create_and_read() ->
    Ref = counters:new(2, [atomics]),
    0 = counters:get(Ref, 1),
    0 = counters:get(Ref, 2),
    #{size := 2} = counters:info(Ref),
    ok.

put_and_get() ->
    Ref = counters:new(1, [atomics]),
    counters:put(Ref, 1, 42),
    42 = counters:get(Ref, 1),
    ok.

add_and_sub() ->
    Ref = counters:new(1, [atomics]),
    counters:add(Ref, 1, 10),
    10 = counters:get(Ref, 1),
    counters:sub(Ref, 1, 3),
    7 = counters:get(Ref, 1),
    ok.
