:- module(server, [server/1]).


:- use_module(library(uuid)).
:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_files)).
:- use_module(library(http/json)).
:- use_module(library(sandbox)).
:- use_module(library(gensym)).
:- use_module(library(lists)).

:- http_handler(root(.), home, []).
:- http_handler(root(run), run, [method(post)]).
:- http_handler(root(health), health, []).

server(Port) :-
    http_server(http_dispatch, [port(Port), host('0.0.0.0')]).

health(_Request) :-
    reply_json(json([status=ok])).

home(Request) :-
    http_reply_file('index.html', [], Request).

run(Request) :-
    http_read_json(Request, json(Pairs)),
    (   member(kb=KBText, Pairs) -> true ; KBText = "" ),
    (   member(query=QueryText, Pairs) -> true ; QueryText = "" ),
    uuid(UUID),
    atom_concat(kb_, UUID, M),
    setup_call_cleanup(
        load_kb_into_module(M, KBText),
        execute_query(M, QueryText, ReplyJSON),
        cleanup_module(M)
    ),
    reply_json(ReplyJSON).

cleanup_module(M) :-
    % Remove all predicates defined in module M (portable across SWI versions)
    forall(
        predicate_property(M:PI, defined),
        catch(abolish(M:PI), _, true)
    ),
    % If abolish_module/1 exists, use it; otherwise ignore
    (   current_predicate(abolish_module/1)
    ->  catch(abolish_module(M), _, true)
    ;   true
    ).% =========================
% FIX: Assert terms instead of load_files/2
% =========================

load_kb_into_module(M, KBText) :-
    open_string(KBText, Stream),
    setup_call_cleanup(
        true,
        assert_terms_from_stream(M, Stream),
        close(Stream)
    ).

assert_terms_from_stream(M, Stream) :-
    read_term(Stream, T, [variable_names(_)]),
    (   T == end_of_file
    ->  true
    ;   assert_one_term(M, T),
        assert_terms_from_stream(M, Stream)
    ).

assert_one_term(_M, (:- _)) :- !.
assert_one_term(M, (H :- B)) :- !,
    assertz(M:(H :- B)).
assert_one_term(M, Fact) :-
    assertz(M:Fact).

execute_query(M, QueryText, json([ok=false, error=invalid_query_syntax, details=ErrMsg])) :-
    catch(read_term_from_atom(QueryText, _Goal, []), E, true),
    nonvar(E),
    message_to_string(E, ErrMsg),
    !.
execute_query(M, QueryText, Reply) :-
    read_term_from_atom(QueryText, Goal, [variable_names(Vars)]),
    (   sandbox:safe_goal(M:Goal)
    ->  (   catch(
                call_with_time_limit(2, collect_solutions(M:Goal, Vars, 20, Solutions)),
                time_limit_exceeded,
                Solutions = [json([error=time_limit_exceeded])]
            ),
            Reply = json([ok=true, solutions=Solutions])
        )
    ;   Reply = json([ok=false, error=unsafe_goal_rejected])
    ).

collect_solutions(Goal, Vars, Limit, Solutions) :-
    findall(Sol,
        ( call(Goal),
          solution_json(Vars, Sol)
        ),
        All),
    take(Limit, All, Solutions).

solution_json(Vars, json(Pairs)) :-
    findall(Name=ValueStr,
        ( member(Name=Value, Vars),
          term_string(Value, ValueStr, [quoted(true), numbervars(true)])
        ),
        Pairs).

take(N, List, Taken) :-
    length(Taken, N),
    append(Taken, _, List), !.
take(_, List, List).