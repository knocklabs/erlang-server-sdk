-module(ldclient_events_SUITE).

-include_lib("common_test/include/ct.hrl").

%% ct functions
-export([all/0]).
-export([init_per_suite/1]).
-export([end_per_suite/1]).
-export([init_per_testcase/2]).
-export([end_per_testcase/2]).

%% Tests
-export([
    add_flag_eval_events_flush_with_track/1,
    add_flag_eval_events_flush_with_track_no_reasons/1,
    add_flag_eval_events_flush_with_track_experimentation_rule/1,
    add_flag_eval_events_flush_with_track_experimentation_fallthrough/1,
    add_flag_eval_events_flush_no_track/1,
    add_flag_eval_events_with_debug/1,
    add_flag_eval_events_with_debug_track_events/1,
    omit_anonymous_before_indexing/1,
    omit_anonymous_from_identify/1,
    omit_all_anonymous_contexts/1,
    omit_anonymous_disabled_by_default/1,
    omit_anonymous_keeps_feature_and_summary/1,
    omit_anonymous_keeps_non_anonymous/1,
    omit_anonymous_invalid_option_uses_default/1,
    add_identify_events/1,
    add_custom_events/1,
    add_custom_events_redacts_anonymous_context/1,
    auto_flush/1,
    exceed_capacity/1,
    fail_and_retry/1,
    payload_id_differs/1,
    add_flag_eval_events_flush_in_experiment_fallthrough/1,
    add_flag_eval_events_flush_in_experiment_rule_match/1
]).

%%====================================================================
%% ct functions
%%====================================================================

all() ->
    [
        add_flag_eval_events_flush_with_track,
        add_flag_eval_events_flush_with_track_no_reasons,
        add_flag_eval_events_flush_with_track_experimentation_rule,
        add_flag_eval_events_flush_with_track_experimentation_fallthrough,
        add_flag_eval_events_flush_no_track,
        add_flag_eval_events_with_debug,
        omit_anonymous_before_indexing,
        omit_anonymous_from_identify,
        omit_all_anonymous_contexts,
        omit_anonymous_disabled_by_default,
        omit_anonymous_keeps_feature_and_summary,
        omit_anonymous_keeps_non_anonymous,
        omit_anonymous_invalid_option_uses_default,
        add_identify_events,
        add_custom_events,
        add_custom_events_redacts_anonymous_context,
        auto_flush,
        exceed_capacity,
        fail_and_retry,
        payload_id_differs,
        add_flag_eval_events_flush_in_experiment_fallthrough,
        add_flag_eval_events_flush_in_experiment_rule_match
    ].

init_per_suite(Config) ->
    {ok, _} = application:ensure_all_started(ldclient),
    Options = #{
        stream => false,
        events_dispatcher => ldclient_event_dispatch_test,
        polling_update_requestor => ldclient_update_requestor_test
    },
    ldclient:start_instance("", Options),
    ldclient:start_instance("", omit, Options#{omit_anonymous_contexts => true}),
    ldclient:start_instance("", omit_invalid, Options#{omit_anonymous_contexts => "true"}),
    Another1Options = Options#{
        events_capacity => 2,
        events_flush_interval => 1000
    },
    ldclient:start_instance("", another1, Another1Options),
    ldclient:start_instance("sdk-key-events-fail", failer, Another1Options),
    Config.

end_per_suite(_) ->
    ok = application:stop(ldclient).

init_per_testcase(_, Config) ->
    Config.

end_per_testcase(_, Config) ->
    Config.

%%====================================================================
%% Helpers
%%====================================================================

get_simple_flag_track() ->
    #{
        <<"clientSide">> => false,
        <<"debugEventsUntilDate">> => null,
        <<"deleted">> => false,
        <<"fallthrough">> => #{<<"variation">> => 0},
        <<"key">> => <<"abc">>,
        <<"offVariation">> => 1,
        <<"on">> => true,
        <<"prerequisites">> => [],
        <<"rules">> => [],
        <<"salt">> => <<"d0888ec5921e45c7af5bc10b47b033ba">>,
        <<"sel">> => <<"8b4d79c59adb4df492ebea0bf65dfd4c">>,
        <<"targets">> => [],
        <<"trackEvents">> => true,
        <<"trackEventsFallthrough">> => false,
        <<"variations">> => [true,false],
        <<"version">> => 5
    }.

get_simple_flag_no_track() ->
    #{
        <<"clientSide">> => false,
        <<"debugEventsUntilDate">> => null,
        <<"deleted">> => false,
        <<"fallthrough">> => #{<<"variation">> => 0},
        <<"key">> => <<"abc">>,
        <<"offVariation">> => 1,
        <<"on">> => true,
        <<"prerequisites">> => [],
        <<"rules">> => [],
        <<"salt">> => <<"d0888ec5921e45c7af5bc10b47b033ba">>,
        <<"sel">> => <<"8b4d79c59adb4df492ebea0bf65dfd4c">>,
        <<"targets">> => [],
        <<"trackEvents">> => false,
        <<"trackEventsFallthrough">> => false,
        <<"variations">> => [true,false],
        <<"version">> => 5
    }.

get_simple_flag_experimentation_rule() ->
    #{
        <<"clientSide">> => false,
        <<"debugEventsUntilDate">> => null,
        <<"deleted">> => false,
        <<"fallthrough">> => #{<<"variation">> => 0},
        <<"key">> => <<"abc">>,
        <<"offVariation">> => 1,
        <<"on">> => true,
        <<"prerequisites">> => [],
        <<"rules">> => [#{
            <<"clauses">> => [],
            <<"id">> => <<"12345">>,
            <<"variation">> => 0,
            <<"trackEvents">> => true
        }],
        <<"salt">> => <<"d0888ec5921e45c7af5bc10b47b033ba">>,
        <<"sel">> => <<"8b4d79c59adb4df492ebea0bf65dfd4c">>,
        <<"targets">> => [],
        <<"trackEvents">> => false,
        <<"trackEventsFallthrough">> => false,
        <<"variations">> => [true,false],
        <<"version">> => 5
    }.

