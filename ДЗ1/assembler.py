#!/usr/bin/env python3
"""
Custom Assembler — Variant 10 (Group ИУ5-56Б)
Features:
  - Labels and comments (// and ;)
  - Decimal and hex (0x) constants
  - Pseudo-instructions: MOV, NOP
Two-pass assembly.
"""

import sys
import re

# ============================================================
# ISA Definition (ISA Freeze)
# ============================================================

OPCODES = {
    "ADD":   0b0001,
    "SUB":   0b0010,
    "LDI":   0b0011,
    "STORE": 0b0100,
    "LOAD":  0b0101,
    "JMP":   0b0110,
    "JZ":    0b0111,
    "JNZ":   0b1000,
    "HALT":  0b1111,
}

ARG_COUNTS = {
    "ADD": 3, "SUB": 3, "LDI": 2, "STORE": 2, "LOAD": 2,
    "JMP": 1, "JZ": 2, "JNZ": 2, "HALT": 0,
}

# Pseudo-instruction expansions (each returns a list of real instruction strings)
def expand_pseudo(mnemonic, args):
    if mnemonic == "MOV":
        if len(args) != 2:
            raise ValueError(f"MOV expects 2 args, got {len(args)}: {args}")
        return [f"ADD {args[0]}, {args[1]}, R0"]
    if mnemonic == "NOP":
        if len(args) != 0:
            raise ValueError(f"NOP expects 0 args, got {len(args)}")
        return ["ADD R0, R0, R0"]
    # not a pseudo — pass through
    if args:
        return [f"{mnemonic} " + ", ".join(args)]
    return [mnemonic]


# ============================================================
# Parsing helpers
# ============================================================

def strip_comments(line: str) -> str:
    """Remove // and ; comments, strip whitespace."""
    for marker in ("//", ";"):
        idx = line.find(marker)
        if idx != -1:
            line = line[:idx]
    return line.strip()

def parse_number(token: str) -> int:
    token = token.strip()
    if token.lower().startswith("0x"):
        return int(token, 16)
    if token.lower().startswith("0b"):
        return int(token, 2)
    return int(token, 10)

def parse_register(token: str) -> int:
    token = token.strip().upper()
    m = re.fullmatch(r"R(\d+)", token)
    if not m:
        raise ValueError(f"Invalid register '{token}' (expected R0..R15)")
    num = int(m.group(1))
    if not 0 <= num <= 15:
        raise ValueError(f"Register out of range (R0..R15): '{token}'")
    return num

def parse_line(line: str):
    parts = line.replace(",", " ").split()
    if not parts:
        return None, []
    return parts[0].upper(), parts[1:]


# ============================================================
# Encoding
# ============================================================

def encode(mnemonic, args, symtab, addr):
    expected = ARG_COUNTS.get(mnemonic)
    if expected is None:
        raise ValueError(f"Unknown instruction '{mnemonic}'")
    if len(args) != expected:
        raise ValueError(
            f"{mnemonic} expects {expected} arg(s), got {len(args)}: {args}"
        )

    if mnemonic in ("ADD", "SUB"):
        rd, rs1, rs2 = (parse_register(a) for a in args)
        return (OPCODES[mnemonic] << 12) | (rd << 8) | (rs1 << 4) | rs2

    if mnemonic == "LDI":
        rd = parse_register(args[0])
        imm = parse_number(args[1])
        if not 0 <= imm <= 0xFF:
            raise ValueError(f"LDI immediate out of range (0..255): {imm}")
        return (OPCODES["LDI"] << 12) | (rd << 8) | imm

    if mnemonic == "STORE":
        rs = parse_register(args[0])
        a = parse_number(args[1])
        if not 0 <= a <= 0xFF:
            raise ValueError(f"STORE address out of range (0..255): {a}")
        return (OPCODES["STORE"] << 12) | (rs << 8) | a

    if mnemonic == "LOAD":
        rd = parse_register(args[0])
        a = parse_number(args[1])
        if not 0 <= a <= 0xFF:
            raise ValueError(f"LOAD address out of range (0..255): {a}")
        return (OPCODES["LOAD"] << 12) | (rd << 8) | a

    if mnemonic == "JMP":
        label = args[0]
        if label not in symtab:
            raise ValueError(f"Unknown label '{label}'")
        target = symtab[label]
        if not 0 <= target <= 0xFF:
            raise ValueError(f"JMP target out of range (0..255): {label}={target}")
        return (OPCODES["JMP"] << 12) | target

    if mnemonic in ("JZ", "JNZ"):
        rs = parse_register(args[0])
        label = args[1]
        if label not in symtab:
            raise ValueError(f"Unknown label '{label}'")
        target = symtab[label]
        if not 0 <= target <= 0xFF:
            raise ValueError(f"{mnemonic} target out of range (0..255): {label}={target}")
        return (OPCODES[mnemonic] << 12) | (rs << 8) | target

    if mnemonic == "HALT":
        return OPCODES["HALT"] << 12

    raise ValueError(f"Unknown instruction '{mnemonic}'")


