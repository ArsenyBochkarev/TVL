#!/usr/bin/env python3
"""Подсчёт NLOC и лексических токенов для восьми протоколов статьи о TVL.

Python 3.9+, только стандартная библиотека. Исходные модели взяты из
https://github.com/ArsenyBochkarev/TVL/tree/e11f5327c6369c9e7407284dbf30a6e58fcba19e/examples

    python3 count_metrics.py /path/to/TVL
    python3 count_metrics.py /path/to/TVL/examples --scale 2 --latex
    python3 count_metrics.py /path/to/TVL --scale 3 --csv
    python3 count_metrics.py /path/to/TVL --csv > metrics.csv
    python3 count_metrics.py --show /path/to/TVL/examples/non-tvl/AMQP/p/nonparam/AMQP_nonparam.p
    python3 count_metrics.py --measure ArtificialDeadlock.tvl LargerQueueDeadlock.tvl

При исходном числе участников для AMQP и D-Bus/USB в обеих группах
используется явная модель. При увеличенном числе участников у AMQP есть
обе формы записи, а D-Bus/USB исключен. Исходные файлы не изменяются.
"""
import argparse
import csv
import hashlib
import re
import sys
from pathlib import Path


MODELS = {
    "AMQP": "AMQP", "RBO": "ReliableBroadcastOnePhase",
    "RBT": "ReliableBroadcastTwoPhase", "RingDKR": "RingDKR",
    "RingLCR": "RingLCR", "TarryTraversal": "TarryTraversal",
    "TreeWave": "TreeWave", "D-Bus/USB": "USB",
}
EXPLICIT_ONLY = {"AMQP", "D-Bus/USB"}
BASE_SIZE = {"AMQP": 5, "TreeWave": 3, "D-Bus/USB": 3}
LANGUAGES = {"tvl": "TVL", "p": "P", "rebeca": "Rebeca", "tla": "PlusCal/TLA+", "pml": "Promela"}
FOLDERS = {"p": "p", "rebeca": "rebeca", "tla": "pluscal", "pml": "promela"}
# 70 моделей до и после добавления наблюдателей Rebeca в исходные тексты.
CORPUS_SHA256 = {
    "07e8efcd60b484045ca42919679ce4b38240a7c0b7a9badf9169a9ee5c4d6b56",
    "43df98917ef4be094d13c1a27fc572d8a7c29c0cf367b0120bb0f77c7105ce42",
}


def model_path(model, variant, lang, scale=1, legacy=False):
    name = MODELS[model]
    suffix = "" if scale == 1 else f"_x{scale}"
    if lang == "tvl":
        return Path("protocols") / (name + ("_param" if variant == "param" else "") + suffix + ".tvl")
    folder = {"RBO": "BRB", "RBT": "BRB", "RingDKR": "Ring", "RingLCR": "Ring"}.get(model, name)
    directory = Path("non-tvl") / folder
    stem = f"{name}_{variant}"
    if legacy:
        if lang == "tla":
            directory = directory / "pluscal" / stem
    else:
        directory = directory / FOLDERS[lang] / variant
    return directory / f"{stem}{suffix}.{lang}"


def blank(s):
    """Замена с сохранением позиций символов и физических строк."""
    return re.sub(r"\S", " ", s)


def omit(s, *patterns):
    """В каждом совпадении оставить только захваченную группу, если она есть."""
    def replace(m):
        if not m.re.groups:
            return blank(m[0])
        keep, = m.groups()
        return blank(m.string[m.start():m.start(1)]) + keep + blank(m.string[m.end(1):m.end()])

    for pattern in patterns:
        s = re.sub(pattern, replace, s, flags=re.MULTILINE)
    return s


def omit_blocks(s, headers):
    """Удалить целые объявления с учётом вложенности фигурных скобок."""
    for start in re.finditer(r"\b(?:" + headers + r")\b[^{};]*\{", s):
        depth = 1
        for brace in re.finditer(r"[{}]", s[start.end():]):
            depth += 1 if brace[0] == "{" else -1
            if not depth:
                end = start.end() + brace.end()
                s = s[:start.start()] + blank(s[start.start():end]) + s[end:]
                break
        else:
            raise ValueError(f"Незакрытый блок {start[0]!r}")
    return s