get_simple_flag_experimentation_fallthrough() ->
    #{
        <<"clientSide">> => false,
        <<"debugEventsUntilDate">> => null,
        <<"deleted">> => false,
        <<"fallthrough">> => #{<<"variation">> => 0},
        <<"key">> => <<"abc">>,
        <<"offVariation">> => 1,
        <<"on">> => true,
        <<"prerequisites">> => [],
        <<"rules">> => [],
        <<"salt">> => <<"d0888ec5921e45c7af5bc10b47b033ba">>,
        <<"sel">> => <<"8b4d79c59adb4df492ebea0bf65dfd4c">>,
        <<"targets">> => [],
        <<"trackEvents">> => false,
        <<"trackEventsFallthrough">> => true,
        <<"variations">> => [true,false],
        <<"version">> => 5
    }.

get_simple_flag_experiment_allocation_v2_fallthrough() ->
    #{
        <<"clientSide">> => false,
        <<"debugEventsUntilDate">> => null,
        <<"deleted">> => false,
        <<"fallthrough">> => #{<<"rollout">> => #{
            <<"kind">> => <<"experiment">>,
            <<"seed">>  => 61,
            <<"variations">> => [
                #{
                    <<"variation">> => 0,
                    <<"weight">> => 10000
                }
            ]
        }},
        <<"key">> => <<"abc">>,
        <<"offVariation">> => 1,
        <<"on">> => true,
        <<"prerequisites">> => [],
        <<"rules">> => [],
        <<"salt">> => <<"d0888ec5921e45c7af5bc10b47b033ba">>,
        <<"sel">> => <<"8b4d79c59adb4df492ebea0bf65dfd4c">>,
        <<"targets">> => [],
        <<"trackEvents">> => false,
        <<"trackEventsFallthrough">> => false,
        <<"variations">> => [true,false],
        <<"version">> => 5
    }.

get_simple_flag_experiment_allocation_v2_rule() ->
    #{
        <<"clientSide">> => false,
        <<"debugEventsUntilDate">> => null,
        <<"deleted">> => false,
        <<"fallthrough">> => #{<<"variation">> => 0},
        <<"key">> => <<"abc">>,
        <<"offVariation">> => 1,
        <<"on">> => true,
        <<"prerequisites">> => [],
        <<"rules">> => [#{
            <<"clauses">> => [],
            <<"id">> => <<"12345">>,
            <<"variation">> => 0,
            <<"trackEvents">> => false,
            <<"rollout">> => #{
                <<"kind">> => <<"experiment">>,
                <<"seed">>  => 61,
                <<"variations">> => [
                    #{
                        <<"variation">> => 0,
                        <<"weight">> => 10000
                    }
                ]
            }
        }],
        <<"salt">> => <<"d0888ec5921e45c7af5bc10b47b033ba">>,
        <<"sel">> => <<"8b4d79c59adb4df492ebea0bf65dfd4c">>,
        <<"targets">> => [],
        <<"trackEvents">> => false,
        <<"trackEventsFallthrough">> => true,
        <<"variations">> => [true,false],
        <<"version">> => 5
    }.

get_simple_flag_debug(TrackEvents) ->
    % Now + 30 secs
    DebugDate = erlang:system_time(milli_seconds) + 30000,
    #{
        <<"clientSide">> => false,
        <<"debugEventsUntilDate">> => DebugDate,
        <<"deleted">> => false,
        <<"fallthrough">> => #{<<"variation">> => 0},
        <<"key">> => <<"abc">>,
        <<"offVariation">> => 1,
        <<"on">> => true,
        <<"prerequisites">> => [],
        <<"rules">> => [],
        <<"salt">> => <<"d0888ec5921e45c7af5bc10b47b033ba">>,
        <<"sel">> => <<"8b4d79c59adb4df492ebea0bf65dfd4c">>,
        <<"targets">> => [],
        <<"trackEvents">> => TrackEvents,
        <<"trackEventsFallthrough">> => false,
        <<"variations">> => [true,false],
        <<"version">> => 5
    }.

send_await_events(Events, Options) ->
    send_await_events(Events, Options, default).

send_await_events(Events, Options, Tag) ->
    register_event_forwarding_process(),
    IncludeReasons = maps:get(include_reasons, Options, false),
    Flush = maps:get(flush, Options, false),
    [ok = ldclient_event_server:add_event(Tag, E, #{include_reasons => IncludeReasons}) || E <- Events],
    ok = if Flush -> ldclient_event_server:flush(Tag); true -> ok end,
    receive_events().

await_events() ->
    register_event_forwarding_process(),
    receive_events().

receive_events() ->
    {Ok, ActualEventsBin, PayloadId} = receive
        {EventsReceived, PayloadIdReceived} ->
            {ok, EventsReceived, PayloadIdReceived}
        after 2000 ->
            {error, <<>>, <<>>}
    end,
    ok = Ok,
    true = is_binary(ActualEventsBin),
    true = is_binary(PayloadId),
    true = uuid:is_v4(PayloadId),
    ActualEvents = jsx:decode(ActualEventsBin, [return_maps]),
    true = is_list(ActualEvents),
    {ActualEvents, PayloadId}.

register_event_forwarding_process() ->
    TestPid = self(),
    ErPid = spawn(fun() -> receive ErEvents -> TestPid ! ErEvents end end),
    true = register(ldclient_test_events, ErPid).


%%====================================================================
%% Tests
%%====================================================================

add_flag_eval_events_flush_with_track(_) ->
    FlagBin = get_simple_flag_track(),
    Flag = ldclient_flag:new(FlagBin),
    Event = ldclient_event:new_flag_eval(
        5,
        <<"variation-value-5">>,
        <<"default-value">>,
        ldclient_context:new_from_user(#{key => <<"12345-track">>, first_name => <<"Tester">>, last_name => <<"Testerson">>}),
        target_match,
        Flag
    ),
    Events = [Event],
    {ActualEvents, _} = send_await_events(Events, #{flush => true, include_reasons => true}),
    [
        #{
            <<"features">> := #{
                <<"abc">> := #{
                    <<"counters">> := [
                        #{
                            <<"count">> := 1,
                            <<"value">> := <<"variation-value-5">>,
                            <<"variation">> := 5,
                            <<"version">> := 5
                        }
                    ],
                    <<"default">> := <<"default-value">>
                }
            },
            <<"kind">> := <<"summary">>,
            <<"startDate">> := _,
            <<"endDate">> := _
        },
        #{
            <<"kind">> := <<"index">>,
            <<"context">> :=
                #{
                    <<"firstName">> := <<"Tester">>,
                    <<"key">> := <<"12345-track">>,
                    <<"kind">> := <<"user">>,
                    <<"lastName">> := <<"Testerson">>
                },
            <<"creationDate">> := _
        },
        #{
            <<"kind">> := <<"feature">>,
            <<"key">> := <<"abc">>,
            <<"default">> := <<"default-value">>,
            <<"reason">> := #{<<"kind">> := <<"TARGET_MATCH">>},
            <<"value">> := <<"variation-value-5">>,
            <<"variation">> := 5,
            <<"version">> := 5,
            <<"creationDate">> := _,
            <<"context">> :=
                #{
                    <<"firstName">> := <<"Tester">>,
                    <<"key">> := <<"12345-track">>,
                    <<"kind">> := <<"user">>,
                    <<"lastName">> := <<"Testerson">>
                }
        }
    ] = ActualEvents.

