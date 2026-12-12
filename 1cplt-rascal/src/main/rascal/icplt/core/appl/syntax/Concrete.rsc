module icplt::core::\appl::\syntax::Concrete

extend icplt::core::\chor::\syntax::Concrete;
extend icplt::core::\data::\syntax::Concrete;
extend icplt::core::\util::\syntax::Concrete;

import Exception;
import ParseTree;

start syntax Appl = ApplExpression ;

syntax ApplExpression
    = RoleDefinition
    | ProcessDefinition
    | Directive
    > left ApplExpression ApplExpression
    ;

syntax RoleDefinition
    = RoleKeyword Role "(" {FormalParameter ","}* ")"
    | RoleKeyword Role "(" {FormalParameter ","}* ")" "{" Procedure* "}"
    ;

lexical RoleKeyword
    = @category="keyword" "role"
    | @category="keyword" "role*"
    ;

syntax Procedure = ChorVariable ":" ChorExpression ;

syntax ProcessDefinition
    = "process" Pid "(" {ActualParameter ","}* ")"
    ;

syntax FormalParameter
    = DataVariable ":" DataType ("=" DataExpression)?
    | DataVariable "?" ":" DataType ("=" DataExpression)?
    ;

syntax ActualParameter
    = DataVariable "=" DataExpression!comma ;

syntax Directive = @category="decorator" [#] (Alpha (Alnum | [_])*) !>> [0-9 A-Z a-z _] \ DataKeyword ;

keyword ApplKeyword =
    | "process"
    | "role"
    | "self"
    ;

ApplExpression asApplExpression(start[Appl] input) {
    if (Tree t := input.top, ApplExpression e := t.args[0]) {
        return e;
    } else {
        throw IllegalArgument();
    }
}
