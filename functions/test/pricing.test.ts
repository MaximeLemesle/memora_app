import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { join } from "node:path";

import { quote } from "../src/pricing";

const fixture = JSON.parse(
  readFileSync(join(__dirname, "..", "..", "..", "test", "fixtures", "pricing_cases.json"), "utf8"),
) as { cases: { pages: number; copies: number; firstOrder: boolean; total: number }[] };

for (const c of fixture.cases) {
  test(`price ${c.pages} pages × ${c.copies}${c.firstOrder ? " (first order)" : ""}`, () => {
    assert.equal(quote(c.pages, c.copies, c.firstOrder).totalCents, c.total);
  });
}

test("copies below 1 are refused", () => {
  assert.throws(() => quote(24, 0, false));
});
