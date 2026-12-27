import shutil
import shlex
import sys
import subprocess
import re
import os
import json

MAX_TRACE_STEPS = 20

# Optional flags (parsed from the command line in __main__):
#   --trace-json <file>  dump the counterexample in the canonical `tvl-trace/1` format
#   --no-truncate        do not cut console trace rendering at MAX_TRACE_STEPS
#   --channel-size <n>   channel capacity to stamp into the trace (source of truth: translate)
#   --fairness <mode>    fairness for verification: weak (default) | strong | none.
#                        tla: already baked into the generated model (fair/fair+);
#                        spin: the pan -f flag (weak) or no flag (none; strong is
#                        rejected - SPIN has no strong fairness);
#                        curtis: --weak-fairness / --strong-fairness / no flag
TRACE_JSON_FILE = None
NO_TRUNCATE = False
CHANNEL_SIZE = None
FAIRNESS = "weak"

PCAL_CMD = f"pcal"
TLC_CMD = f"tlc"
SPIN_CMD = "spin"
CURTIS_CMD = "curtis"

IGNORED_PATTERNS = [
    r"^cur_msg_.*",
    r"(?:recv|send)_(?:Q_|TVLxq)",
    r".*_finished = 1",
    r"\(run \w+\(\)\)",
    r".*_finished$",
    r"^sched_block.*_branch.*"
]

def run_cmd(cmd):
    return subprocess.run(cmd, shell=True, capture_output=True, text=True)

def max_trace_steps():
    return 10**9 if NO_TRUNCATE else MAX_TRACE_STEPS

def load_source_map(map_file_path):
    if os.path.exists(map_file_path):
        try:
            with open(map_file_path, 'r', encoding='utf-8') as f:
                return json.load(f)
        except Exception as e:
            print(f"Mapping error: {e}")
    return {}

def load_source_code(file_path):
    if not file_path or not os.path.exists(file_path):
        return None
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            return f.readlines()
    except Exception as e:
        print(f"Source code load error: {e}")
        return None

# Mangling emits self-delimiting identifiers even inside generated names
# such as <actor>_finished. Only decode at presentation time: Curtis replays
# the JSON trace against the identifiers in the .tvir file
_concrete_name = re.compile(r"TVLx[amlsq]((?:[0-9a-f]{2})+)z")

def display_names(text):
    def decode(match):
        spelling = bytes.fromhex(match[1])
        if re.fullmatch(rb"[A-Za-z0-9_\[\]-]+", spelling):
            return spelling.decode("ascii")
        return match[0]
    return _concrete_name.sub(decode, text)

def print_unified_step(step_num, actor, action, source_line=None, source_code=None, state_diff=""):
    print(f"[ STEP {step_num} ]")
    print(f"  Actor  : {display_names(actor)}")

    action = display_names(action)
    action_info = action
    if source_line and source_code:
        line_idx = int(source_line) - 1
        if 0 <= line_idx < len(source_code):
            code_text = source_code[line_idx].strip()
            action_info = f"`{code_text}`, line {source_line} ({action} in generated code)"
    elif source_line:
        action_info = f"line {source_line} ({action} in generated code)"

    print(f"  Action : {action_info}")
    if state_diff:
        print(f"  State  : {display_names(state_diff)}")
    print()

def is_ignored(name):
    return any(re.match(p, name) for p in IGNORED_PATTERNS)

def mapped_action(step, source_map):
    if step['node'] is not None:
        scoped = f"L_{step['node']}__{step['actor']}"
        if scoped in source_map:
            return scoped
    return step['action']

# ---------------------------------------------------------------------------
# Canonical trace format `tvl-trace/1` (counterexample export for trace
# validation). Each step identifies the actor and the IR node it executed,
# including instructions executed inside a parallel dispatcher
# ---------------------------------------------------------------------------

def node_from_label(label):
    """L_<id> -> int; everything else (user labels, L_END_*, INIT) -> None."""
    if not label:
        return None
    m = re.fullmatch(r"L_(\d+)", label)
    return int(m.group(1)) if m else None