# ============================================================
# Two-pass assembler
# ============================================================

def assemble(source_lines):
    # ---------- PASS 1: labels + expand pseudo ----------
    symtab = {}
    clean = []       # (address, mnemonic, args, lineno)
    address = 0

    for lineno, raw in enumerate(source_lines, 1):
        line = strip_comments(raw)
        if not line:
            continue

        # extract one or more labels at start of line
        while True:
            m = re.match(r"^([A-Za-z_][A-Za-z0-9_]*)\s*:\s*(.*)$", line)
            if not m:
                break
            label = m.group(1)
            if label in symtab:
                raise ValueError(f"Line {lineno}: duplicate label '{label}'")
            symtab[label] = address
            line = m.group(2).strip()
            if not line:
                break

        if not line:
            continue

        mnemonic, args = parse_line(line)
        if mnemonic is None:
            continue

        try:
            expanded = expand_pseudo(mnemonic, args)
        except ValueError as e:
            raise ValueError(f"Line {lineno}: {e}")

        for exp in expanded:
            exp_m, exp_args = parse_line(exp)
            if exp_m not in OPCODES:
                raise ValueError(
                    f"Line {lineno}: unknown instruction '{exp_m}' "
                    f"(expanded from '{mnemonic}')"
                )
            clean.append((address, exp_m, exp_args, lineno))
            address += 1

    # ---------- PASS 2: encode ----------
    words = []
    for addr, mnemonic, args, lineno in clean:
        try:
            words.append(encode(mnemonic, args, symtab, addr))
        except ValueError as e:
            raise ValueError(f"Line {lineno}: {e}")

    return words, symtab, clean


# ============================================================
# Output
# ============================================================

def write_bin(words, path):
    with open(path, "w") as f:
        for w in words:
            f.write(f"{w:016b}\n")

def write_hex(words, path):
    with open(path, "w") as f:
        for w in words:
            f.write(f"{w:04X}\n")


def main():
    if len(sys.argv) < 2:
        print("Usage: python assembler.py program.asm [output_prefix]")
        sys.exit(1)

    src = sys.argv[1]
    prefix = sys.argv[2] if len(sys.argv) > 2 else "firmware"

    with open(src) as f:
        lines = f.readlines()

    try:
        words, symtab, clean = assemble(lines)
    except ValueError as e:
        print(f"Assembly error: {e}", file=sys.stderr)
        sys.exit(1)

    write_bin(words, f"{prefix}.bin")
    write_hex(words, f"{prefix}.hex")

    print(f"Success: {len(words)} instruction(s) assembled.")
    print(f"Output: {prefix}.bin, {prefix}.hex")
    print("\nSymbol table:")
    for name, addr in symtab.items():
        print(f"  {name:12s} = 0x{addr:02X} ({addr})")


if __name__ == "__main__":
    main()