def p_model(s):
    # Только тест CheckMount запускает USB с непустой очередью и без повторения.
    # Для Main оставляем обычную отправку eTick и учёт свободных мест в очередях.
    if re.search(r"\bmachine\s+CheckMount\b", s):
        s = omit_blocks(s, r"machine\s+CheckMount")
        s = omit(s, r"\bvar\s+(?:continuous:\s*bool|queued:\s*int);",
                 r"\bcontinuous\s*=\s*input\.continuous;|-\s*input\.backlog\b",
                 r"\bqueued\s*=\s*input\.backlog;\s*while\s*\(queued\s*>\s*0\)\s*\{[^{}]*\}",
                 r",\s*(?:backlog:\s*int|continuous:\s*bool|backlog\s*=\s*backlog|continuous\s*=\s*continuous)\b",
                 r"(StartUSB\(ChannelCapacity\(\)),\s*0,\s*true",
                 r"\bif\s*\(continuous\)\s*\{\s*(send\s+this,\s*eTick;)\s*\}")
    # Машины протокола и их запуск в Main остаются. В кольцах Visit*
    # и eContinue служат только наблюдателям, в USB eContinue управляет отправкой.
    s = omit_blocks(s, r"spec|fun\s+(?:VisitMe|VisitLabel|RecordDelivery)")
    s = omit(s, r"\b(?:test|module)\s+\w+[^;]*;",
             r"\btype\s+tLabelPosition\s*=[^;]+;\s*event\s+eContinue\s*;",
             r"\bevent\s+(?:eSnt|eNoInit|eNodeEnded|eSenderEnded|eReceiverEnded|eActorEnd|eMe|"
             r"eTokenReceived|eDecided|eMountOk|eGuiNotify|eGuiNotifyDone|eMessageSelected|"
             r"eSelectedMessageReceived|eFirstClient|eLossDetected)\b[^;]*;",
             r"\bif\s*\([^{};]*\)\s*\{\s*Visit(?:Me|Label)\([^;]*;\s*\}",
             r"\bVisitLabel\([^;]*;", r"\b(?:entry|else)\s*\{\s*announce\b[^;]*;\s*\}",
             r"\bannounce\b[^;]*;")
    # В значении одноэлементного именованного кортежа P нужна запятая.
    s = omit(s, r",\s*(?:finalSend|watched)\s*:\s*bool\b",
             r"\b(?:finalSend|watched)\s*=\s*(?:true|false|watched)\b")
    # AMQP. В SendPayment сохраняются отправка и её аргументы.
    return omit(s, r"\bRecordDelivery\s*\(msg\)\s*;",
                r"\bentry\s*\(watch:\s*bool\)\s*\{\s*mayWatch\s*=\s*watch;\s*\}",
                r"\bvar\s+(?:mayWatch:\s*bool|sender:\s*int)\s*;",
                r"\bsender\s*=\s*choose\(\d+\);|\bsender\s*==\s*\d+",
                r":\s*bool\s*(?=\{\s*var\s+watched\b)",
                r"\bvar\s+watched:\s*bool;[\s\S]*?(?=\bsend\s+target\b)",
                r"\breturn\s+mayWatch\s*&&\s*!watched\s*;",
                r"\bmayWatch\s*(?::\s*bool\s*,|,|=(?!=))")


