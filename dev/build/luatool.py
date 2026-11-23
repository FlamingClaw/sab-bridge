#!/usr/bin/env python3
"""Strict Lua 5.1 / Luau-subset parser used to (1) lint a script for things Luau rejects that
Lua 5.3 accepts, (2) count locals / upvalues per function, (3) emit a compact copy with short
local names. Usage: luatool.py lint FILE | luatool.py min FILE OUT [maxline]"""
import sys, re, string

KW = {"and", "break", "do", "else", "elseif", "end", "false", "for", "function", "if", "in", "local",
      "nil", "not", "or", "repeat", "return", "then", "true", "until", "while"}
OPS = ["...", "..", "==", "~=", "<=", ">=", "::", "//", "<<", ">>",
       "+", "-", "*", "/", "%", "^", "#", "<", ">", "=", "(", ")", "{", "}", "[", "]", ";", ":", ",", ".",
       "&", "|", "~"]
BAD_OPS = {"::", "//", "<<", ">>", "&", "|", "~"}
BINOPS = {"+", "-", "*", "/", "%", "^", "..", "==", "~=", "<", "<=", ">", ">=", "and", "or"}
UNOPS = {"-", "not", "#"}


class Tok:
    __slots__ = ("k", "v", "line", "nl", "decl", "role")

    def __init__(self, k, v, line, nl):
        self.k, self.v, self.line, self.nl = k, v, line, nl
        self.decl = None   # Decl for local variables
        self.role = None   # 'var' | 'field' | 'global'


class LintError(Exception):
    pass


def tokenize(src):
    toks, i, n, line, nl = [], 0, len(src), 1, False
    problems = []
    while i < n:
        c = src[i]
        if c == "\n":
            line += 1; nl = True; i += 1; continue
        if c in " \t\r":
            i += 1; continue
        if ord(c) > 126:
            problems.append("line %d: non-ASCII character" % line)
        if src.startswith("--", i):
            m = re.match(r"--\[(=*)\[", src[i:])
            if m:
                close = "]" + m.group(1) + "]"
                j = src.index(close, i)
                line += src.count("\n", i, j); nl = True
                i = j + len(close); continue
            j = src.find("\n", i)
            i = n if j < 0 else j
            continue
        m = re.match(r"\[(=*)\[", src[i:])
        if m:
            close = "]" + m.group(1) + "]"
            j = src.index(close, i) + len(close)
            toks.append(Tok("str", src[i:j], line, nl)); nl = False
            line += src.count("\n", i, j); i = j; continue
        if c in "\"'":
            j = i + 1
            while src[j] != c:
                if src[j] == "\\":
                    j += 1
                if src[j] == "\n":
                    raise LintError("line %d: unfinished string" % line)
                j += 1
            j += 1
            s = src[i:j]
            for esc in re.findall(r"\\(.)", s):
                if esc not in "abfnrtv\\\"'0123456789xzu\n":
                    problems.append("line %d: odd escape \\%s" % (line, esc))
            toks.append(Tok("str", s, line, nl)); nl = False; i = j; continue
        m = re.match(r"0[xX][0-9a-fA-F]+|\d+\.?\d*(?:[eE][+-]?\d+)?|\.\d+(?:[eE][+-]?\d+)?", src[i:])
        if m and (c.isdigit() or (c == "." and i + 1 < n and src[i + 1].isdigit())):
            toks.append(Tok("num", m.group(0), line, nl)); nl = False; i += len(m.group(0)); continue
        m = re.match(r"[A-Za-z_][A-Za-z0-9_]*", src[i:])
        if m:
            w = m.group(0)
            toks.append(Tok("kw" if w in KW else "name", w, line, nl)); nl = False; i += len(w); continue
        for op in OPS:
            if src.startswith(op, i):
                if op in BAD_OPS:
                    problems.append("line %d: operator %s is not valid in Lua 5.1 / risky in Luau" % (line, op))
                toks.append(Tok("op", op, line, nl)); nl = False; i += len(op); break
        else:
            raise LintError("line %d: unexpected character %r" % (line, c))
    toks.append(Tok("eof", "<eof>", line, True))
    return toks, problems


class Decl:
    def __init__(self, name, func):
        self.name, self.func, self.uses, self.new = name, func, 0, None


