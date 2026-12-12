module icplt::core::\appl::\semantics::Static

import List;
import Message;
import icplt::core::\appl::\syntax::Abstract;
import icplt::core::\chor::\semantics::Static;
import icplt::core::\chor::\syntax::Abstract;
import icplt::core::\data::\semantics::Static;
import icplt::core::\data::\syntax::Abstract;
import util::Maybe;

/*
 * Contexts
 */

data APPL_CONTEXT = context(
    map[ROLE, map[DATA_VARIABLE, DATA_TYPE]] gammas,
    map[ROLE, map[CHOR_VARIABLE, CHOR_TYPE]] deltas) ;

APPL_CONTEXT toApplContext(APPL_EXPRESSION e) {
    map[ROLE, map[DATA_VARIABLE, DATA_TYPE]] gammas
        = (r: (xData: tData | formal(xData, tData, _) <- formals) + ("self": pid(r)) | /role(r, formals, _) := e) ;
    map[ROLE, map[CHOR_VARIABLE, CHOR_TYPE]] deltas
        = (r: (xChor: chor(r) | proced(xChor, _) <- proceds) | /role(r, _, proceds) := e) ;

    /* -----------------------------------------------------------------------*/
    /*                               `foreach`                                */
    /* ---------------------------------------------------------------------- */

    map[DATA_VARIABLE, DATA_TYPE] gammaForeach = ();
    for (/role(_, _, proceds) := e, /proced(_, eChor) := proceds) {
        gammaForeach += toGammaForeach(eChor);
    }
    gammas = (r: gammas[r] + gammaForeach | r <- gammas);

    return context(gammas, deltas);
}

/*
 * Analysis
 */

list[Message] analyze(APPL_EXPRESSION e)
    = analyze(toApplContext(e), e) ;

list[Message] analyze(APPL_CONTEXT c, APPL_EXPRESSION e) {
    list[Message] messages = [];

    // Check closedness
    messages += [info("Unexpected pid", eData.src) | /eData: val(rk: <_, k>) := e, /proc(rk, _, _) !:= e, 0 <= k];

    // Check well-formedness
    set[APPL_EXPRESSION] duplicateGlobs = {dup | /par(/dup: role(r, _, _), /role(r, _, _)) := e};
    set[APPL_EXPRESSION] duplicateProcs = {dup | /par(/dup: proc(rk, _, _), /proc(rk, _, _)) := e};
    set[PROCEDURE] duplicateProceds = {dup | /role(_, _, [*_, dup: proced(xChor, _), *_, proced(xChor, _), *_]) := e};
    set[PARAMETER] duplicateFormals = {dup | /role(_, [*_, dup: formal(xData, _, _), *_, formal(xData, _, _), *_], _) := e};
    set[PARAMETER] duplicateActuals = {dup | /proc(_, [*_, dup: actual(xData, _), *_, actual(xData, _), *_], _) := e};

    messages += [warning("Unexpected role", role.rSrc)  | role <- duplicateGlobs];
    messages += [warning("Unexpected process", proc.rkSrc) | proc <- duplicateProcs];
    messages += [warning("Unexpected procedure", proced.xChorSrc) | proced <- duplicateProceds];
    messages += [warning("Unexpected parameter", formal.xDataSrc) | formal <- duplicateFormals];
    messages += [warning("Unexpected parameter", actual.xDataSrc) | actual <- duplicateActuals];

    set[APPL_EXPRESSION] excessiveProcs = {exc | /g: role(r, _, _) := e, g.cardinality == "1", /par(/exc: proc(<r, _>, _, _), /proc(<r, _>, _, _)) := e};
    messages += [warning("Unexpected process (single instance role)", proc.rkSrc) | proc <- excessiveProcs - duplicateProcs];

    // Check well-typedness of roles
    c = toApplContext(e);
    CHOR_CONTEXT cChor = CHOR_CONTEXT::context(c.gammas, c.deltas);
    messages += [*check(tData, context(("self": pid(r))), eData) | /role(r, [*_, formal(_, tData, just(eData)), *_], _) := e];
    messages += [*check(chor(r), cChor, eChor)| /role(r, _, [*_, proced(_, eChor), *_]) := e];

    // Check well-typedness of processes
    for (/proc: proc(<r, _>, actuals, eChor) := e) {
        if (/role(r, formals, _) := e) {;
            messages += [error("Unexpected parameter", a.xDataSrc) | /a: actual(xData, _) := actuals, /formal(xData, _, _) !:= formals];
            messages += [error("Expected parameter: `<xData>`", proc.rkSrc) | /formal(xData, _, nothing()) := formals, /actual(xData, _) !:= actuals];
            messages += [*check(tData, context(("self": pid(r))), eData) | /formal(xData, tData, _) := formals, /actual(xData, just(eData)) := actuals];
            messages += [*check(chor(r), cChor, eChor)];
        } else {
            messages += [error("Unexpected role", proc.rkSrc)];
        }
    }

    return messages;
}