def rebeca_model(s):
    # Idle продолжает конечные исполнения для RMC. Он не участвует в протоколе.
    s = omit_blocks(s, r"reactiveclass\s+Idle")
    s = omit(s, r"\bIdle\s+idleActor\(\):\(\);",
             r"\bboolean\s+sentInit;|\bsentInit\s*=\s*true;")
    # В DKR флаг нужен только для LTL. В LCR elected управляет обработкой сообщений.
    if "elected = (value ==" in s:
        s = omit(s, r"\bboolean\s+elected;", r"\belected\s*=\s*\(value\s*==\s*(?:rank|\d+)\);")
    # В TreeWave счётчик received контроллера остаётся частью алгоритма.
    if "boolean gotReply;" in s:
        s = omit(s, r"\bstatevars\s*\{\s*int sent;\s*int received;\s*boolean gotReply;\s*\}",
                 r"\breceived\+\+;\s*gotReply\s*=\s*true;",
                 r"\bint sent;|\bsent\+\+;|\bsent\s*=\s*sent\s*\+\s*2;")
    # В RBT finished читается только в .property. Вызов network.ended()
    # нужен для планирования следующего шага даже без проверки свойств.
    if re.search(r"\breactiveclass\s+Network\b", s):
        s = omit(s, r"\bboolean\s+finished;|\bfinished\s*=\s*(?:true|false);",
                 r"\bif\s*\(!moved\)\s*\{\s*self\.step\(\);\s*\}")
    # В TarryTraversal пара счётчиков нужна для проверки пустоты очередей.
    # В других протоколах received может управлять поведением узла.
    if re.search(r"\bbyte\s+sent;", s):
        s = omit(s, r"\bbyte\s+(?:sent|received);", r"\b(?:sent|received)\s*(?:=\s*0|\+\+);")
    # В USB флаги монтирования и уведомления меняются только для LTL.
    s = omit(s, r"\bstatevars\s*\{\s*boolean\s+(?:mounted|notified);\s*\}",
             r"\b(?:mounted|notified)\s*=\s*(?:false|!mounted|!notified);")
    # Цикл idle повторяет конечное состояние для RMC. В AMQP также
    # исключаются метки доставки и регистрации потери сообщения.
    s = omit_blocks(s, r"abstract\s+reactiveclass\s+DeliveryEndpoint|msgsrv\s+idle")
    return omit(s, r"\bextends\s+DeliveryEndpoint\b",
                r"(?:,\s*)?(?:boolean\s+marked\b|mark\(\?\(true,\s*false\)\))",
                r"\belse\s*\{\s*self\.idle\(\);\s*\}",
                r"\breceived\(marked\);|\bself\.idle\(\);",
                r"\b(?:markedSends|markedReceives)\s*=\s*0;",
                r"\b(?:lossDetected|firstLossReported)\s*=\s*false;",
                r"\bboolean\s+(?:lossDetected|firstLossReported);",
                r"\bif\s*\(id\s*==\s*1\)\s*\{\s*lossDetected\s*=\s*!lossDetected;\s*\}",
                r"\blossDetected\s*=\s*!lossDetected;",
                r"\bif\s*\(client\s*==\s*1\)\s*\{\s*firstLossReported\s*=\s*!firstLossReported;\s*\}")


def promela_model(s):
    s = omit_blocks(s, r"ltl|never|inline\s+mark_received|active\s+proctype\s+SelectPair")
    # Сохраняем директивы протокола, условия выбора и метки управления.
    # В безусловных ветвях RBO и у decide остаётся исходное true.
    s = omit(s, r"^[ \t]*#define\s+(?:any_done|all_done|SOME_ELECTED|ALL_DONE|SOME_STARTED|mark_sent)\b.*",
             r"\bbool\s+(?:done\[\d+\]|initiated,\s*idle_start|elected\[N\],\s*terminated\[N\]|finished\[\d+\]);",
             r"\bdone\[\w+\]\s*=\s*true\b", r"\b(?:initiated|idle_start)\s*=\s*(?=true)",
             r";\s*(?:terminated\[\w+\]|finished\[_pid\])\s*=\s*true\b",
             r"\bfinished\[_pid\]\s*=\s*(?=true)",
             r"\batomic\s*\{\s*elected\[\w+\]\s*=[^;]+;\s*([^{};]+!\w+,\w+)\s*\}",
             r"\batomic\s*\{\s*([\w\[\]]+!TOK)\s*\}")
    # AMQP. Убираем выбор наблюдаемого канала и учёт сообщений.
    return omit(s, r"\bbyte pair;|\bbit observer_ready,\s*receive_phase;|\bint pending;",
                r"\bobserver_ready;|\bmark_received\(key\);|\bpid first_client;|\bfirst_client\s*=(?=\s*run\b)",
                r"\b(receive_next(?:_tagged)?\([^()]+),\s*[^,()]+(?=\))",
                r"\batomic\s*\{\s*([^{};]+);\s*mark_(?:sent|received)\([^()]*\)\s*\}")