def write_trace_json(path, target, model_file, prop, kind, steps, loop_start_index, channel_size):
    doc = {
        "format": "tvl-trace/1",
        "source": {
            "target": target,
            "model": os.path.basename(model_file),
            "property": prop,
            "verdict": "violated",
        },
        "kind": kind,
        "channel_size": channel_size,
        "steps": [{"index": i + 1, "actor": s["actor"], "node": s.get("node"),
                   "next": s.get("next"), "action": s["action"]} for i, s in enumerate(steps)],
    }
    if loop_start_index is not None:
        doc["loop_start_index"] = loop_start_index
    with open(path, "w", encoding="utf-8") as f:
        json.dump(doc, f, indent=2)
    print(f"Trace written: {path} ({len(steps)} steps, kind={kind})")

def parse_tla_state(vars_str):
    state = {}
    pattern = r"/\\ ([a-zA-Z0-9_]+) = (.*?)(?=\n/\\ |\Z)"
    for match in re.finditer(pattern, vars_str, re.DOTALL):
        state[match.group(1)] = match.group(2).strip()
    return state

_tla_dispatch = re.compile(r"TVLx_dispatch_(\d+(?:__\w+)?)")

def tla_step(name, before, after):
    """Recover the executed TVIR instruction from one pair of TLC states"""
    pcs, next_pcs = before.get("pc", {}), after.get("pc", {})
    actor = next((a for a in pcs if next_pcs.get(a) != pcs[a]), None)
    if actor is None:
        actor = next((a for a, pc in pcs.items() if pc == name), "System")
    pc, target = pcs.get(actor), next_pcs.get(actor)
    node = node_from_label(name.partition("__")[0])
    nxt = node_from_label((target or "").partition("__")[0])
    dispatch = _tla_dispatch.fullmatch(pc or "")
    if dispatch:
        # A single branch advances while the physical process stays at the dispatcher
        prefix = f"sched_block{dispatch[1]}_branch"
        branch = next((var for var in before if var.startswith(prefix) and var[len(prefix):].isdigit()
                       and before[var] != after.get(var)), None)
        if branch is not None:
            node, nxt = before[branch], after[branch]
        elif pc != target:
            # Curtis tags the join with the end instruction of the first branch
            node = before.get(prefix + "1")
        if node is not None:
            name = f"L_{node}"
    elif _tla_dispatch.fullmatch(target or ""):
        # The fork enables several start positions, so there is no unique next PC
        nxt = None
    return {"actor": actor, "node": node, "next": nxt, "action": name}

def parse_tla_output(output, source_map, source_code):
    failed = any(x in output for x in ["Error:", "Invariant", "Property"])

    if failed:
        print("\n" + "="*50)
        print("VERIFICATION FAILED (TLA+)")

        err_match = re.search(r"Error: (.*)", output)
        reason = err_match.group(1) if err_match else "Violation found"
        print(f"Reason: {display_names(reason)}")
        print("="*50 + "\n")

        state_blocks = re.split(r'\nState \d+: ', '\n' + output)
        state_blocks = state_blocks[1:] if len(state_blocks) > 1 else []

        prev_state, step_count = {}, 1

        for block in state_blocks:
            lines = block.strip().split('\n')
            action_match = re.search(r"<(.*?)(?:\s+line|>$)", lines[0])
            action = action_match.group(1) if action_match else "INIT"
            if action == "Initial predicate": action = "INIT"

            vars_str = "\n".join(lines[1:])
            current_state = parse_tla_state(vars_str)
            current_state["pc"] = dict(re.findall(
                r'"?(\w+)"?\s*(?:\|->|:>)\s*"([^"]+)"', current_state.get("pc", "")))
            for var, value in current_state.items():
                if re.fullmatch(r"sched_block\d+(?:__\w+)?_branch\d+", var):
                    current_state[var] = int(value.splitlines()[0])
            step = tla_step(action, prev_state, current_state)
            actor = step["actor"]
            in_parallel = any(state.get("pc", {}).get(actor, "").startswith("TVLx_dispatch_")
                              for state in (prev_state, current_state))

            changed_vars = {k: re.sub(r'\s+', ' ', v) for k, v in current_state.items()
                            if k != "pc" and not is_ignored(k) and (k not in prev_state or prev_state[k] != v)}

            prev_state = current_state
            if action != "INIT" and not changed_vars and not in_parallel:
                continue

            if step_count > max_trace_steps():
                break

            action = mapped_action(step, source_map)
            source_line = source_map.get(action)
            print_unified_step(step_count, actor, action, source_line, source_code,
                               ", ".join([f"{k}={v}" for k, v in changed_vars.items()]))

            step_count += 1

    elif "No error" in output or "states generated" in output:
        print("\nVERIFICATION SUCCESSFUL (TLA+)")

