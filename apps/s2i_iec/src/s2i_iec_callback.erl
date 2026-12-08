-module(s2i_iec_callback).
-moduledoc """
erl60870 server callback. Monitoring only: `select/2` / `execute/2` are not
implemented, so erl60870 rejects every command (negative confirmation).
Clock synchronisation is confirmed without touching the system clock (the
library default without `clock_sync/3`). Connection events are logged
and published on the debug topic `iec:<server>` (`#{event => connected |
activated | deactivated | down, conn, reason}`; `conn` is the master's
address and port, e.g. `10.0.0.1:51234`, remembered from the `connected`
event).
""".
-behaviour(iec60870_server).

-export([init/1, connection_event/2]).

-spec init(#{server := binary()}) -> {ok, #{server := binary(), peers := #{pid() => binary()}}}.
init(Args) ->
    {ok, Args#{peers => #{}}}.

-spec connection_event(iec60870_server:conn_event(), map()) -> {ok, map()}.
connection_event({connected, Pid, Peer}, #{peers := Peers} = State) ->
    Text = s2i_iec:peer_text(Peer),
    report(#{event => connected, conn => Text}, State),
    {ok, State#{peers := Peers#{Pid => Text}}};
connection_event({down, Pid, Reason}, #{peers := Peers} = State) ->
    report(#{event => down, conn => peer(Pid, Peers), reason => Reason}, State),
    {ok, State#{peers := maps:remove(Pid, Peers)}};
connection_event({Kind, Pid}, #{peers := Peers} = State) ->
    report(#{event => Kind, conn => peer(Pid, Peers)}, State),
    {ok, State}.

report(#{event := Kind, conn := Conn} = Event, #{server := Server}) ->
    case Event of
        #{reason := Reason} ->
            logger:info("IEC 104 server ~ts: ~ts ~ts (~0p)", [Server, Conn, Kind, Reason]);
        _ ->
            logger:info("IEC 104 server ~ts: ~ts ~ts", [Server, Conn, Kind])
    end,
    ok = s2i_debug:publish(<<"iec:", Server/binary>>, Event).

%% Every connection reports `connected` first; the pid is only a fallback.
peer(Pid, Peers) ->
    maps:get(Pid, Peers, list_to_binary(pid_to_list(Pid))).
