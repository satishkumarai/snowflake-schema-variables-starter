# Copyright 2026 Snowflake Chronicles
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

"""Checks every SQL file in sql/ for the mistakes this repo teaches you to avoid.

  python scripts/check_sql.py

Rules:
  1. Every .sql and .py file starts with the Apache 2.0 license header.
  2. Schema variables use the full name: $DATABASE.SCHEMA.NAME.
     A short $NAME can be overridden by any user's session variable.
     A line can opt out with the comment `lint: allow-short-name` (used for demos).
  3. No CREATE OR REPLACE VARIABLE: it resets the value, and UNDROP was
     not supported for schema variables in testing.
  4. No schema variables inside a dynamic table (forces FULL refresh).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
HEADER = "Licensed under the Apache License, Version 2.0"
# A $ reference that is not $$, not SYSTEM$..., not $1 (positional).
VAR_REF = re.compile(r"(?<![\w$])\$(?!\$)(?!\d)([A-Za-z_][\w]*(?:\.[\w]+)*)")
REPLACE_VAR = re.compile(r"CREATE\s+OR\s+REPLACE\s+VARIABLE", re.I)
DT_WITH_VAR = re.compile(r"CREATE[^;]*DYNAMIC\s+TABLE[^;]*(?<![\w$])\$[A-Za-z_]", re.I | re.S)


def strip_comment(line: str) -> str:
    return line.split("--", 1)[0]


def check_file(path: Path) -> list[str]:
    text = path.read_text()
    rel = path.relative_to(ROOT)
    errors = []
    if HEADER not in text[:800]:
        errors.append(f"{rel}: missing Apache 2.0 license header")
    if path.suffix != ".sql":
        return errors
    for n, line in enumerate(text.splitlines(), 1):
        code = strip_comment(line)
        if "lint: allow-short-name" not in line:
            for m in VAR_REF.finditer(code):
                if m.group(1).count(".") != 2:
                    errors.append(f"{rel}:{n}: ${m.group(1)} should be $DATABASE.SCHEMA.NAME")
        if REPLACE_VAR.search(code):
            errors.append(f"{rel}:{n}: use CREATE VARIABLE IF NOT EXISTS, not CREATE OR REPLACE")
    no_comments = "\n".join(strip_comment(l) for l in text.splitlines())
    if DT_WITH_VAR.search(no_comments):
        errors.append(f"{rel}: dynamic table references a schema variable (forces FULL refresh)")
    return errors


def main() -> int:
    files = sorted(ROOT.glob("sql/*.sql")) + sorted(ROOT.glob("scripts/*.py"))
    errors = [e for f in files for e in check_file(f)]
    for e in errors:
        print(e)
    print(f"checked {len(files)} files: {len(errors)} problem(s)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
