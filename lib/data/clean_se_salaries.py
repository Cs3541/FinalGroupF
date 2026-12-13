"""Phase 1 data cleaning for Software_Engineer_Salaries.csv.

Usage:  python clean_se_salaries.py Software_Engineer_Salaries.csv Software_Engineer_Salaries_clean.csv

Steps (printed with counts when it runs):
  1. Normalize text: trim spaces, turn non-breaking spaces into normal ones,
     fix broken dashes ("â€“" -> "–").
  2. Drop incomplete rows: missing Company, Location or Salary.
     (Every row missing Company Score is also missing Salary, so this covers it.)
  3. Drop improperly formatted salaries: anything that can't be parsed.
  4. Parse salary into numbers: Min/Max/Avg annual USD. Hourly pay is
     converted with 2080 hours/year; a single value becomes min = max.
  5. Drop implausible salaries: annual average under $20K (e.g. "$6K - $7K").
  6. Drop exact duplicate rows.
Original columns are kept; four columns are added at the end.
"""
import csv
import re
import sys

HOURS_PER_YEAR = 2080
MIN_PLAUSIBLE_ANNUAL = 20_000

MOJIBAKE = {"â€“": "–", "â€”": "—", "â€™": "’", "\xa0": " "}

SALARY_RE = re.compile(
    r"^\$(?P<lo>[\d.]+)(?P<lo_k>K)?"          # $68K  or  $50.00
    r"(?:\s*-\s*\$(?P<hi>[\d.]+)(?P<hi_k>K)?)?"  # optional  - $94K
    r"\s*(?P<hourly>Per Hour)?"
    r"\s*\((?P<source>Glassdoor|Employer) est\.\)$"
)


def clean_text(value: str) -> str:
    for bad, good in MOJIBAKE.items():
        value = value.replace(bad, good)
    return " ".join(value.split())


def parse_salary(text: str):
    """Returns (min, max, source) in annual USD, or None if unparseable."""
    m = SALARY_RE.match(text)
    if not m:
        return None

    def amount(num, k):
        value = float(num) * (1000 if k else 1)
        return value * HOURS_PER_YEAR if m.group("hourly") else value

    lo = amount(m.group("lo"), m.group("lo_k"))
    hi = amount(m.group("hi"), m.group("hi_k")) if m.group("hi") else lo
    return lo, hi, m.group("source")


def main(src, dst):
    with open(src, newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        columns = reader.fieldnames
        rows = [{k: clean_text(v or "") for k, v in r.items()} for r in reader]
    print(f"Loaded {len(rows)} rows")

    before = len(rows)
    rows = [r for r in rows
            if r["Company"] and r["Location"] and r["Salary"]]
    print(f"Removed {before - len(rows)} incomplete rows "
          "(missing Company, Location or Salary)")

    parsed, bad_format, implausible = [], 0, 0
    for r in rows:
        result = parse_salary(r["Salary"])
        if result is None:
            bad_format += 1
            continue
        lo, hi, source = result
        avg = (lo + hi) / 2
        if avg < MIN_PLAUSIBLE_ANNUAL:
            implausible += 1
            continue
        r["Min Salary"] = round(lo)
        r["Max Salary"] = round(hi)
        r["Avg Salary"] = round(avg)
        r["Estimate Source"] = source
        parsed.append(r)
    print(f"Removed {bad_format} rows with improperly formatted salary")
    print(f"Removed {implausible} rows with implausible salary "
          f"(avg < ${MIN_PLAUSIBLE_ANNUAL:,})")

    seen, unique = set(), []
    for r in parsed:
        key = tuple(r[c] for c in columns)
        if key not in seen:
            seen.add(key)
            unique.append(r)
    print(f"Removed {len(parsed) - len(unique)} exact duplicate rows")

    out_cols = columns + ["Min Salary", "Max Salary", "Avg Salary",
                          "Estimate Source"]
    with open(dst, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=out_cols)
        writer.writeheader()
        writer.writerows(unique)
    print(f"Wrote {len(unique)} clean rows to {dst}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