class Func:
    def __init__(self, parent, line):
        self.parent, self.line = parent, line
        self.nlocals, self.maxactive, self.active = 0, 0, 0
        self.upvals = set()


class Parser:
    def __init__(self, toks):
        self.t, self.p = toks, 0
        self.problems = []
        self.scopes = []
        self.funcs = []
        self.decls = []
        self.globals = set()
        self.func = None

    # ---- helpers
    def peek(self, o=0): return self.t[self.p + o]
    def nxt(self):
        t = self.t[self.p]; self.p += 1; return t
    def chk(self, v): return self.peek().v == v and self.peek().k in ("op", "kw")
    def opt(self, v):
        if self.chk(v):
            self.p += 1; return True
        return False
    def need(self, v):
        t = self.nxt()
        if t.v != v or t.k not in ("op", "kw"):
            raise LintError("line %d: expected %s near %s" % (t.line, v, t.v))
        return t
    def name(self):
        t = self.nxt()
        if t.k != "name":
            raise LintError("line %d: expected name near %s" % (t.line, t.v))
        return t

    # ---- scopes
    def open_scope(self): self.scopes.append({"vars": {}, "func": self.func, "n": 0})
    def close_scope(self):
        s = self.scopes.pop()
        self.func.active -= s["n"]
    def declare(self, tok):
        d = Decl(tok.v, self.func)
        d.uses += 1
        tok.decl, tok.role = d, "var"
        self.scopes[-1]["vars"][tok.v] = d
        self.scopes[-1]["n"] += 1
        self.decls.append(d)
        f = self.func
        f.nlocals += 1; f.active += 1
        f.maxactive = max(f.maxactive, f.active)
        return d
    def resolve(self, tok):
        for s in reversed(self.scopes):
            d = s["vars"].get(tok.v)
            if d:
                tok.decl, tok.role = d, "var"
                d.uses += 1
                f = self.func
                while f is not None and f is not d.func:
                    f.upvals.add(d); f = f.parent
                return
        tok.role = "global"
        self.globals.add(tok.v)

    # ---- grammar
    def chunk(self):
        self.func = Func(None, 1); self.funcs.append(self.func)
        self.open_scope()
        self.block()
        if self.peek().k != "eof":
            raise LintError("line %d: unexpected %s" % (self.peek().line, self.peek().v))
        self.close_scope()

    def block_end(self):
        t = self.peek()
        return t.k == "eof" or (t.k == "kw" and t.v in ("end", "else", "elseif", "until"))

    def block(self):
        while not self.block_end():
            t = self.peek()
            if t.k == "kw" and t.v == "return":
                self.nxt()
                if not self.block_end() and not self.chk(";"):
                    self.explist()
                self.opt(";")
                if not self.block_end():
                    raise LintError("line %d: 'return' must be the last statement of its block" % t.line)
                return
            if t.k == "kw" and t.v == "break":
                self.nxt(); self.opt(";")
                if not self.block_end():
                    raise LintError("line %d: 'break' must be the last statement of its block" % t.line)
                return
            self.stat()
            self.opt(";")

    def scoped_block(self):
        self.open_scope(); self.block(); self.close_scope()

    def stat(self):
        t = self.peek()
        if t.k == "op" and t.v == ";":
            self.nxt(); return
        if t.k == "kw":
            v = t.v
            if v == "if":
                self.nxt(); self.exp(); self.need("then"); self.scoped_block()
                while self.chk("elseif"):
                    self.nxt(); self.exp(); self.need("then"); self.scoped_block()
                if self.opt("else"):
                    self.scoped_block()
                self.need("end"); return
            if v == "while":
                self.nxt(); self.exp(); self.need("do"); self.scoped_block(); self.need("end"); return
            if v == "do":
                self.nxt(); self.scoped_block(); self.need("end"); return
            if v == "for":
                self.nxt()
                n1 = self.name()
                if self.chk("="):
                    self.nxt(); self.exp(); self.need(","); self.exp()
                    if self.opt(","):
                        self.exp()
                    self.need("do")
                    self.open_scope(); self.declare(n1); self.block(); self.close_scope()
                    self.need("end"); return
                names = [n1]
                while self.opt(","):
                    names.append(self.name())
                self.need("in"); self.explist(); self.need("do")
                self.open_scope()
                for nm in names:
                    self.declare(nm)
                self.block(); self.close_scope(); self.need("end"); return
            if v == "repeat":
                self.nxt(); self.open_scope(); self.block(); self.need("until"); self.exp(); self.close_scope(); return
            if v == "function":
                self.nxt()
                n = self.name(); self.resolve(n)
                while self.chk("."):
                    self.nxt(); self.name().role = "field"
                is_method = False
                if self.chk(":"):
                    self.nxt(); self.name().role = "field"; is_method = True
                self.funcbody(t.line, is_method); return
            if v == "local":
                self.nxt()
                if self.chk("function"):
                    self.nxt()
                    n = self.name(); self.declare(n)
                    self.funcbody(t.line, False); return
                names = [self.name()]
                while self.opt(","):
                    names.append(self.name())
                if self.chk("<"):
                    raise LintError("line %d: local attributes are not Lua 5.1 / Luau" % t.line)
                if self.opt("="):
                    self.explist()
                for nm in names:
                    self.declare(nm)
                return
            raise LintError("line %d: unexpected keyword %s" % (t.line, v))
        # expression statement
        if t.k == "op" and t.v == "(":
            self.problems.append("line %d: statement starts with '(' (ambiguous-syntax error in Luau)" % t.line)
        if t.k == "name" and t.v in ("goto", "continue", "export") and self.peek(1).k in ("name", "kw"):
            self.problems.append("line %d: '%s' statement" % (t.line, t.v))
        if t.k == "name" and t.v == "type" and self.peek(1).k == "name":
            self.problems.append("line %d: looks like a Luau type alias" % t.line)
        kind = self.suffixedexp()
        if self.chk("=") or self.chk(","):
            while self.opt(","):
                self.suffixedexp()
            self.need("="); self.explist()
        elif kind != "call":
            raise LintError("line %d: statement is neither a call nor an assignment (near %s)" % (t.line, self.peek().v))
        nx = self.peek()
        if nx.k == "op" and nx.v in ("+=", "-="):
            raise LintError("line %d: compound assignment" % nx.line)

    def funcbody(self, line, is_method):
        f = Func(self.func, line); self.funcs.append(f)
        prev = self.func; self.func = f
        self.open_scope()
        self.need("(")
        if not self.chk(")"):
            while True:
                if self.chk("..."):
                    self.nxt(); break
                self.declare(self.name())
                if not self.opt(","):
                    break
        self.need(")")
        if self.chk(":"):
            raise LintError("line %d: type annotation" % self.peek().line)
        self.block(); self.need("end")
        self.close_scope()
        self.func = prev

    def explist(self):
        self.exp()
        while self.opt(","):
            self.exp()

    def exp(self):
        while True:
            while self.peek().v in UNOPS and self.peek().k in ("op", "kw"):
                self.nxt()
            self.simpleexp()
            t = self.peek()
            if t.k in ("op", "kw") and t.v in BINOPS:
                self.nxt(); continue
            return

    def simpleexp(self):
        t = self.peek()
        if t.k in ("num", "str"):
            self.nxt(); return
        if t.k == "kw" and t.v in ("nil", "true", "false"):
            self.nxt(); return
        if t.k == "op" and t.v == "...":
            self.nxt(); return
        if t.k == "op" and t.v == "{":
            self.table(); return
        if t.k == "kw" and t.v == "function":
            self.nxt(); self.funcbody(t.line, False); return
        self.suffixedexp()

    def table(self):
        self.need("{")
        while not self.chk("}"):
            t = self.peek()
            if t.k == "op" and t.v == "[":
                self.nxt(); self.exp(); self.need("]"); self.need("="); self.exp()
            elif t.k == "name" and self.peek(1).k == "op" and self.peek(1).v == "=":
                self.nxt().role = "field"; self.nxt(); self.exp()
            else:
                self.exp()
            if not (self.opt(",") or self.opt(";")):
                break
        self.need("}")

    def suffixedexp(self):
        t = self.peek()
        kind = "var"
        if t.k == "name":
            self.nxt(); self.resolve(t)
        elif t.k == "op" and t.v == "(":
            self.nxt(); self.exp(); self.need(")"); kind = "paren"
        else:
            raise LintError("line %d: unexpected symbol near %s" % (t.line, t.v))
        while True:
            t = self.peek()
            if t.k == "op" and t.v == ".":
                self.nxt(); self.name().role = "field"; kind = "var"
            elif t.k == "op" and t.v == "[":
                self.nxt(); self.exp(); self.need("]"); kind = "var"
            elif t.k == "op" and t.v == ":":
                self.nxt(); self.name().role = "field"; self.args(); kind = "call"
            elif (t.k == "op" and t.v in ("(", "{")) or t.k == "str":
                if t.v == "(" and t.nl:
                    self.problems.append("line %d: '(' on a new line after an expression (ambiguous syntax in Luau)" % t.line)
                self.args(); kind = "call"
            else:
                return kind

    def args(self):
        t = self.peek()
        if t.k == "str":
            self.nxt(); return
        if t.k == "op" and t.v == "{":
            self.table(); return
        self.need("(")
        if not self.chk(")"):
            self.explist()
        self.need(")")


