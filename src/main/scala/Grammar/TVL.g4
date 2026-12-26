grammar TVL;

@header {
    package Grammar;
}

program: module_def EOF;
module_def: MODULE module_name (import_def)* (actor_def)* (spec_def)*;
module_name: name;

// 'import <module>'
// 'import <module>.<actor>'
import_def: IMPORT import_path;
import_path: name ('.' name)?;

// actor <actor name> { ... }
// actor <actor name> interacts with <actor name>, <actor name>,... { ... }
// actors [i in lo..hi] <family name> { ... }
actor_def: (ACTOR | ACTORS family_range) actor_name (INTERACTS WITH actor_list)? block
         | INSTANCE alias=name OF actor_name block;
family_range: '[' name IN index_expr '..' index_expr CYCLIC? ']';

// The new contextual keywords can still be used as names
name: IDENTIFIER | ACTORS | CYCLIC | IN | INSTANCE | OF | EXPAND;
actor_name: name ('[' index_slot ']')?;
actor_list: actor_name (',' actor_name)*;

spec_def: SPECS '{' (formula_def | template_property_def)* '}';
// E.g. `ltl MyProp: "[] (A -> <> B)";`
formula_def: logic_type formula_name ':' STRING ';';
logic_type: LTL | CTL;
formula_name: name;
// E.g. `FinishingProperty;`
template_property_def: name ';';

block: '{' block_item* '}';
block_item: label_def* statement SEMI?;
label_def: name ':';
statement:
      send_stmt
    | receive_stmt
    | receive_alts_stmt
    | choose_stmt
    | expand_stmt
    | repeat_stmt
    | parallel_stmt
    | break_stmt
    | skip_stmt
    ;

// send <msg name> to <actor name>
send_stmt: SEND (NUMBER)? msg_name TO actor_name;
msg_name: name ('[' index_slot ']')?;
index_slot: (binder=name IN)? index_expr ('..' index_expr)?;
index_expr: index_sum;
index_sum: index_product (('+' | '-') index_product)*;
index_product: index_unary (('*' | '/' | '%') index_unary)*;
index_unary: ('+' | '-') index_unary | NUMBER | name | '(' index_expr ')';

// receive <msg name> from <actor name>
receive_stmt: RECEIVE (NUMBER)? msg_name FROM actor_name;
// Consecutive receive headers share the block that follows them
receive_alts_stmt: RECEIVE ALTS '{' receive_case* otherwise_case? '}';
receive_case: receive_header+ block;
receive_header: msg_name FROM actor_name arrow='=>';
otherwise_case: OTHERWISE '=>' block;

// At least two alternatives must remain after expanding all ranges
choose_stmt: CHOOSE choose_case (OR choose_case)*;
choose_case: index_range? block;
expand_stmt: EXPAND index_range block;
index_range: '[' name IN index_expr '..' index_expr ']';

// repeat { ... }
// repeat <index expression> { ... }
repeat_stmt: REPEAT index_expr? block;
break_stmt: BREAK;
skip_stmt: SKIP_RULE;

// Parallel
parallel_stmt: PARALLEL block (AND block)+;


MODULE: 'module';
IMPORT: 'import';
ACTOR: 'actor';
ACTORS: 'actors';
CYCLIC: 'cyclic';
IN: 'in';
INSTANCE: 'instance';
OF: 'of';
INTERACTS: 'interacts';
WITH: 'with';
SEND: 'send';
TO: 'to';
RECEIVE: 'receive';
FROM: 'from';
ALTS: 'alts';
OTHERWISE: 'otherwise';
CHOOSE: 'choose';
OR: 'or';
EXPAND: 'expand';
REPEAT: 'repeat';
BREAK: 'break';
PARALLEL: 'parallel';
AND: 'and';
SKIP_RULE: 'skip';

SPECS: 'specs';
LTL: 'ltl';
CTL: 'ctl';

SEMI: ';';
IDENTIFIER: [a-zA-Z_] [a-zA-Z0-9_]*;
NUMBER: [0-9]+;
STRING: '"' (~["\\] | '\\' .)* '"';
WS: [ \t\r\n]+ -> skip;
COMMENT: '//' ~[\r\n]* -> skip;
BLOCK_COMMENT: '/*' .*? '*/' -> skip;