def tla_ce_steps(ce):
    """Convert TLC state pairs and their actions to canonical steps with a 1-based lasso index"""
    transitions = ce.get("action") or []
    steps, loop_start = [], None
    state_step = {}
    for tr in transitions:
        if not (isinstance(tr, list) and len(tr) == 3):
            continue
        from_ref, info, to_ref = tr
        if not all(isinstance(ref, list) and len(ref) >= 2 and isinstance(ref[1], dict)
                   for ref in (from_ref, to_ref)):
            continue
        name = (info or {}).get("name") or ""
        if name == "Init" or is_ignored(name):
            continue
        state_step[from_ref[0]] = len(steps) + 1
        steps.append(tla_step(name, from_ref[1] or {}, to_ref[1] or {}))
        if loop_start is None and to_ref[0] in state_step:
            loop_start = state_step[to_ref[0]]
    return steps, loop_start

def export_tla_trace(dump_path, model_file, tlc_output):
    """Write the canonical trace from a TLC -dumpTrace json file (if a
    counterexample was dumped)."""
    try:
        with open(dump_path, "r", encoding="utf-8") as f:
            ce_doc = json.load(f)
    except Exception as e:
        print(f"Warning: could not read TLC trace dump {dump_path}: {e}")
        return
    ce = ce_doc.get("counterexample")
    if not ce and isinstance(ce_doc, dict) and ("action" in ce_doc or "state" in ce_doc):
        ce = ce_doc  # some TLC versions dump the counterexample object unwrapped
    if not ce:
        return  # no counterexample dumped (verification succeeded)
    steps, loop_start = tla_ce_steps(ce)
    if not steps:
        return
    reason = re.search(r"Error: (.*)", tlc_output)
    prop = reason.group(1).strip() if reason else "unknown"
    write_trace_json(TRACE_JSON_FILE, "tla", model_file, prop,
                     "lasso" if loop_start is not None else "safety",
                     steps, loop_start, CHANNEL_SIZE)

def extract_labels_from_pml(pml_file):
    labels = {}
    if not os.path.exists(pml_file):
        return labels
    try:
        with open(pml_file, 'r', encoding='utf-8') as f:
            lines = f.readlines()
        label_pattern = re.compile(r'^\s*([a-zA-Z_][a-zA-Z0-9_]*)\s*:')
        for i, line in enumerate(lines, start=1):
            match = label_pattern.match(line)
            if match:
                labels[i] = match.group(1)
    except Exception as e:
        print(f"Warning: could not parse labels from {pml_file}: {e}")
    return labels

def spin_parallel_lines(pml_file):
    """Map each marked guard to its IR edge and suppress the rest of that atomic step"""
    marker = re.compile(r"/\* TVL step L_(\d+)(?: -> L_(\d+))? \*/")
    marked_lines = {}
    inside_step = False
    with open(pml_file, encoding="utf-8") as source:
        for line_num, line in enumerate(source, 1):
            match = marker.search(line)
            if match:
                node, target = match.groups()
                marked_lines[line_num] = (int(node), int(target) if target is not None else None)
                inside_step = True
            elif inside_step:
                marked_lines[line_num] = None
            if "/* TVL end step */" in line:
                inside_step = False
    return marked_lines

