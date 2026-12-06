#!/usr/bin/env escript
%% -*- erlang -*-
%%
%% Rebuild the bundled standard MIBs in apps/s2i_snmp/priv/mibs (see
%% docs/DESIGN.md §13 and the README.md written there).
%%
%%   rebar3 compile
%%   escript tools/update-mibs.escript [SourceDir ...]
%%
%% Sources, later ones replacing modules of the same name:
%%   1. SourceDir ... (default: /var/lib/mibs/ietf and /var/lib/mibs/iana,
%%      the IETF and IANA MIBs of Debian's snmp-mibs-downloader)
%%   2. the current IANA-maintained modules from
%%      https://www.iana.org/assignments/mib-modules
%%
%% Modules that OTP ships itself are left out. The rest is patched (PATCHES
%% below: errors in old RFC modules that net-snmp tolerates and snmpc does
%% not) and compiled with s2i_mibs:compile/3, i.e. with the gateway's own
%% compiler settings. Only modules that compile are written, one per
%% Name.mib; the README lists what was patched and what was left out, and
%% LICENSE.md carries the IETF Trust's BSD notice and the source (RFC or
%% IANA page) of every module.
-mode(compile).

-define(IANA, "https://www.iana.org/assignments/mib-modules/mib-modules.xhtml").
-define(DEFAULT_DIRS, ["/var/lib/mibs/ietf", "/var/lib/mibs/iana"]).
%% RFC number <TAB> module names separated by ":", as used by snmp-mibs-downloader
-define(RFC_LISTS, ["/etc/snmp-mibs-downloader/rfclist", "/etc/snmp-mibs-downloader/ianarfclist"]).
-define(SMI, [<<"SNMPv2-SMI">>, <<"SNMPv2-TC">>, <<"SNMPv2-CONF">>,
              <<"RFC1155-SMI">>, <<"RFC-1212">>, <<"RFC-1215">>]).

%% {Module, Reason, [{Old, New}]}: each Old must occur exactly once.
patches() ->
    [{<<"UPS-MIB">>, <<"TEXTUAL-CONVENTION not imported">>,
      [{<<"TimeInterval, TestAndIncr,">>, <<"TimeInterval, TestAndIncr, TEXTUAL-CONVENTION,">>}]},
     {<<"INTEGRATED-SERVICES-MIB">>, <<"TestAndIncr not imported">>,
      [{<<"TimeInterval, TEXTUAL-CONVENTION, RowStatus,">>,
        <<"TimeInterval, TEXTUAL-CONVENTION, RowStatus, TestAndIncr,">>}]},
     {<<"TOKEN-RING-RMON-MIB">>, <<"imports from RFC1271-MIB, now RMON-MIB">>,
      [{<<"FROM RFC1271-MIB;">>, <<"FROM RMON-MIB;">>}]},
     {<<"SMUX-MIB">>, <<"imports from RFC1212 instead of RFC-1212">>,
      [{<<"FROM RFC1212;">>, <<"FROM RFC-1212;">>}]},
     {<<"DISMAN-EVENT-MIB">>, <<"sysUpTimeInstance defined between the columns of a table">>,
      [{<<"\nsysUpTimeInstance OBJECT IDENTIFIER ::= { sysUpTime 0 }\n">>, <<"\n">>},
       {<<"\nmteTriggerDeltaTable OBJECT-TYPE">>,
        <<"\nsysUpTimeInstance OBJECT IDENTIFIER ::= { sysUpTime 0 }\n\nmteTriggerDeltaTable OBJECT-TYPE">>}]},
     {<<"DISMAN-EXPRESSION-MIB">>, <<"sysUpTimeInstance defined between the columns of a table">>,
      [{<<"\nsysUpTimeInstance OBJECT IDENTIFIER ::= { sysUpTime 0 }\n">>, <<"\n">>},
       {<<"\nexpObjectTable OBJECT-TYPE">>,
        <<"\nsysUpTimeInstance OBJECT IDENTIFIER ::= { sysUpTime 0 }\n\nexpObjectTable OBJECT-TYPE">>}]}].

