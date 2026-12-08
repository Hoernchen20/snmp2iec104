-module(s2i_iec).
-moduledoc "API of the IEC side for the SNMP side.".

-export([publish/2, invalidate/2, groups/1, peer_text/1]).

-doc """
Publish current values of configured points: `[{{Coa, Ioa}, Spec}]` with
`Spec` an erl60870 point map (`type`, `value`, `quality`, `ts`, ...). Values
for points that are not (or no longer) configured with that type are dropped.
The value is stored before it is sent, so a server that is just restarting
still gets it (through `s2i_iec_dm`).
""".
-spec publish(binary(), [{{non_neg_integer(), non_neg_integer()}, map()}]) -> ok.
publish(Server, Writes) ->
    case [W || {Addr, Spec} = W <- Writes, s2i_live:set(Server, Addr, Spec)] of
        [] ->
            ok;
        Accepted ->
            ok = s2i_debug:publish(<<"values:server:", Server/binary>>, #{points => Accepted}),
            try
                iec60870_server:update(s2i_iec_config:ref(Server), Accepted)
            catch
                error:Reason when Reason =:= unknown_server; Reason =:= server_not_ready -> ok
            end
    end.

-doc """
Mark points invalid, keeping their last value (device down, instance no
longer resolvable). Time-tagged points get the time of the invalidation.
Unknown addresses are ignored.
""".
-spec invalidate(binary(), [{non_neg_integer(), non_neg_integer()}]) -> ok.
invalidate(Server, Addrs) ->
    Now = os:system_time(millisecond),
    publish(Server, [{A, invalid(Spec, Now)} || A <- Addrs, {ok, Spec} <- [s2i_live:get(Server, A)]]).

-doc """
Redundancy groups of a running server: `[#{name, active, members,
buffer_len, clients}]` (`name` is `default` for the catch-all group, `active`
whether a connection is the group's active one). `clients` lists every open
connection (`#{address, port, state => startdt | stopdt, active}`, `active`
= the one the group feeds) and, in `multiple` mode, every single-host match
address (`/32`, `/128`) of the group that has no open connection
(`#{address, state => disconnected, active => false}`). `[]` if the server is
not running. Uses erl60870's registry, `iec60870_rgroup:info/1` and
`iec60870_104_conn:info/1`.
""".
-spec groups(binary()) -> [map()].
groups(Server) ->
    case iec60870_registry:whereis_name({rgroup_sup, s2i_iec_config:name(Server)}) of
        Sup when is_pid(Sup) ->
            Children = try supervisor:which_children(Sup) catch exit:_ -> [] end,
            Hosts = configured_hosts(Server),
            lists:sort([G || {Id, Pid, _, _} <- Children, is_pid(Pid), {ok, G} <- [group(Id, Pid, Hosts)]]);
        _ ->
            []
    end.

-doc "`<<\"10.0.0.1:2404\">>`, `<<\"[fd00::1]:2404\">>`.".
-spec peer_text({inet:ip_address(), inet:port_number()}) -> binary().
peer_text({Ip, Port}) when tuple_size(Ip) =:= 8 ->
    iolist_to_binary(["[", inet:ntoa(Ip), "]:", integer_to_list(Port)]);
peer_text({Ip, Port}) ->
    iolist_to_binary([inet:ntoa(Ip), ":", integer_to_list(Port)]).

group(Id, Pid, Hosts) ->
    try iec60870_rgroup:info(Pid) of
        #{state := State, members := Members, buffer_len := Len} ->
            Name = group_name(Id),
            Active = case State of
                         {active, A} -> A;
                         no_active -> none
                     end,
            Open = lists:sort(fun(#{address := A1, port := P1}, #{address := A2, port := P2}) ->
                                      {A1, P1} =< {A2, P2}
                              end, [C || M <- Members, {ok, C} <- [client(M, M =:= Active)]]),
            Seen = [A || #{address := A} <- Open],
            Gone = [#{address => H, state => disconnected, active => false}
                    || H <- maps:get(Name, Hosts, []), not lists:member(H, Seen)],
            {ok, #{name => Name, active => Active =/= none,
                   members => length(Members), buffer_len => Len, clients => Open ++ Gone}}
    catch
        exit:_ -> error
    end.

client(Conn, Active) ->
    try iec60870_104_conn:info(Conn) of
        #{state := State, peer := {Ip, Port}} ->
            {ok, #{address => list_to_binary(inet:ntoa(Ip)), port => Port,
                   state => case State of active -> startdt; connected -> stopdt end,
                   active => Active}}
    catch
        exit:_ -> error                         % closed meanwhile
    end.

%% Single-host match addresses (`/32`, `/128`) of the active configuration
%% (`multiple` mode only), each under the group a connection from it would
%% join (the first matching group): the masters expected to connect.
configured_hosts(Server) ->
    case s2i_config:active() of
        {ok, _, #{servers := #{Server := #{redundancy := #{mode := multiple}} = Entity}}} ->
            #{redundancy := #{groups := Groups}} = s2i_iec_config:server(Entity),
            Hosts = lists:usort([Ip || #{match := Match} <- Groups, {ip, Ip, Len} <- Match,
                                       Len =:= address_bits(Ip)]),
            maps:groups_from_list(fun(Ip) -> iec60870_rgroup:match(Ip, Groups, default) end,
                                  fun(Ip) -> list_to_binary(inet:ntoa(Ip)) end, Hosts);
        _ ->
            #{}
    end.

address_bits(Ip) when tuple_size(Ip) =:= 4 -> 32;
address_bits(Ip) when tuple_size(Ip) =:= 8 -> 128.

group_name(Id) when is_binary(Id); is_atom(Id) -> Id;
group_name(_) -> connection.                    % `connection` mode: one group per connection

invalid(#{ts := _} = Spec, Now) -> Spec#{quality => [invalid], ts := Now};
invalid(Spec, _Now) -> Spec#{quality => [invalid]}.