def analyse(path):
    src = open(path, encoding="utf-8").read()
    toks, problems = tokenize(src)
    ps = Parser(toks)
    ps.chunk()
    problems += ps.problems
    for f in ps.funcs:
        if f.maxactive > 180:
            problems.append("function at line %d: %d active locals (Luau limit 200)" % (f.line, f.maxactive))
        if len(f.upvals) > 55:
            problems.append("function at line %d: %d upvalues (Lua 5.1 limit 60)" % (f.line, len(f.upvals)))
    return src, toks, ps, problems


def short_names(avoid):
    first = string.ascii_lowercase + string.ascii_uppercase
    rest = first + string.digits + "_"
    for c in first:
        if c not in avoid:
            yield c
    for a in first:
        for b in rest:
            if a + b not in avoid and a + b not in KW:
                yield a + b
    for a in first:
        for b in rest:
            for c in rest:
                if a + b + c not in avoid and a + b + c not in KW:
                    yield a + b + c


def needs_space(a, b):
    if not a:
        return False
    x, y = a[-1], b[0]
    w = string.ascii_letters + string.digits + "_"
    if x in w and y in w:
        return True
    if x == "-" and y == "-":
        return True
    if x == "." and (y == "." or y.isdigit()):
        return True
    if x.isdigit() and y == ".":
        return True
    if x == "[" and y in "[=":
        return True
    if x in "<>=~" and y == "=":
        return True
    return False