def collect_spin_steps(trace_stdout, pml_labels, parallel_lines=None):
    """Canonical steps from the `spin -t -p` replay output.

    Parallel options identify the executed IR edge on their guard line.
    Sequential instructions use the nearest preceding L_<id> label.
    For liveness counterexamples the replay prints a
    `<<<<<START OF CYCLE>>>>` marker: the steps after it are the loop (the
    loop may be empty — the last state stutters forever, e.g. every actor is
    blocked). Returns (steps, loop_start_index or None)
    """
    ir_labels = {ln: node_from_label(name) for ln, name in pml_labels.items() if node_from_label(name) is not None}
    proc_re = re.compile(r'proc\s+\d+\s+\(([^)]+)\)')
    line_re = re.compile(r':(\d+)\s+\(state')
    action_re = re.compile(r'\[(.*?)\]')

    parallel_lines = parallel_lines or {}
    steps, cycle_seen, loop_start = [], False, None
    for line in trace_stdout.split('\n'):
        if 'START OF CYCLE' in line:
            cycle_seen = True
            continue
        if 'proc' not in line:
            continue
        proc_match = proc_re.search(line)
        if not proc_match:
            continue

        actor = proc_match.group(1).split(':')[0]
        line_match = line_re.search(line)
        pml_line = int(line_match.group(1)) if line_match else None

        action_match = action_re.search(line)
        if not action_match or '_spin_nvr.tmp:' in line:
            continue
        action_raw = action_match.group(1)

        if pml_line in parallel_lines:
            edge = parallel_lines[pml_line]
            if edge is not None:
                node, target = edge
                steps.append({'actor': actor, 'action': f'L_{node}', 'node': node, 'next': target})
                if cycle_seen and loop_start is None:
                    loop_start = len(steps)
            continue

        # SPIN logs both the head test and the receive for a TVL branch
        # Consuming the message executes the TVL node
        if '?[' in action_raw or action_raw.startswith('((') or action_raw == 'else' or is_ignored(action_raw):
            continue

        action_clean = action_raw.split('(')[0].strip()

        label = None
        node = None
        if pml_line is not None:
            candidates = [ln for ln in pml_labels.keys() if ln <= pml_line]
            if candidates:
                label = pml_labels[max(candidates)]
            ir_candidates = [ln for ln in ir_labels.keys() if ln <= pml_line]
            if ir_candidates:
                node = ir_labels[max(ir_candidates)]

        steps.append({
            'actor': actor,
            'action': label if label else action_clean,
            'node': node,
        })
        if cycle_seen and loop_start is None:
            loop_start = len(steps)
    if cycle_seen and loop_start is None:
        # Empty loop: the marker is the last line, the final state stutters forever
        loop_start = len(steps) + 1
    # "next" = the node of the actor's next step (its pc after this step);
    # disambiguates same-node transitions (loop-guard pass vs exit). None for
    # the actor's last step or across unlabeled plumbing steps.
    last_by_actor = {}
    for i in range(len(steps) - 1, -1, -1):
        steps[i].setdefault('next', last_by_actor.get(steps[i]['actor']))
        last_by_actor[steps[i]['actor']] = steps[i]['node']
    return steps, loop_start

def spin_error(stage, result):
    print(f"RESULT: ERROR ({stage}, exit code {result.returncode})")
    for stream in (result.stdout, result.stderr):
        if stream:
            print(display_names(stream.rstrip()))
    return 2

def pan_verdict(result):
    report = result.stdout + "\n" + result.stderr
    errors = re.search(r"\berrors:\s*(\d+)\b", report)
    if result.returncode != 0 or not errors:
        return "error"
    if errors[1] == "0":
        if "max search depth too small" in report:
            return "retry"
        return "error" if "Search not completed" in report else "clean"

    # pan can write a trail and exit 0 even on a VECTORSZ failure
    violation = re.search(r"^pan:\s*\d+:\s*(?:assertion violated|acceptance cycle|"
                          r"end state in claim reached|accept stutter)\b", report, re.MULTILINE)
    return "violated" if violation else "error"