add_flag_eval_events_flush_with_track_no_reasons(_) ->
    FlagBin = get_simple_flag_track(),
    Flag = ldclient_flag:new(FlagBin),
    Event = ldclient_event:new_flag_eval(
        5,
        <<"variation-value-5">>,
        <<"default-value">>,
        ldclient_context:new_from_user(#{key => <<"12345-track-no-reasons">>, first_name => <<"Tester">>, last_name => <<"Testerson">>}),
        target_match,
        Flag
    ),
    Events = [Event],
    {ActualEvents, _} = send_await_events(Events, #{flush => true, include_reasons => false}),
    [
        #{
            <<"features">> := #{
                <<"abc">> := #{
                    <<"counters">> := [
                        #{
                            <<"count">> := 1,
                            <<"value">> := <<"variation-value-5">>,
                            <<"variation">> := 5,
                            <<"version">> := 5
                        }
                    ],
                    <<"default">> := <<"default-value">>
                }
            },
            <<"kind">> := <<"summary">>,
            <<"startDate">> := _,
            <<"endDate">> := _
        },
        #{
            <<"kind">> := <<"index">>,
            <<"context">> :=
            #{
                <<"firstName">> := <<"Tester">>,
                <<"key">> := <<"12345-track-no-reasons">>,
                <<"kind">> := <<"user">>,
                <<"lastName">> := <<"Testerson">>
            },
            <<"creationDate">> := _
        },
        #{
            <<"kind">> := <<"feature">>,
            <<"key">> := <<"abc">>,
            <<"default">> := <<"default-value">>,
            <<"value">> := <<"variation-value-5">>,
            <<"variation">> := 5,
            <<"version">> := 5,
            <<"creationDate">> := _,
            <<"context">> :=
            #{
                <<"firstName">> := <<"Tester">>,
                <<"key">> := <<"12345-track-no-reasons">>,
                <<"kind">> := <<"user">>,
                <<"lastName">> := <<"Testerson">>
            }
        }
    ] = ActualEvents.

add_flag_eval_events_flush_with_track_experimentation_rule(_) ->
    FlagBin = get_simple_flag_experimentation_rule(),
    Flag = ldclient_flag:new(FlagBin),
    Event = ldclient_event:new_flag_eval(
        5,
        <<"variation-value-5">>,
        <<"default-value">>,
        ldclient_context:new_from_user(#{key => <<"12345-track-experimentation-rule">>, first_name => <<"Tester">>, last_name => <<"Testerson">>}),
        {rule_match, 0, <<"12345">>},
        Flag
    ),
    Events = [Event],
    {ActualEvents, _} = send_await_events(Events, #{flush => true, include_reasons => false}),
    [
        #{
            <<"features">> := #{
                <<"abc">> := #{
                    <<"counters">> := [
                        #{
                            <<"count">> := 1,
                            <<"value">> := <<"variation-value-5">>,
                            <<"variation">> := 5,
                            <<"version">> := 5
                        }
                    ],
                    <<"default">> := <<"default-value">>
                }
            },
            <<"kind">> := <<"summary">>,
            <<"startDate">> := _,
            <<"endDate">> := _
        },
        #{
            <<"kind">> := <<"index">>,
            <<"context">> :=
            #{
                <<"firstName">> := <<"Tester">>,
                <<"key">> := <<"12345-track-experimentation-rule">>,
                <<"kind">> := <<"user">>,
                <<"lastName">> := <<"Testerson">>
            },
            <<"creationDate">> := _
        },
        #{
            <<"kind">> := <<"feature">>,
            <<"key">> := <<"abc">>,
            <<"default">> := <<"default-value">>,
            <<"reason">> := #{<<"kind">> := <<"RULE_MATCH">>, <<"ruleId">> := <<"12345">>, <<"ruleIndex">> := 0},
            <<"value">> := <<"variation-value-5">>,
            <<"variation">> := 5,
            <<"version">> := 5,
            <<"creationDate">> := _,
            <<"context">> :=
            #{
                <<"firstName">> := <<"Tester">>,
                <<"key">> := <<"12345-track-experimentation-rule">>,
                <<"kind">> := <<"user">>,
                <<"lastName">> := <<"Testerson">>
            }
        }
    ] = ActualEvents.