def pluscal_model(s):
    # В этих модулях между концом алгоритма и ==== находятся только
    # вспомогательные определения свойств, формулы и, возможно, трансляция.
    start = re.search(r"\(\*\s*(?=--algorithm\b)", s)
    end = re.search(r"^={4,}\s*$", s, re.MULTILINE)
    if not start or not end:
        raise ValueError("Не найден алгоритм PlusCal или конец модуля")
    stop = s.index("*)", start.end(), end.start())
    return (s[:start.start()] + blank(start[0]) + s[start.end():stop]
            + blank(s[stop:end.start()]) + s[end.start():])


FILTERS = {"tvl": lambda s: omit_blocks(s, "specs"), "p": p_model,
           "rebeca": rebeca_model, "pml": promela_model, "tla": pluscal_model}
LITERAL = r'"(?:\\.|[^"\\])*"' + r"|'(?:\\.|[^'\\\n])'"
COMMENTS = r"//[^\n]*|/\*.*?\*/"
TLA_COMMENTS = r"\\\*[^\n]*|\(\*(?!\s*--algorithm\b).*?\*\)"


def protocol(text, lang):
    # Скрываем содержимое литералов, чтобы скобки и маркеры комментариев
    # внутри строк не повлияли на выделение блоков. В конце восстанавливаем его.
    comments = TLA_COMMENTS if lang == "tla" else COMMENTS
    mask = re.sub(f"({LITERAL})|{comments}", lambda m: re.sub(r"\S", "~", m[0])
                  if m[1] else blank(m[0]), text, flags=re.DOTALL)
    if lang != "tla" and "/*" in mask:
        raise ValueError("Незакрытый комментарий")
    mask = FILTERS[lang](mask)
    return "".join(a if not b.isspace() else b for a, b in zip(text, mask))


# Составные операторы различаются по языкам. Например, в Promela ?[ даёт
# два токена, а :: и -> по одному. В Rebeca применены границы RMC 2.15.
OPERATORS = {
    "tvl": "=> ..",
    "p": "<==> ==> $$ && || == != <= >= -> += -= init-condition",
    "rebeca": "<<= >>= << >> ++ -- == != <= >= && || += -= *= /= &= |= ^= ~= %=",
    "pml": ":: -> -- ++ << >> <= >= == != !! ?? && || ..",
    "tla": r"--algorithm |-> -> == := << >> <= >= /= /\ \/ ..",
}


def lexer(lang):
    ops = sorted(OPERATORS[lang].split(), key=len, reverse=True)
    special = r"-{4,}|={4,}|\\[A-Za-z]+|" if lang == "tla" else ""
    return re.compile(special + LITERAL + "|" + "|".join(map(re.escape, ops))
                      + r"|[A-Za-z_]\w*|[0-9]+|[#$@{}()\[\];,.!?:+*/%<>=|&~^\\-]|(?P<error>\S)",
                      re.ASCII)


def measure(code, lang):
    count = 0
    for token in lexer(lang).finditer(code):
        if token.lastgroup == "error":
            line = code.count("\n", 0, token.start()) + 1
            raise ValueError(f"Неизвестный символ {token[0]!r} в строке {line}")
        count += 1
    if not count:
        raise ValueError("Пустая модель")
    return sum(bool(line.strip()) for line in code.split("\n")), count


def at_capacity(text, lang, k):
    """TVL и PlusCal получают K извне. В P размер очереди не задается."""
    if lang == "pml":
        pattern = r"(^#define K +)20\b"
    elif lang == "rebeca":
        pattern = r"(env int K = )20\b" if "env int K = 20;" in text else r"(reactiveclass [^{(\n]+\()20(?=\))"
    else:
        return text
    result, changes = re.subn(pattern, rf"\g<1>{k}", text, flags=re.MULTILINE)
    if not changes:
        raise ValueError("Не найдено объявление емкости очереди")
    return result


