"""Write ICU's own spellout of a set of numbers, for test-numerals.R to compare.

NOT RUN AT BUILD, CHECK OR RUN TIME; `data-raw/` is in .Rbuildignore. It needs
PyICU, which stringi does not expose RuleBasedNumberFormat through, so the
comparison cannot be made from R directly. Run it by hand:

    python3 data-raw/numerals-oracle.py > tests/testthat/fixtures/numerals-icu.csv

The numbers are fixed rather than drawn afresh, so the fixture only changes
when this script or ICU does: every number below 200, the boundary cases of
each myriad, and a seeded draw across magnitudes up to 2^53. The script
records the ICU and Unicode versions in a comment line.
"""
import csv
import random
import sys

import icu

RULESETS = [
    ("zh", "%spellout-cardinal"),
    ("zh", "%spellout-cardinal-financial"),
    ("zh_Hant", "%spellout-cardinal"),
    ("zh_Hant", "%spellout-cardinal-financial"),
    ("ja", "%spellout-cardinal"),
    ("ja", "%spellout-cardinal-financial"),
    ("ko", "%spellout-cardinal-sinokorean"),
    ("ko", "%spellout-cardinal-financial"),
    ("ko", "%spellout-cardinal-native"),
]


def numbers():
    out = set(range(0, 200))
    for k in range(1, 16):
        base = 10 ** k
        for m in (1, 2, 9, 10, 11, 15, 99, 100, 101, 110, 1000, 1001, 1010):
            for off in (0, 1, 10, 15, 100, 1000, 10000):
                v = base * m + off
                if v < 2 ** 53:
                    out.add(v)
    rng = random.Random(20261216)
    for _ in range(400):
        digits = rng.randint(1, 15)
        out.add(rng.randrange(10 ** (digits - 1), 10 ** digits))
    # numbers whose groups are zero in the middle, which is where the
    # Chinese zero rule is decided
    for hi in (1, 12, 1001):
        for mid in (0, 1, 10, 100, 1000, 1001):
            for lo in (0, 1, 15, 300, 4000):
                out.add(hi * 10 ** 8 + mid * 10 ** 4 + lo)
                out.add(hi * 10 ** 12 + mid * 10 ** 4 + lo)
    out.add(2 ** 53 - 1)
    return sorted(out)


def main():
    w = csv.writer(sys.stdout, lineterminator="\n")
    sys.stdout.write("# ICU %s, Unicode %s, PyICU %s\n"
                     % (icu.ICU_VERSION, icu.UNICODE_VERSION, icu.VERSION))
    w.writerow(["locale", "ruleset", "number", "icu"])
    nums = numbers()
    for loc, rs in RULESETS:
        f = icu.RuleBasedNumberFormat(icu.URBNFRuleSetTag.SPELLOUT,
                                      icu.Locale(loc))
        f.setDefaultRuleSet(rs)
        for n in nums:
            w.writerow([loc, rs, str(n), f.format(n)])
        for d in ("0.5", "3.05", "3.14", "12.001", "-5", "-0.25", "100.1"):
            w.writerow([loc, rs, d, f.format(float(d))])


if __name__ == "__main__":
    main()