add_flag_eval_events_flush_with_track_experimentation_fallthrough(_) ->
    FlagBin = get_simple_flag_experimentation_fallthrough(),
    Flag = ldclient_flag:new(FlagBin),
    Event = ldclient_event:new_flag_eval(
        5,
        <<"variation-value-5">>,
        <<"default-value">>,
        ldclient_context:new_from_user(#{key => <<"12345-track-experimentation-fallthrough">>, first_name => <<"Tester">>, last_name => <<"Testerson">>}),
        fallthrough,
        Flag
    ),
    Events = [Event],
    {ActualEvents, _} = send_await_events(Events, #{flush => true, include_reasons => false}),
    [
        #{
            <<"features">> := #{
                <<"abc">> := #{
                    <<"counters">> := [
                        #{
                            <<"count">> := 1,
                            <<"value">> := <<"variation-value-5">>,
                            <<"variation">> := 5,
                            <<"version">> := 5
                        }
                    ],
                    <<"default">> := <<"default-value">>
                }
            },
            <<"kind">> := <<"summary">>,
            <<"startDate">> := _,
            <<"endDate">> := _
        },
        #{
            <<"kind">> := <<"index">>,
            <<"context">> :=
            #{
                <<"firstName">> := <<"Tester">>,
                <<"key">> := <<"12345-track-experimentation-fallthrough">>,
                <<"kind">> := <<"user">>,
                <<"lastName">> := <<"Testerson">>
            },
            <<"creationDate">> := _
        },
        #{
            <<"kind">> := <<"feature">>,
            <<"key">> := <<"abc">>,
            <<"default">> := <<"default-value">>,
            <<"reason">> := #{<<"kind">> := <<"FALLTHROUGH">>},
            <<"value">> := <<"variation-value-5">>,
            <<"variation">> := 5,
            <<"version">> := 5,
            <<"creationDate">> := _,
            <<"context">> :=
            #{
                <<"firstName">> := <<"Tester">>,
                <<"key">> := <<"12345-track-experimentation-fallthrough">>,
                <<"kind">> := <<"user">>,
                <<"lastName">> := <<"Testerson">>
            }
        }
    ] = ActualEvents.

add_flag_eval_events_flush_no_track(_) ->
    FlagBin = get_simple_flag_no_track(),
    Flag = ldclient_flag:new(FlagBin),
    Event = ldclient_event:new_flag_eval(
        5,
        <<"variation-value-5">>,
        <<"default-value">>,
        ldclient_context:new_from_user(#{key => <<"12345-no-track">>, first_name => <<"Tester">>, last_name => <<"Testerson">>}),
        target_match,
        Flag
    ),
    Events = [Event],
    {ActualEvents, _} = send_await_events(Events, #{flush => true, include_reasons => true}),
    [
        #{
            <<"features">> := #{
                <<"abc">> := #{
                    <<"counters">> := [
                        #{
                            <<"count">> := 1,
                            <<"value">> := <<"variation-value-5">>,
                            <<"variation">> := 5,
                            <<"version">> := 5
                        }
                    ],
                    <<"default">> := <<"default-value">>
                }
            },
            <<"kind">> := <<"summary">>,
            <<"startDate">> := _,
            <<"endDate">> := _
        },
        #{
            <<"kind">> := <<"index">>,
            <<"context">> :=
            #{
                <<"firstName">> := <<"Tester">>,
                <<"key">> := <<"12345-no-track">>,
                <<"kind">> := <<"user">>,
                <<"lastName">> := <<"Testerson">>
            },
            <<"creationDate">> := _
        }
    ] = ActualEvents,
    % Evaluate flag for same user
    Event2 = ldclient_event:new_flag_eval(
        5,
        <<"variation-value-5">>,
        <<"default-value">>,
        ldclient_context:new_from_user(#{key => <<"12345-no-track">>, first_name => <<"Tester">>, last_name => <<"Testerson">>}),
        target_match,
        Flag
    ),
    Events2 = [Event2],
    {ActualEvents2, _} = send_await_events(Events2, #{flush => true}),
    % No index event this time due to users LRU cache
    [
        #{
            <<"features">> := #{
                <<"abc">> := #{
                    <<"counters">> := [
                        #{
                            <<"count">> := 1,
                            <<"value">> := <<"variation-value-5">>,
                            <<"variation">> := 5,
                            <<"version">> := 5
                        }
                    ],
                    <<"default">> := <<"default-value">>
                }
            },
            <<"kind">> := <<"summary">>,
            <<"startDate">> := _,
            <<"endDate">> := _
        }
    ] = ActualEvents2.

add_flag_eval_events_with_debug(_) ->
    FlagBin = get_simple_flag_debug(false),
    Flag = ldclient_flag:new(FlagBin),
    Event = ldclient_event:new_flag_eval(
        5,
        <<"variation-value-5">>,
        <<"default-value">>,
        ldclient_context:new_from_user(#{key => <<"12345-debug">>, first_name => <<"Tester">>, last_name => <<"Testerson">>}),
        target_match,
        Flag
    ),
    Events = [Event],
    {ActualEvents, _} = send_await_events(Events, #{flush => true}),
    [
        #{
            <<"features">> := #{
                <<"abc">> := #{
                    <<"counters">> := [
                        #{
                            <<"count">> := 1,
                            <<"value">> := <<"variation-value-5">>,
                            <<"variation">> := 5,
                            <<"version">> := 5
                        }
                    ],
                    <<"default">> := <<"default-value">>
                }
            },
            <<"kind">> := <<"summary">>,
            <<"startDate">> := _,
            <<"endDate">> := _
        },
        #{
            <<"kind">> := <<"index">>,
            <<"context">> :=
            #{
                <<"firstName">> := <<"Tester">>,
                <<"key">> := <<"12345-debug">>,
                <<"kind">> := <<"user">>,
                <<"lastName">> := <<"Testerson">>
            },
            <<"creationDate">> := _
        },
        #{
            <<"kind">> := <<"debug">>,
            <<"key">> := <<"abc">>,
            <<"default">> := <<"default-value">>,
            % The reason should only be included with trackEvents (flag or rule), or if with_reason is specified.
            %<<"reason">> := #{<<"kind">> := <<"TARGET_MATCH">>},
            <<"value">> := <<"variation-value-5">>,
            <<"variation">> := 5,
            <<"version">> := 5,
            <<"creationDate">> := _,
            <<"context">> :=
            #{
                <<"firstName">> := <<"Tester">>,
                <<"key">> := <<"12345-debug">>,
                <<"kind">> := <<"user">>,
                <<"lastName">> := <<"Testerson">>
            }
        }
    ] = ActualEvents.

