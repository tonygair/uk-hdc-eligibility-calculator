#!/usr/bin/env python3
"""
Generate a component-tier test driver from a Kevin TestCases JSON file.

Output: a single Ada procedure that exercises every case sequentially.
Exit code follows Kevin's componentprobe convention:
  0                          all cases / all checks passed
  100 + 10*case + check_idx  case_index `case`, check_index `check_idx` failed

Usage:
  python3 gen_test_driver.py test_cases.json > test_driver.adb
"""
import json
import sys

if len(sys.argv) < 2:
    print("usage: gen_test_driver.py test_cases.json", file=sys.stderr)
    sys.exit(2)

with open(sys.argv[1]) as f:
    tc = json.load(f)

pkg = tc["package"]
with_clauses = tc.get("with_clauses", [pkg])
use_clauses = tc.get("use_clauses", [pkg])
cases = tc["cases"]

# Naming: stem the package
unit = pkg.lower().replace(".", "_")
driver_name = f"Test_{pkg.replace('.', '_')}_Component"

out = []
out.append("--  Machine-generated component-tier test driver.")
out.append(f"--  Source of truth: {sys.argv[1]}")
out.append("--  Exit code: 0 if all pass; 100+10*case+check on first failure.")
out.append("")
out.append("with Ada.Command_Line; use Ada.Command_Line;")
out.append("with Ada.Text_IO;      use Ada.Text_IO;")
for w in with_clauses:
    out.append(f"with {w};")
for u in use_clauses:
    out.append(f"use {u};")
out.append("")
out.append(f"procedure {driver_name} is")
out.append("begin")
for case_idx, c in enumerate(cases):
    name = c["name"]
    decls = c.get("decls", [])
    call = c.get("call")
    calls = c.get("calls", [])
    checks = c["checks"]

    out.append(f"   --  Case {case_idx}: {name}")
    out.append("   declare")
    for d in decls:
        out.append(f"      {d};")
    out.append("   begin")
    if calls:
        for line in calls:
            out.append(f"      {line};")
    if call:
        out.append(f"      {call};")
    for chk_idx, expr in enumerate(checks):
        exit_code = 100 + 10 * case_idx + chk_idx
        out.append(f"      if not ({expr}) then")
        out.append(
            f'         Put_Line (Standard_Error, "FAIL case={case_idx} ({name}) check={chk_idx}: {expr}");'
        )
        out.append(f"         Set_Exit_Status ({exit_code});")
        out.append(f"         return;")
        out.append(f"      end if;")
    out.append("   end;")
    out.append("")
out.append('   Put_Line ("PASS — all cases / all checks");')
out.append("   Set_Exit_Status (0);")
out.append(f"end {driver_name};")
print("\n".join(out))