def table(root, scale=1, legacy=False):
    results = {}
    digest = hashlib.sha256()
    for variant in ("param", "nonparam"):
        for model in MODELS:
            if scale == 1 and variant == "param" and model in EXPLICIT_ONLY:
                continue
            if scale > 1 and model == "D-Bus/USB":
                continue
            for lang in LANGUAGES:
                relative = model_path(model, variant, lang, scale, legacy)
                path = root / relative
                try:
                    text = path.read_text(encoding="utf-8-sig")
                    if scale == 1:
                        original = model_path(model, variant, lang, legacy=True)
                        digest.update(f"{original.as_posix()}\0{text}\0".encode("utf-8"))
                    code = protocol(text, lang)
                    size = measure(code, lang)
                    if scale > 1 and lang in ("pml", "rebeca"):
                        for k in (5, 10, 20):
                            if measure(protocol(at_capacity(text, lang, k), lang), lang) != size:
                                raise ValueError(f"Изменились метрики для K={k}")
                    results[variant, model, lang] = size
                except ValueError as exc:
                    raise ValueError(f"{path}: {exc}") from exc
    if scale == 1 and digest.hexdigest() not in CORPUS_SHA256:
        print("Исходники отличаются от проверенных версий. Проверьте исключение наблюдателей с --show.",
              file=sys.stderr)
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("root", nargs="?", type=Path, default=Path.cwd(), help="каталог TVL или examples")
    parser.add_argument("--scale", type=int, choices=(1, 2, 3), default=1, help="множитель числа участников")
    output = parser.add_mutually_exclusive_group()
    output.add_argument("--show", type=Path, metavar="FILE", help="показать учтённый код одного файла")
    output.add_argument("--measure", type=Path, nargs="+", metavar="FILE",
                        help="посчитать NLOC / Tokens для отдельных файлов")
    output.add_argument("--csv", action="store_true", help="вывести по одной строке на исходный файл")
    output.add_argument("--latex", action="store_true", help="вывести строки таблицы LaTeX")
    args = parser.parse_args()
    try:
        if args.show or args.measure:
            for path in args.measure or [args.show]:
                lang = path.suffix[1:]
                if lang not in LANGUAGES:
                    parser.error(f"Неизвестный тип файла {path}")
                code = protocol(path.read_text(encoding="utf-8-sig"), lang)
                if args.show:
                    print("\n".join(line.rstrip() for line in code.splitlines()))
                else:
                    lines, tokens = measure(code, lang)
                    print(f"{path}\t{lines} / {tokens}")
            return
        root = args.root / "examples" if (args.root / "examples").is_dir() else args.root
        legacy = args.scale == 1 and not (root / "non-tvl/AMQP/p").is_dir()
        results = table(root, args.scale, legacy)
    except (OSError, ValueError) as exc:
        parser.error(str(exc))
    if args.csv:
        writer = csv.writer(sys.stdout, lineterminator="\n")
        writer.writerow(["model", "variant", "language", "nloc", "tokens", "file"])
        for (variant, model, lang), pair in results.items():
            writer.writerow([model, variant, LANGUAGES[lang], *pair,
                             model_path(model, variant, lang, args.scale, legacy)])
        return
    for group, title in [("param", "С общим описанием однотипных участников"),
                         ("nonparam", "С явным описанием каждого участника")]:
        if args.latex:
            print("% " + title)
        else:
            print(title)
            print(f"{'Модель':20}" + "".join(f"{name:>14}" for name in LANGUAGES.values()))
        for model in MODELS:
            if args.scale > 1 and model == "D-Bus/USB":
                continue
            explicit = args.scale == 1 and group == "param" and model in EXPLICIT_ONLY
            variant = "nonparam" if explicit else group
            label = model + (" (явно)" if explicit else "")
            cells = ["{} / {}".format(*results[variant, model, lang]) for lang in LANGUAGES]
            if args.latex:
                if args.scale > 1:
                    cells.insert(0, str(BASE_SIZE.get(model, 4) * args.scale))
                print(" & ".join([label, *cells]) + r" \\")
            else:
                print(f"{label:20}" + "".join(f"{cell:>14}" for cell in cells))
        print()


if __name__ == "__main__":
    main()