add_flag_eval_events_with_debug_track_events(_) ->
    FlagBin = get_simple_flag_debug(true),
    Flag = ldclient_flag:new(FlagBin),
    Event = ldclient_event:new_flag_eval(
        5,
        <<"variation-value-5">>,
        <<"default-value">>,
        ldclient_context:new_from_user(#{key => <<"12345-debug">>, first_name => <<"Tester">>, last_name => <<"Testerson">>}),
        target_match,
        Flag
    ),
    Events = [Event],
    {ActualEvents, _} = send_await_events(Events, #{flush => true}),
    [
        #{
            <<"features">> := #{
                <<"abc">> := #{
                    <<"counters">> := [
                        #{
                            <<"count">> := 1,
                            <<"value">> := <<"variation-value-5">>,
                            <<"variation">> := 5,
                            <<"version">> := 5
                        }
                    ],
                    <<"default">> := <<"default-value">>
                }
            },
            <<"kind">> := <<"summary">>,
            <<"startDate">> := _,
            <<"endDate">> := _
        },
        #{
            <<"kind">> := <<"index">>,
            <<"context">> :=
            #{
                <<"firstName">> := <<"Tester">>,
                <<"key">> := <<"12345-debug">>,
                <<"kind">> := <<"user">>,
                <<"lastName">> := <<"Testerson">>
            },
            <<"creationDate">> := _
        },
        #{
            <<"kind">> := <<"debug">>,
            <<"key">> := <<"abc">>,
            <<"default">> := <<"default-value">>,
            <<"reason">> := #{<<"kind">> := <<"TARGET_MATCH">>},
            <<"value">> := <<"variation-value-5">>,
            <<"variation">> := 5,
            <<"version">> := 5,
            <<"creationDate">> := _,
            <<"contextKeys">> := #{<<"user">> := <<"12345-debug">>}
        }
    ] = ActualEvents.

