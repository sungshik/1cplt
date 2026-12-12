module icplt::core::\appl::\semantics::JSON

import List;
import String;
import icplt::core::\appl::\semantics::Dynamic;
import icplt::core::\appl::\syntax::Abstract;
import icplt::core::\data::\semantics::JSON;

str toJSON(APPL_EXPRESSION e) {
    list[APPL_EXPRESSION] globs = [ei | /ei: role(_, _, _) := e];
    list[APPL_EXPRESSION] procs = [ei | /ei: proc(_, _, _) := e];

    str s =
        "{
        '  \"schemas\": {
        '    <for (role(r, formals, _) <- globs) {>
        '    \"<r>\": {
        '      \"type\": \"object\",
        '      \"properties\": {
        '        <intercalate(", ", ["\"<xData>\": <toJSON(tData)>" | formal(xData, tData, _) <- formals])>
        '      },
        '      \"required\": [
        '        <intercalate(", ", ["\"<xData>\"" | formal(xData, _, _) <- formals])>
        '      ]
        '    },
        '    <}>
        '  },
        '  \"conn\": {
        '    <for (proc(pi: <p, i>, _, _) <- procs) {>
        '    \"<i == 0 ? "<p>" : "<p>[<i>]">\": [
        '      <intercalate(", ", sort(["\"<j == 0 ? "<q>" : "<q>[<j>]">\"" | <q, j> <- neighborsOf(pi, e)]))>
        '    ],
        '    <}>
        '  },
        '  \"init\": {
        '    <for (proc(<r, k>, actuals, _) <- procs, /role(r, formals, _) := globs, phi := toPhi(formals, actuals)) {>
        '    \"<k == 0 ? "<r>" : "<r>[<k>]">\": {
        '      <intercalate(", ", ["\"<xData>\": <toJSON(phi[xData])>" | xData <- phi])>
        '    },
        '    <}>
        '  }
        '}
        '";

    s = visit (s) { case /,<rest:\s*}>/ => rest };
    return s;
}

private set[PID] neighborsOf(PID pi, APPL_EXPRESSION e) {
    set[PID] neighbors = {};
    neighbors += {qj | /proc(pi, actuals, _) := e, /val(PID qj) := actuals};
    neighbors += {qj | /role(_, _, proceds) := e, /val(PID qj) := proceds};
    return {qj | PID qj: <_, j> <- neighbors, j >= 0};
}