def parse_spin_output(target_file, source_map, source_code):
    # This will parse source file to extract labels position (trail output doesn't contain labels)
    try:
        with open(target_file, 'r', encoding='utf-8') as f:
            content = f.read()
        ltl_names = re.findall(r"ltl\s+([a-zA-Z0-9_]+)", content)
    except Exception as e:
        print(f"RESULT: ERROR reading model file: {e}")
        return 2

    if not ltl_names:
        print("No LTL formulas found")
        return 0

    pml_labels = extract_labels_from_pml(target_file)
    parallel_lines = spin_parallel_lines(target_file)

    fairness_define = ""
    if FAIRNESS == "weak":
        # SPIN supports 4 * NFAIR - 2 processes, including the selected LTL claim
        # Older generated models start actors via init and run
        starts = r"^\s*(?:active\s+proctype\b|init\s*\{|run\s+\w+\s*\()"
        processes = 1 + len(re.findall(starts, content, re.MULTILINE))
        fairness_define = f" -DNFAIR={max(2, (processes + 5) // 4)}"

    base_name = os.path.basename(target_file)
    local_trail = f"{base_name}.trail"
    target_trail = f"{target_file}.trail"
    trace_written = False

    # pan artifacts live in the cwd: wipe leftovers from earlier runs, or a
    # stale pan.out silently "verifies" the current model with the wrong
    # generated checker (exactly as dangerous as a stale trail).
    for stale in ("pan.c", "pan.out", "pan.b", "pan.h", "pan.m", "pan.pre", local_trail):
        if os.path.exists(stale):
            os.remove(stale)

    # One checker contains all claims, selected by pan -N
    model = shlex.quote(os.fspath(target_file))
    gen_result = run_cmd(f"{SPIN_CMD} -a {model}")
    # SPIN can report a misplaced label and still write pan.c with exit code 0
    diagnostic = re.search(r"^\s*(?:spin: .*\b)?error:", gen_result.stdout + "\n" + gen_result.stderr,
                           re.IGNORECASE | re.MULTILINE)
    if gen_result.returncode != 0 or diagnostic or not os.path.isfile("pan.c"):
        return spin_error("spin -a", gen_result)
    build_result = run_cmd(f"gcc -O2{fairness_define} pan.c -o pan.out")
    if build_result.returncode != 0 or not os.path.isfile("pan.out"):
        return spin_error("gcc", build_result)

    for prop in ltl_names:
        display_prop = display_names(prop) if prop else "model"
        header = f" CHECKING PROPERTY: {display_prop} " if prop else " CHECKING DEFAULT PROPERTIES "
        print(f"\n{'='*20}{header}{'='*20}")

        # -f: accept only weakly fair execution sequences (pan flag); "none"
        # checks all paths, "strong" never reaches here (rejected in __main__)
        fair_flag = " -f" if FAIRNESS == "weak" else ""
        depth = 10000
        while True:
            pan_result = run_cmd(f"./pan.out -a{fair_flag} -m{depth} -N {prop}")
            verdict = pan_verdict(pan_result)
            if verdict != "retry":
                break
            depth *= 2

        if verdict == "clean":
            print(f"RESULT: SUCCESS for {display_prop}")
        elif verdict == "error" or not os.path.isfile(local_trail):
            return spin_error(f"pan for {display_prop}", pan_result)
        else:
            if os.path.abspath(local_trail) != os.path.abspath(target_trail):
                shutil.copy2(local_trail, target_trail)

            trace_cmd = f"{SPIN_CMD} -t -p {model}"
            trace_result = run_cmd(trace_cmd)
            os.remove(local_trail)
            if trace_result.returncode != 0 or not re.search(r"trail ends after \d+ steps", trace_result.stdout):
                return spin_error(f"spin -t for {display_prop}", trace_result)

            print(f"RESULT: FAILED for {display_prop}")
            print("-" * 50)
            steps, loop_start = collect_spin_steps(trace_result.stdout, pml_labels, parallel_lines)

            step_count = 1
            for step in steps:
                if step_count > max_trace_steps():
                    break
                action = mapped_action(step, source_map)
                print_unified_step(
                    step_count,
                    step['actor'],
                    action,
                    source_map.get(action),
                    source_code,
                    ""
                )
                step_count += 1

            if TRACE_JSON_FILE and not trace_written:
                write_trace_json(TRACE_JSON_FILE, "spin", target_file, prop,
                                 "lasso" if loop_start is not None else "safety",
                                 steps, loop_start, CHANNEL_SIZE)
                trace_written = True

    return 0