anonymous_request(Key) ->
    ldclient_context:new_from_map(#{kind => <<"request">>, key => Key, anonymous => true}).

omit_anonymous_before_indexing(_) ->
    Account = ldclient_context:new(<<"a">>, <<"account">>),
    Flag = ldclient_flag:new(get_simple_flag_track()),
    Events = [ldclient_event:new_flag_eval(0, true, false,
        ldclient_context:new_multi_from([Account, anonymous_request(Key)]), target_match, Flag)
        || Key <- [<<"req-1">>, <<"req-2">>]],
    {Actual, _} = send_await_events(Events, #{flush => true}, omit),
    [
        #{<<"kind">> := <<"summary">>, <<"features">> := #{<<"abc">> := #{
            <<"counters">> := [#{<<"count">> := 2}], <<"contextKinds">> := Kinds}}},
        #{<<"kind">> := <<"index">>, <<"context">> := Indexed},
        #{<<"kind">> := <<"feature">>, <<"context">> := #{<<"request">> := #{<<"key">> := <<"req-1">>}}},
        #{<<"kind">> := <<"feature">>, <<"context">> := #{<<"request">> := #{<<"key">> := <<"req-2">>}}}
    ] = Actual,
    [<<"account">>, <<"request">>] = lists:sort(Kinds),
    #{<<"kind">> := <<"account">>, <<"key">> := <<"a">>} = Indexed,
    false = maps:is_key(<<"request">>, Indexed).

omit_anonymous_from_identify(_) ->
    Account = ldclient_context:new(<<"b">>, <<"account">>),
    Site = ldclient_context:new(<<"us1">>, <<"site">>),
    First = ldclient_context:new_multi_from([Account, Site, anonymous_request(<<"req-3">>)]),
    Second = ldclient_context:new_multi_from([Account, Site, anonymous_request(<<"req-4">>)]),
    Events = [ldclient_event:new_identify(First), ldclient_event:new_custom(<<"click">>, Second, undefined)],
    {Actual, _} = send_await_events(Events, #{flush => true}, omit),
    %% The identify must prime the filtered cache key so the custom event needs no index.
    [
        #{<<"kind">> := <<"identify">>, <<"context">> := Identified},
        #{<<"kind">> := <<"custom">>, <<"context">> := #{<<"request">> := #{<<"key">> := <<"req-4">>}}}
    ] = Actual,
    #{<<"kind">> := <<"multi">>, <<"account">> := #{<<"key">> := <<"b">>},
        <<"site">> := #{<<"key">> := <<"us1">>}} = Identified,
    false = maps:is_key(<<"request">>, Identified).

omit_all_anonymous_contexts(_) ->
    Single = anonymous_request(<<"req-5">>),
    Multi = ldclient_context:new_multi_from([Single, ldclient_context:set(anonymous, true,
        ldclient_context:new(<<"m">>, <<"message">>))]),
    Events = [ldclient_event:new_custom(<<"one">>, Single, undefined),
              ldclient_event:new_custom(<<"two">>, Multi, undefined),
              ldclient_event:new_identify(Single), ldclient_event:new_identify(Multi)],
    {Actual, _} = send_await_events(Events, #{flush => true}, omit),
    [#{<<"kind">> := <<"custom">>}, #{<<"kind">> := <<"custom">>}] = Actual.

omit_anonymous_disabled_by_default(_) ->
    Context = ldclient_context:new_multi_from([ldclient_context:new(<<"c">>, <<"account">>),
        anonymous_request(<<"req-6">>)]),
    {Actual, _} = send_await_events([ldclient_event:new_custom(<<"three">>, Context, undefined)],
        #{flush => true}),
    [#{<<"kind">> := <<"index">>, <<"context">> := Indexed}, #{<<"kind">> := <<"custom">>}] = Actual,
    #{<<"kind">> := <<"multi">>, <<"account">> := _, <<"request">> := _} = Indexed.

omit_anonymous_keeps_feature_and_summary(_) ->
    Flag = ldclient_flag:new(get_simple_flag_track()),
    Event = ldclient_event:new_flag_eval(0, true, false, anonymous_request(<<"req-7">>), target_match, Flag),
    {Actual, _} = send_await_events([Event], #{flush => true}, omit),
    %% No index event, but evaluation and summary data still carry the anonymous context.
    [
        #{<<"kind">> := <<"summary">>, <<"features">> := #{<<"abc">> := #{
            <<"counters">> := [#{<<"count">> := 1}], <<"contextKinds">> := [<<"request">>]}}},
        #{<<"kind">> := <<"feature">>, <<"context">> := #{<<"kind">> := <<"request">>, <<"key">> := <<"req-7">>}}
    ] = Actual.

omit_anonymous_keeps_non_anonymous(_) ->
    Single = ldclient_context:new(<<"d">>, <<"account">>),
    Multi = ldclient_context:new_multi_from([ldclient_context:new(<<"e">>, <<"account">>),
        ldclient_context:new(<<"us2">>, <<"site">>)]),
    Events = [ldclient_event:new_custom(<<"four">>, Single, undefined),
              ldclient_event:new_custom(<<"five">>, Multi, undefined),
              ldclient_event:new_identify(ldclient_context:new(<<"f">>, <<"account">>))],
    {Actual, _} = send_await_events(Events, #{flush => true}, omit),
    [
        #{<<"kind">> := <<"index">>, <<"context">> := #{<<"kind">> := <<"account">>, <<"key">> := <<"d">>}},
        #{<<"kind">> := <<"custom">>, <<"key">> := <<"four">>},
        #{<<"kind">> := <<"index">>, <<"context">> := #{<<"kind">> := <<"multi">>,
            <<"account">> := #{<<"key">> := <<"e">>}, <<"site">> := #{<<"key">> := <<"us2">>}}},
        #{<<"kind">> := <<"custom">>, <<"key">> := <<"five">>},
        #{<<"kind">> := <<"identify">>, <<"context">> := #{<<"kind">> := <<"account">>, <<"key">> := <<"f">>}}
    ] = Actual.

omit_anonymous_invalid_option_uses_default(_) ->
    %% A non-boolean option must not crash the event server; it behaves as false.
    Context = ldclient_context:new_multi_from([ldclient_context:new(<<"g">>, <<"account">>),
        anonymous_request(<<"req-8">>)]),
    Events = [ldclient_event:new_custom(<<"six">>, Context, undefined), ldclient_event:new_identify(Context)],
    {Actual, _} = send_await_events(Events, #{flush => true}, omit_invalid),
    [
        #{<<"kind">> := <<"index">>, <<"context">> := #{<<"request">> := _}},
        #{<<"kind">> := <<"custom">>},
        #{<<"kind">> := <<"identify">>, <<"context">> := #{<<"request">> := _}}
    ] = Actual.

add_identify_events(_) ->
    Event1 = ldclient_event:new_identify(ldclient_context:new_from_user(
        #{key => <<"12345">>, first_name => <<"Tester">>, last_name => <<"Testerson">>})),
    Event2 = ldclient_event:new_identify(ldclient_context:new_from_user(
        #{key => <<"abcde">>, first_name => <<"Tester">>, last_name => <<"Testerson">>})),
    Events = [Event1, Event2],
    {ActualEvents, _} = send_await_events(Events, #{flush => true}),
    [
        #{
            <<"kind">> := <<"identify">>,
            <<"context">> :=
            #{
                <<"firstName">> := <<"Tester">>,
                <<"key">> := <<"12345">>,
                <<"kind">> := <<"user">>,
                <<"lastName">> := <<"Testerson">>
            },
            <<"creationDate">> := _
        },
        #{
            <<"kind">> := <<"identify">>,
            <<"context">> :=
            #{
                <<"firstName">> := <<"Tester">>,
                <<"key">> := <<"abcde">>,
                <<"kind">> := <<"user">>,
                <<"lastName">> := <<"Testerson">>
            },
            <<"creationDate">> := _
        }
    ] = ActualEvents.

add_custom_events(_) ->
    Event1 = ldclient_event:new_custom(<<"event-foo">>,
        ldclient_context:new_from_user(#{key => <<"123456">>, first_name => <<"Tester">>, last_name => <<"Testerson">>})
        , #{k1 => <<"v1">>}),
    Event2 = ldclient_event:new_custom(<<"event-bar">>,
        ldclient_context:new_from_user(#{key => <<"abcdef">>, first_name => <<"Tester">>, last_name => <<"Testerson">>})
        , #{k2 => <<"v2">>}),
    Event3 = ldclient_event:new_custom(<<"event-baz">>,
        ldclient_context:new_from_user(#{key => <<"987656">>, first_name => <<"Tester">>, last_name => <<"Testerson">>})
        , #{k3 => <<"v3">>}, 123),
    Events = [Event1, Event2, Event3],
    {ActualEvents, _} = send_await_events(Events, #{flush => true}),
    [
        #{
            <<"kind">> := <<"index">>,
            <<"context">> := #{<<"key">> := <<"123456">>, <<"kind">> := <<"user">>, <<"firstName">> := <<"Tester">>, <<"lastName">> := <<"Testerson">>},
            <<"creationDate">> := _
        },
        #{
            <<"key">> := <<"event-foo">>,
            <<"kind">> := <<"custom">>,
            <<"context">> := #{<<"key">> := <<"123456">>, <<"kind">> := <<"user">>, <<"firstName">> := <<"Tester">>, <<"lastName">> := <<"Testerson">>},
            <<"data">> := #{<<"k1">> := <<"v1">>},
            <<"creationDate">> := _
        },
        #{
            <<"kind">> := <<"index">>,
            <<"context">> := #{<<"key">> := <<"abcdef">>, <<"kind">> := <<"user">>, <<"firstName">> := <<"Tester">>, <<"lastName">> := <<"Testerson">>},
            <<"creationDate">> := _
        },
        #{
            <<"key">> := <<"event-bar">>,
            <<"kind">> := <<"custom">>,
            <<"context">> := #{<<"key">> := <<"abcdef">>, <<"kind">> := <<"user">>, <<"firstName">> := <<"Tester">>, <<"lastName">> := <<"Testerson">>},
            <<"data">> := #{<<"k2">> := <<"v2">>},
            <<"creationDate">> := _
        },
        #{
            <<"kind">> := <<"index">>,
            <<"context">> := #{<<"key">> := <<"987656">>, <<"kind">> := <<"user">>, <<"firstName">> := <<"Tester">>, <<"lastName">> := <<"Testerson">>},
            <<"creationDate">> := _
        },
        #{
            <<"key">> := <<"event-baz">>,
            <<"kind">> := <<"custom">>,
            <<"context">> := #{<<"key">> := <<"987656">>, <<"kind">> := <<"user">>, <<"firstName">> := <<"Tester">>, <<"lastName">> := <<"Testerson">>},
            <<"data">> := #{<<"k3">> := <<"v3">>},
            <<"metricValue">> := 123,
            <<"creationDate">> := _
        }
    ] = ActualEvents.

add_custom_events_redacts_anonymous_context(_) ->
    %% Single-kind anonymous context: every optional attribute (built-in name and
    %% custom attributes) must be redacted from the custom event context.
    AnonContext =
        ldclient_context:set(name, <<"the-name">>,
        ldclient_context:set(anonymous, true,
        ldclient_context:set(<<"user">>, <<"setup">>, <<"a-setup">>,
            ldclient_context:new(<<"anon-key">>, <<"user">>)))),
    Event1 = ldclient_event:new_custom(<<"event-anon">>, AnonContext, #{k1 => <<"v1">>}),
    %% Multi-kind context: only the anonymous kind (user) is redacted; the
    %% non-anonymous kind (org) is left intact.
    MultiContext = ldclient_context:new_multi_from([
        ldclient_context:set(<<"user">>, <<"setup">>, <<"a-setup">>,
            ldclient_context:set(anonymous, true,
                ldclient_context:new(<<"user-key">>, <<"user">>))),
        ldclient_context:set(<<"org">>, <<"orgAttr">>, <<"orgValue">>,
            ldclient_context:new(<<"org-key">>, <<"org">>))
    ]),
    Event2 = ldclient_event:new_custom(<<"event-multi">>, MultiContext, #{k2 => <<"v2">>}),
    {ActualEvents, _} = send_await_events([Event1, Event2], #{flush => true}),
    [
        #{<<"kind">> := <<"index">>, <<"creationDate">> := _},
        #{
            <<"key">> := <<"event-anon">>,
            <<"kind">> := <<"custom">>,
            <<"data">> := #{<<"k1">> := <<"v1">>},
            <<"context">> := #{
                <<"key">> := <<"anon-key">>,
                <<"kind">> := <<"user">>,
                <<"anonymous">> := true,
                <<"_meta">> := #{<<"redactedAttributes">> := Redacted1}
            } = SingleContext,
            <<"creationDate">> := _
        },
        #{<<"kind">> := <<"index">>, <<"creationDate">> := _},
        #{
            <<"key">> := <<"event-multi">>,
            <<"kind">> := <<"custom">>,
            <<"data">> := #{<<"k2">> := <<"v2">>},
            <<"context">> := #{
                <<"kind">> := <<"multi">>,
                <<"user">> := #{
                    <<"key">> := <<"user-key">>,
                    <<"anonymous">> := true,
                    <<"_meta">> := #{<<"redactedAttributes">> := Redacted2}
                } = MultiUserContext,
                <<"org">> := #{
                    <<"key">> := <<"org-key">>,
                    <<"orgAttr">> := <<"orgValue">>
                } = MultiOrgContext
            },
            <<"creationDate">> := _
        }
    ] = ActualEvents,
    %% Single-kind: name + setup redacted, and nothing else remains besides
    %% key/kind/anonymous/_meta.
    [<<"name">>, <<"setup">>] = lists:sort(Redacted1),
    4 = map_size(SingleContext),
    %% Multi-kind anonymous user kind: only setup redacted; key/anonymous/_meta remain.
    [<<"setup">>] = lists:sort(Redacted2),
    3 = map_size(MultiUserContext),
    %% Multi-kind non-anonymous org kind is untouched (no _meta, attribute intact).
    2 = map_size(MultiOrgContext).

auto_flush(_) ->
    Event1 = ldclient_event:new_identify(
        ldclient_context:new_from_user(#{key => <<"12345">>, first_name => <<"Tester">>, last_name => <<"Testerson">>})),
    Event2 = ldclient_event:new_identify(
        ldclient_context:new_from_user(#{key => <<"abcde">>, first_name => <<"Tester">>, last_name => <<"Testerson">>})),
    Events = [Event1, Event2],
    {ActualEvents, _} = send_await_events(Events, #{flush => false}, another1),
    [
        #{
            <<"kind">> := <<"identify">>,
            <<"context">> := #{<<"key">> := <<"12345">>, <<"kind">> := <<"user">>, <<"firstName">> := <<"Tester">>, <<"lastName">> := <<"Testerson">>},
            <<"creationDate">> := _
        },
        #{
            <<"kind">> := <<"identify">>,
            <<"context">> := #{<<"key">> := <<"abcde">>, <<"kind">> := <<"user">>, <<"firstName">> := <<"Tester">>, <<"lastName">> := <<"Testerson">>},
            <<"creationDate">> := _
        }
    ] = ActualEvents.

exceed_capacity(_) ->
    Event1 = ldclient_event:new_identify(ldclient_context:new_from_user(#{key => <<"foo">>, first_name => <<"Tester">>, last_name => <<"Testerson">>})),
    Event2 = ldclient_event:new_identify(ldclient_context:new_from_user(#{key => <<"bar">>, first_name => <<"Tester">>, last_name => <<"Testerson">>})),
    Event3 = ldclient_event:new_identify(ldclient_context:new_from_user(#{key => <<"baz">>, first_name => <<"Tester">>, last_name => <<"Testerson">>})),
    Events = [Event1, Event2, Event3],
    {ActualEvents, _} = send_await_events(Events, #{flush => true}, another1),
    [
        #{
            <<"kind">> := <<"identify">>,
            <<"context">> := #{<<"key">> := <<"foo">>, <<"kind">> := <<"user">>, <<"firstName">> := <<"Tester">>, <<"lastName">> := <<"Testerson">>},
            <<"creationDate">> := _
        },
        #{
            <<"kind">> := <<"identify">>,
            <<"context">> := #{<<"key">> := <<"bar">>, <<"kind">> := <<"user">>, <<"firstName">> := <<"Tester">>, <<"lastName">> := <<"Testerson">>},
            <<"creationDate">> := _
        }
    ] = ActualEvents.

fail_and_retry(_) ->
    Event1 = ldclient_event:new_identify(ldclient_context:new_from_user(#{key => <<"foo">>, first_name => <<"Tester">>, last_name => <<"Testerson">>})),
    Event2 = ldclient_event:new_identify(ldclient_context:new_from_user(#{key => <<"bar">>, first_name => <<"Tester">>, last_name => <<"Testerson">>})),
    Events = [Event1, Event2],
    % Await and match events and payload ID (first try)
    {ActualEvents, PayloadId} = send_await_events(Events, #{flush => true}, failer),
    [
        #{
            <<"kind">> := <<"identify">>,
            <<"context">> := #{<<"key">> := <<"foo">>, <<"kind">> := <<"user">>, <<"firstName">> := <<"Tester">>, <<"lastName">> := <<"Testerson">>},
            <<"creationDate">> := _
        },
        #{
            <<"kind">> := <<"identify">>,
            <<"context">> := #{<<"key">> := <<"bar">>, <<"kind">> := <<"user">>, <<"firstName">> := <<"Tester">>, <<"lastName">> := <<"Testerson">>},
            <<"creationDate">> := _
        }
    ] = ActualEvents,
    % Await and match same events and payload ID the 2nd time (on retry)
    {ActualEvents, PayloadId} = await_events().

payload_id_differs(_) ->
    Event1 = ldclient_event:new_identify(ldclient_context:new_from_user(#{key => <<"foo">>, first_name => <<"Tester">>, last_name => <<"Testerson">>})),
    % Await and match events and payload ID (first try)
    {ActualEvents1, PayloadId1} = send_await_events([Event1], #{flush => true}),
    [
        #{
            <<"kind">> := <<"identify">>,
            <<"context">> := #{<<"key">> := <<"foo">>, <<"kind">> := <<"user">>, <<"firstName">> := <<"Tester">>, <<"lastName">> := <<"Testerson">>},
            <<"creationDate">> := _
        }
    ] = ActualEvents1,
    Event2 = ldclient_event:new_identify(ldclient_context:new_from_user(#{key => <<"bar">>, first_name => <<"Tester">>, last_name => <<"Testerson">>})),
    {ActualEvents2, PayloadId2} = send_await_events([Event2], #{flush => true}),
    [
        #{
            <<"kind">> := <<"identify">>,
            <<"context">> := #{<<"key">> := <<"bar">>, <<"kind">> := <<"user">>, <<"firstName">> := <<"Tester">>, <<"lastName">> := <<"Testerson">>},
            <<"creationDate">> := _
        }
    ] = ActualEvents2,
    false = PayloadId1 =:= PayloadId2.

add_flag_eval_events_flush_in_experiment_fallthrough(_) ->
    FlagBin = get_simple_flag_experiment_allocation_v2_fallthrough(),
    Flag = ldclient_flag:new(FlagBin),
    Event = ldclient_event:new_flag_eval(
        0,
        <<"a">>,
        <<"default-value">>,
        #{key => <<"experiment-fallthrough">>, kind => <<"user">>},
        {fallthrough, in_experiment},
        Flag
    ),
    Events = [Event],
    {ActualEvents, _} = send_await_events(Events, #{flush => true, include_reasons => true}),
    [
        #{
            <<"features">> := #{
                <<"abc">> := #{
                    <<"counters">> := [
                        #{
                            <<"count">> := 1,
                            <<"value">> := <<"a">>,
                            <<"variation">> := 0,
                            <<"version">> := 5
                        }
                    ],
                    <<"default">> := <<"default-value">>
                }
            },
            <<"kind">> := <<"summary">>,
            <<"startDate">> := _,
            <<"endDate">> := _
        },
        #{
            <<"kind">> := <<"index">>,
            <<"context">> := #{<<"key">> := <<"experiment-fallthrough">>, <<"kind">> := <<"user">>},
            <<"creationDate">> := _
        },
        #{
            <<"kind">> := <<"feature">>,
            <<"key">> := <<"abc">>,
            <<"default">> := <<"default-value">>,
            <<"reason">> := #{<<"kind">> := <<"FALLTHROUGH">>, <<"inExperiment">> := true},
            <<"context">> := #{<<"key">> := <<"experiment-fallthrough">>, <<"kind">> := <<"user">>},
            <<"value">> := <<"a">>,
            <<"variation">> := 0,
            <<"version">> := 5,
            <<"creationDate">> := _
        }
    ] = ActualEvents.

add_flag_eval_events_flush_in_experiment_rule_match(_) ->
    FlagBin = get_simple_flag_experiment_allocation_v2_rule(),
    Flag = ldclient_flag:new(FlagBin),
    Event = ldclient_event:new_flag_eval(
        0,
        <<"a">>,
        <<"default-value">>,
        #{key => <<"experiment-rule">>, kind => <<"user">>},
        {rule_match, 0, <<"id">>, in_experiment},
        Flag
    ),
    Events = [Event],
    {ActualEvents, _} = send_await_events(Events, #{flush => true, include_reasons => true}),
    [
        #{
            <<"features">> := #{
                <<"abc">> := #{
                    <<"counters">> := [
                        #{
                            <<"count">> := 1,
                            <<"value">> := <<"a">>,
                            <<"variation">> := 0,
                            <<"version">> := 5
                        }
                    ],
                    <<"default">> := <<"default-value">>
                }
            },
            <<"kind">> := <<"summary">>,
            <<"startDate">> := _,
            <<"endDate">> := _
        },
        #{
            <<"kind">> := <<"index">>,
            <<"context">> := #{<<"key">> := <<"experiment-rule">>, <<"kind">> := <<"user">>},
            <<"creationDate">> := _
        },
        #{
            <<"kind">> := <<"feature">>,
            <<"key">> := <<"abc">>,
            <<"default">> := <<"default-value">>,
            <<"reason">> := #{<<"kind">> := <<"RULE_MATCH">>, <<"ruleIndex">> := 0, <<"ruleId">> := <<"id">>, <<"inExperiment">> := true},
            <<"context">> := #{<<"key">> := <<"experiment-rule">>, <<"kind">> := <<"user">>},
            <<"value">> := <<"a">>,
            <<"variation">> := 0,
            <<"version">> := 5,
            <<"creationDate">> := _
        }
    ] = ActualEvents.