def minify(path, out, maxline):
    src, toks, ps, problems = analyse(path)
    if problems:
        print("\n".join(problems)); sys.exit(1)
    avoid = set(ps.globals) | {t.v for t in toks if t.k == "name" and t.role == "field"}
    gen = short_names(avoid)
    for d in sorted(ps.decls, key=lambda d: -d.uses):
        d.new = next(gen)
    lines, cur, prev = [], "", ""
    for t in toks:
        if t.k == "eof":
            break
        s = t.decl.new if t.decl is not None else t.v
        if t.nl and cur and (len(cur) + len(s) + 1 > maxline or len(cur) > maxline * 0.72) and s != "(":
            lines.append(cur); cur, prev = "", ""
        cur += (" " if needs_space(prev, s) else "") + s
        prev = s
    if cur:
        lines.append(cur)
    open(out, "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print("min: %d bytes -> %d bytes, %d lines, longest %d" % (
        len(src), sum(len(l) + 1 for l in lines), len(lines), max(len(l) for l in lines)))


def lint(path):
    src, toks, ps, problems = analyse(path)
    top = ps.funcs[0]
    print("lint %s: %d bytes, %d lines, %d functions, top-level locals %d (peak active %d), max upvalues %d" % (
        path, len(src), src.count("\n") + 1, len(ps.funcs), top.nlocals, top.maxactive,
        max(len(f.upvals) for f in ps.funcs)))
    big = max(ps.funcs, key=lambda f: f.maxactive)
    print("  most locals in one function: %d (line %d)" % (big.maxactive, big.line))
    print("  globals used: " + " ".join(sorted(ps.globals)))
    if problems:
        print("PROBLEMS:\n  " + "\n  ".join(problems)); sys.exit(1)
    print("  OK: no Lua 5.1 / Luau grammar problems found")


if __name__ == "__main__":
    try:
        if sys.argv[1] == "lint":
            lint(sys.argv[2])
        else:
            minify(sys.argv[2], sys.argv[3], int(sys.argv[4]) if len(sys.argv) > 4 else 150)
    except LintError as e:
        print("SYNTAX: " + str(e)); sys.exit(2)