@autoName test bool _1ca0ab15f574c418e8eff16f2506d168() = ret := analyze(role("@alice", [], [])) && [] := ret ;
@autoName test bool _65662e3a1d0eef63a58b2d820636cbb8() = ret := analyze(role("@alice", [formal("i", number(), just(val(5)))], [proced("main", comm(val(6), val(<"@alice", 0>), "i", skip()))])) && [_] := ret ;
@autoName test bool _4a587a0d4df77bbc219bcc05abce2e4c() = ret := analyze(par(role("@alice", [], []), proc(<"@alice", 5>, [], skip()))) && [] := ret ;
@autoName test bool _e191ba79a8ce8a8ffdbe659aeeb72a2f() = ret := analyze(par(role("@alice", [], []), role("@alice", [], []))) && [_] := ret ;
@autoName test bool _3c1ead34a7e10827cf16bdbaa1e33f32() = ret := analyze(par(role("@alice", [], []), par(proc(<"@alice", 5>, [], skip()), proc(<"@alice", 5>, [], skip())))) && [_] := ret ;
@autoName test bool _e335e1e8347b01da3dc04309bdd2cdf5() = ret := analyze(role("@alice", [], [proced("skip", skip())])) && [] := ret ;
@autoName test bool _cc7016f0dc3757b74a8ab51248aa971b() = ret := analyze(role("@alice", [], [proced("skip", skip()), proced("skip", skip())])) && [_] := ret ;
@autoName test bool _333be4d06f58469b1deba66f99fc3c8f() = ret := analyze(role("@alice", [formal("i", number(), nothing())], [])) && [] := ret ;
@autoName test bool _f801b49a2582244bd9079d7fbff3f07e() = ret := analyze(role("@alice", [formal("i", number(), nothing()), formal("i", boolean(), nothing())], [])) && [_] := ret ;
@autoName test bool _addc4a76eeed5c18eae2ac3850788f3a() = ret := analyze(par(role("@alice", [formal("i", number(), nothing())], []), proc(<"@alice", 5>, [actual("i", just(val(5)))], skip()))) && [] := ret ;
@autoName test bool _410b9d09f59b83e0ac87a3e7045af055() = ret := analyze(par(role("@alice", [formal("i", number(), nothing())], []), proc(<"@alice", 5>, [actual("i", just(val(5))), actual("i", just(val(6)))], skip()))) && [_] := ret ;
@autoName test bool _71001f7f9884ff92e007578e4cc50a09() = ret := analyze(par(role("@alice", [], []), proc(<"@alice", 5>, [actual("i", just(val(5)))], skip()))) && [_] := ret ;
@autoName test bool _4f7c9616558dc69bad9e94cd8939dabb() = ret := analyze(par(role("@alice", [formal("i", number(), just(val(5)))], []), proc(<"@alice", 5>, [], skip()))) && [] := ret ;
@autoName test bool _3fd67695bb26e383b14a20380a2a3f05() = ret := analyze(par(role("@alice", [formal("i", number(), nothing())], []), proc(<"@alice", 5>, [], skip()))) && [_] := ret ;
@autoName test bool _f548a4bf9f554bf66f594a7863b74431() = ret := analyze(par(role("@alice", [formal("i", number(), nothing())], []), proc(<"@alice", 5>, [actual("i", just(val(true)))], skip()))) && [_] := ret ;
@autoName test bool _c454de5f4c65942f012ffe1048a041c7() = ret := analyze(par(role("@alice", [formal("i", number(), just(val(5)))], []), proc(<"@alice", 5>, [], asgn("i", val(true))))) && [_] := ret ;
@autoName test bool _7147db07fffa9c1e16142f6863f8ad95() = ret := analyze(par(role("@alice", [], []), proc(<"@bob", 5>, [], skip()))) && [_] := ret ;