def parse_curtis_output(model_file, channel_size, max_steps):
    """Curtis consumes the .tvir IR dump directly and prints its own verdict lines
    ([ltl|ctl] <name>: HOLDS|VIOLATED) plus counterexample traces — relay them
    as-is, truncating counterexample steps at max_steps (--trace-size), like the
    tla/spin trace rendering. Exit codes: 0 all specs hold, 1 some spec violated, 2 error."""
    cmd = f"{CURTIS_CMD} --channel-size {channel_size}"
    if FAIRNESS == "weak":
        cmd += " --weak-fairness"
    elif FAIRNESS == "strong":
        cmd += " --strong-fairness"
    result = run_cmd(f"{cmd} {model_file}")
    if result.stdout:
        step_re = re.compile(r"^    \d+\. ")
        in_cex, printed, truncated = False, 0, False
        for line in result.stdout.splitlines():
            line = display_names(line)
            if line.startswith("  counterexample"):
                in_cex, printed, truncated = True, 0, False
                print(line)
            elif in_cex and step_re.match(line):
                printed += 1
                if printed <= max_steps:
                    print(line)
                elif not truncated:
                    truncated = True
                    print(f"    ... (counterexample truncated at --trace-size={max_steps} steps)")
            else:
                in_cex = False
                print(line)
    if result.returncode == 2 and result.stderr:
        print(display_names(result.stderr), end="")
    if result.returncode == 0:
        print("VERIFICATION SUCCESSFUL (Curtis)")
    else:
        print("VERIFICATION FAILED (Curtis)")


def parse_flags(argv):
    """Split positional args from optional flags (--trace-json, --no-truncate,
    --channel-size, --fairness)."""
    positional, flags, i = [], {}, 0
    while i < len(argv):
        a = argv[i]
        if a == "--trace-json" and i + 1 < len(argv):
            flags["trace_json"] = argv[i + 1]; i += 2
        elif a == "--no-truncate":
            flags["no_truncate"] = True; i += 1
        elif a == "--channel-size" and i + 1 < len(argv):
            flags["channel_size"] = int(argv[i + 1]); i += 2
        elif a == "--fairness" and i + 1 < len(argv):
            flags["fairness"] = argv[i + 1]; i += 2
        else:
            positional.append(a); i += 1
    return positional, flags

if __name__ == "__main__":
    positional, flags = parse_flags(sys.argv[1:])
    TRACE_JSON_FILE = flags.get("trace_json")
    NO_TRUNCATE = flags.get("no_truncate", False)
    # Used by curtis only (passed to its CLI); the tla/spin codegen already embeds it
    CHANNEL_SIZE = flags.get("channel_size", 20)
    FAIRNESS = flags.get("fairness", "weak")

    if len(positional) < 5:
        print("Usage: python verifier.py <tla|spin|curtis> <model_file> <tvl source file> <line mapping file> <trace size>"
              " [--trace-json <file>] [--no-truncate] [--channel-size <n>] [--fairness <weak|strong|none>]")
        sys.exit(1)
    if FAIRNESS not in ("weak", "strong", "none"):
        print(f"Error: invalid --fairness '{FAIRNESS}' (weak|strong|none)")
        sys.exit(1)

    target, model_file, source_file, map_file, trace_size = positional[0], positional[1], positional[2], positional[3], int(positional[4])
    MAX_TRACE_STEPS = trace_size

    source_map = load_source_map(map_file)
    source_code = load_source_code(source_file)

    if target == "tla":
        run_cmd(f"{PCAL_CMD} {model_file}")
        cfg = os.path.splitext(model_file)[0] + ".cfg"
        base_cmd = f"{TLC_CMD} -config {cfg} {model_file}" if os.path.exists(cfg) else f"{TLC_CMD} {model_file}"
        cmd, tlc_dump = base_cmd, None
        if TRACE_JSON_FILE:
            # Same run, plus a machine-readable counterexample dump
            tlc_dump = f"{TRACE_JSON_FILE}.tlc.json"
            cmd = f"{TLC_CMD} -dumpTrace json {tlc_dump} " + base_cmd[len(TLC_CMD) + 1:]
        output = run_cmd(cmd).stdout
        parse_tla_output(output, source_map, source_code)
        if TRACE_JSON_FILE and tlc_dump:
            export_tla_trace(tlc_dump, model_file, output)
    elif target == "spin":
        if FAIRNESS == "strong":
            print("Error: SPIN does not support strong fairness (use weak or none)")
            sys.exit(1)
        sys.exit(parse_spin_output(model_file, source_map, source_code))
    elif target == "curtis":
        parse_curtis_output(model_file, CHANNEL_SIZE, MAX_TRACE_STEPS)