main(Args) ->
    Root = filename:dirname(filename:dirname(filename:absname(escript:script_name()))),
    Ebin = filename:join(Root, "_build/default/lib/s2i_snmp/ebin"),
    filelib:is_dir(Ebin) orelse fail("~ts missing: run rebar3 compile first", [Ebin]),
    true = code:add_patha(Ebin),
    {ok, _} = application:ensure_all_started([snmp, inets, ssl]),
    Dirs = case Args of [] -> ?DEFAULT_DIRS; _ -> Args end,
    Local = lists:foldl(fun(D, Acc) -> maps:merge(Acc, read_dir(D)) end, #{}, Dirs),
    {Iana, IanaUrls} = fetch_iana(),
    Known = ?SMI ++ otp_names(),
    All = maps:without(Known, maps:merge(Local, Iana)),
    io:format("~b modules (~b from iana.org), ~b left out as shipped with OTP~n",
              [map_size(All), map_size(Iana), map_size(maps:merge(Local, Iana)) - map_size(All)]),
    {Patched, Sources} = patch(All),
    Tmp = filename:join(Root, "_build/update-mibs"),
    _ = file:del_dir_r(Tmp),
    ok = filelib:ensure_path(Tmp),
    Results = compile_all(Tmp, Sources, Known),
    Ok = lists:sort([N || N := ok <- Results]),
    _ = [io:format("warning: ~ts still fails after its patch~n", [N]) || {N, _} <- Patched, not lists:member(N, Ok)],
    Out = filename:join(Root, "apps/s2i_snmp/priv/mibs"),
    ok = filelib:ensure_path(Out),
    _ = [ok = file:delete(F) || F <- filelib:wildcard(filename:join(Out, "*.mib"))],
    _ = [ok = file:write_file(filename:join(Out, <<N/binary, ".mib">>), maps:get(N, Sources)) || N <- Ok],
    ok = file:write_file(filename:join(Out, "README.md"),
                         readme(Dirs, Ok, Patched, maps:without(Ok, Results))),
    ok = file:write_file(filename:join(Out, "LICENSE.md"),
                         license(Ok, maps:merge(rfc_numbers(), IanaUrls), Patched)),
    _ = file:del_dir_r(Tmp),
    io:format("~b of ~b modules written to ~ts~n", [length(Ok), map_size(Results), Out]).

fail(Fmt, Args) ->
    io:format(standard_error, "update-mibs: " ++ Fmt ++ "~n", Args),
    halt(1).

%% Name => Source of the modules in the files of Dir
read_dir(Dir) ->
    filelib:is_dir(Dir) orelse fail("no directory ~ts (install snmp-mibs-downloader?)", [Dir]),
    maps:from_list(lists:append([modules(F, B) || F <- filelib:wildcard(filename:join(Dir, "*")),
                                                  filelib:is_regular(F),
                                                  {ok, B} <- [file:read_file(F)]])).

modules(What, Bin) ->
    case s2i_mib_src:split(Bin) of
        {ok, Ms} -> [{N, S} || #{name := N, source := S} <- Ms];
        {error, E} -> io:format("skipped ~ts: ~p~n", [What, E]), []
    end.

fetch_iana() ->
    Index = http_get(?IANA),
    {match, Names} = re:run(Index, "href=\"?/assignments/([a-z0-9]+-mib)[\" >]",
                            [global, {capture, all_but_first, binary}]),
    Urls = lists:usort([<<"https://www.iana.org/assignments/", N/binary, "/", N/binary>> || [N] <- Names]),
    length(Urls) > 10 orelse fail("found only ~b MIB modules on ~s", [length(Urls), ?IANA]),
    Ms = lists:append([[{N, S, U} || {N, S} <- modules(U, http_get(U))] || U <- Urls]),
    {maps:from_list([{N, S} || {N, S, _} <- Ms]), maps:from_list([{N, {iana, U}} || {N, _, U} <- Ms])}.

%% Name => {rfc, Number} from the lists of snmp-mibs-downloader
rfc_numbers() ->
    maps:from_list(
      [{Name, {rfc, Rfc}}
       || F <- ?RFC_LISTS, {ok, B} <- [file:read_file(F)],
          L <- binary:split(B, <<"\n">>, [global]),
          [Rfc, Names] <- [string:lexemes(L, " \t\r")],
          binary:first(Rfc) =/= $#,
          Name <- string:lexemes(Names, ":")]).

http_get(Url) ->
    Opts = [{ssl, [{verify, verify_peer}, {cacerts, public_key:cacerts_get()},
                   {customize_hostname_check, [{match_fun, public_key:pkix_verify_hostname_match_fun(https)}]}]},
            {timeout, 60000}],
    case httpc:request(get, {Url, [{"user-agent", "update-mibs"}]}, Opts, [{body_format, binary}]) of
        {ok, {{_, 200, _}, _, Body}} -> Body;
        Other -> fail("GET ~ts: ~p", [Url, Other])
    end.

otp_names() ->
    [list_to_binary(filename:basename(F, ".bin"))
     || F <- filelib:wildcard(filename:join([code:priv_dir(snmp), "mibs", "*.bin"]))].

patch(Sources) ->
    lists:foldl(
      fun({Name, Reason, Edits}, {Done, Acc}) ->
              case Acc of
                  #{Name := Src} ->
                      New = lists:foldl(
                              fun({Old, Rep}, S) ->
                                      case binary:matches(S, Old) of
                                          [_] -> binary:replace(S, Old, Rep);
                                          Ms -> fail("patch for ~ts: ~p matches of ~p", [Name, length(Ms), Old])
                                      end
                              end, Src, Edits),
                      Note = <<"-- Patched for snmpc by tools/update-mibs.escript: ", Reason/binary, "\n">>,
                      {[{Name, Reason} | Done], Acc#{Name := <<Note/binary, New/binary>>}};
                  #{} ->
                      io:format("patch for ~ts not applied: no such module~n", [Name]),
                      {Done, Acc}
              end
      end, {[], Sources}, patches()).

compile_all(Dir, Sources, Known) ->
    Imports = #{N => imports(S) || N := S <- Sources},
    {Order, Blocked} = s2i_mib_src:order(Imports, fun(N) -> lists:member(N, Known) end),
    lists:foldl(
      fun(Name, Acc) ->
              case [D || D <- maps:get(Name, Imports), is_map_key(D, Sources), maps:get(D, Acc) =/= ok] of
                  [] -> Acc#{Name => s2i_mibs:compile(Dir, Name, maps:get(Name, Sources))};
                  Failed -> Acc#{Name => {dependency, Failed}}
              end
      end, Blocked, Order).

imports(Src) ->
    {ok, [#{imports := Is}]} = s2i_mib_src:split(Src),
    Is.

readme(Dirs, Ok, Patched, Failed) ->
    {ok, Vsn} = application:get_key(snmp, vsn),
    {{Y, M, D}, _} = calendar:universal_time(),
    Line = fun(N, Why) -> io_lib:format("- `~ts`: ~ts~n", [N, Why]) end,
    unicode:characters_to_binary(
      [io_lib:format(
         "# Bundled MIBs\n\n"
         "Standard MIB modules indexed by the MIB library (`s2i_mibs`, docs/DESIGN.md §13).\n"
         "Generated by `tools/update-mibs.escript` on ~4..0b-~2..0b-~2..0b with OTP snmp ~s from:\n\n"
         "~ts"
         "- the IANA-maintained modules on https://www.iana.org/assignments/mib-modules\n\n"
         "The IETF modules are extracted from RFCs and are Code Components under the\n"
         "IETF Trust's Legal Provisions (https://trustee.ietf.org/license-info).\n\n"
         "~b modules; modules that OTP ships itself are not included. Do not edit the\n"
         "files here: change the script and run it again.\n\n"
         "## Patched\n\n",
         [Y, M, D, Vsn, [io_lib:format("- `~ts`~n", [Dir]) || Dir <- Dirs], length(Ok)]),
       [Line(N, R) || {N, R} <- lists:sort(Patched), lists:member(N, Ok)],
       "\n## Left out (snmpc cannot compile them)\n\n",
       [Line(N, why(R)) || N := R <- maps:iterator(Failed, ordered)]]).

why({error, [#{message := Msg} = E | _]}) ->
    case E of
        #{line := L} -> io_lib:format("line ~b: ~ts", [L, Msg]);
        #{} -> Msg
    end;
why({error, []}) -> "compile error";
why({missing, Ms}) -> ["imports missing modules ", lists:join(", ", Ms)];
why({dependency, Ds}) -> ["imports modules left out: ", lists:join(", ", Ds)].

license(Ok, Origins, Patched) ->
    Source = fun(N) ->
                     case maps:get(N, Origins, unknown) of
                         {rfc, R} -> ["RFC ", R, " (https://www.rfc-editor.org/rfc/rfc", R, ")"];
                         {iana, U} -> ["IANA, ", U];
                         unknown -> "IETF RFC (number not recorded)"
                     end
             end,
    unicode:characters_to_binary(
      ["# License of the bundled MIBs\n\n"
       "The MIB modules in this directory are not covered by the snmp2iec104\n"
       "license. They are Code Components extracted from IETF documents (RFCs) or\n"
       "maintained by IANA, and are licensed by the IETF Trust under the BSD\n"
       "License, as described in Section 4 of the IETF Trust's Legal Provisions\n"
       "Relating to IETF Documents (https://trustee.ietf.org/license-info):\n\n"
       "    Copyright (c) the IETF Trust and the persons identified as authors of\n"
       "    the code (see the CONTACT-INFO and DESCRIPTION clauses of each\n"
       "    module). All rights reserved.\n\n"
       "    Redistribution and use in source and binary forms, with or without\n"
       "    modification, are permitted provided that the following conditions\n"
       "    are met:\n\n"
       "    - Redistributions of source code must retain the above copyright\n"
       "      notice, this list of conditions and the following disclaimer.\n\n"
       "    - Redistributions in binary form must reproduce the above copyright\n"
       "      notice, this list of conditions and the following disclaimer in the\n"
       "      documentation and/or other materials provided with the\n"
       "      distribution.\n\n"
       "    - Neither the name of Internet Society, IETF or IETF Trust, nor the\n"
       "      names of specific contributors, may be used to endorse or promote\n"
       "      products derived from this software without specific prior written\n"
       "      permission.\n\n"
       "    THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS\n"
       "    \"AS IS\" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT\n"
       "    LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR\n"
       "    A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT\n"
       "    OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,\n"
       "    SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT\n"
       "    LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,\n"
       "    DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY\n"
       "    THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT\n"
       "    (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE\n"
       "    OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.\n\n"
       "Modules from RFCs published before November 2008 carry the copyright\n"
       "notice of the Internet Society, or no notice at all. They are covered by\n"
       "the Legal Provisions to the extent the IETF Trust holds the rights; their\n"
       "original notices permit derivative works that assist in the\n"
       "implementation of the RFC.\n\n"
       "The modules taken from https://www.iana.org/assignments are IANA\n"
       "registry files. IANA and the IETF Trust dedicate their rights in the\n"
       "protocol registries to the public domain (CC0 1.0,\n"
       "https://www.iana.org/help/licensing-terms); modules that carry the IETF\n"
       "Trust's notice are also available under the BSD License above.\n\n"
       "## Modifications\n\n"
       "The IETF modules come from Debian's snmp-mibs-downloader, which corrects\n"
       "some of them (rfcmibs.diff). `tools/update-mibs.escript` changes the\n"
       "following modules further so that OTP's MIB compiler accepts them; each\n"
       "of these files says so in its first line:\n\n",
       [io_lib:format("- `~ts`: ~ts~n", [N, R]) || {N, R} <- lists:sort(Patched), lists:member(N, Ok)],
       "\n## Sources\n\n"
       "| Module | Source |\n"
       "|---|---|\n",
       [["| `", N, "` | ", Source(N), " |\n"] || N <- Ok]]).
