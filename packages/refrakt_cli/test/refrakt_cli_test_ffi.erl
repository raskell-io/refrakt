-module(refrakt_cli_test_ffi).
-export([set_cwd/1, current_directory/0, make_temp_dir/1]).

%% A new directory under the system's temporary directory. The process id
%% keeps test runs apart, the unique integer the tests of one run.
make_temp_dir(Prefix) ->
    Name = io_lib:format("~s-~s-~b",
                         [Prefix, os:getpid(), erlang:unique_integer([positive])]),
    Path = filename:join(temp_base(["TMPDIR", "TEMP", "TMP"]), lists:flatten(Name)),
    case file:make_dir(Path) of
        ok -> {ok, unicode:characters_to_binary(Path)};
        {error, _Reason} -> {error, nil}
    end.

temp_base([]) -> "/tmp";
temp_base([Var | Rest]) ->
    case os:getenv(Var) of
        false -> temp_base(Rest);
        "" -> temp_base(Rest);
        Dir -> Dir
    end.

set_cwd(Path) ->
    case file:set_cwd(binary_to_list(Path)) of
        ok -> {ok, nil};
        {error, _Reason} -> {error, nil}
    end.

current_directory() ->
    case file:get_cwd() of
        {ok, Dir} -> {ok, list_to_binary(Dir)};
        {error, _Reason} -> {error, nil}
    end.
