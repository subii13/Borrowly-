import { afterAll, describe, expect, it } from "vitest";
import { testDb as db } from "../support/fixtures";

afterAll(() => db.$disconnect());

describe("database exposure (Supabase Data API)", () => {
  // Fails when a new migration adds a table without ENABLE ROW LEVEL SECURITY.
  it("has Row Level Security enabled on every public table", async () => {
    const tables = await db.$queryRaw<{ tablename: string; rowsecurity: boolean }[]>`
      SELECT tablename::text, rowsecurity FROM pg_tables WHERE schemaname = 'public'`;
    expect(tables.length).toBeGreaterThan(20);
    expect(tables.filter((t) => !t.rowsecurity).map((t) => t.tablename)).toEqual([]);
  });
});
