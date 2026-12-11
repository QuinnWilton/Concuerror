-module(ets_select_replace).

-compile(export_all).

%% A replacement matching the object conflicts with a read of its key, a
%% write to it, and a replacement of it.
-define(bump, [{{x, '$1'}, [], [{{x, {'+', '$1', 1}}}]}]).

scenarios() ->
    [ select_replace_good
    , race_select_replace_r
    , race_select_replace_w
    , race_select_replace_select_replace
    ].

select_replace_good() ->
  ets:new(table, [named_table, public]),
  ets:insert(table, {x, 1}),
  spawn_monitor(
    fun() ->
        1 = ets:select_replace(table, ?bump)
    end),
  receive
    _ -> ok
  end,
  [{x, 2}] = ets:lookup(table, x).

race_select_replace_r() ->
  ets:new(table, [named_table, public]),
  ets:insert(table, {x, 1}),
  spawn_monitor(
    fun() ->
        ets:select_replace(table, ?bump)
    end),
  ets:lookup(table, x),
  receive
    _ -> ok
  end.

race_select_replace_w() ->
  ets:new(table, [named_table, public]),
  ets:insert(table, {x, 1}),
  spawn_monitor(
    fun() ->
        ets:select_replace(table, ?bump)
    end),
  ets:insert(table, {x, 3}),
  receive
    _ -> ok
  end.

race_select_replace_select_replace() ->
  ets:new(table, [named_table, public]),
  ets:insert(table, {x, 1}),
  spawn_monitor(
    fun() ->
        ets:select_replace(table, ?bump)
    end),
  ets:select_replace(table, ?bump),
  receive
    _ -> ok
  end.
