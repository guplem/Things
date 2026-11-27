// Replays every write shape that the app, the core mutations and the `things` CLI send today, and checks
// that firestore.rules accepts each one, also on minimal and legacy documents. Then checks that a document
// clearly out of shape fails. The documents come from the stored-document fixtures of packages/things_core,
// which the Dart tests keep equal to each model's toMap().
import { after, before, beforeEach, describe, test } from "node:test";
import { readFileSync } from "node:fs";
import { assertFails, assertSucceeds, initializeTestEnvironment } from "@firebase/rules-unit-testing";
import { deleteDoc, doc, setDoc, updateDoc } from "firebase/firestore";

const fixtures = JSON.parse(readFileSync(new URL("../../packages/things_core/test/fixtures/stored_documents.json", import.meta.url), "utf8"));

// The app and the CLI never store `id`, and never store `groupId` on a Thing.
function stored(name) {
  const { id, groupId, ...rest } = fixtures[name];
  return rest;
}

const me = { uid: "u1", email: "u1@example.com" };
const date = "2026-11-27T10:00:00.000Z";
let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: "demo-things-rules-shapes",
    firestore: { rules: readFileSync(new URL("../firestore.rules", import.meta.url), "utf8") },
  });
});

after(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(doc(db, "groups", "g1"), stored("group_full"));
    // A legacy group: no needs, no documentType, and a key that no model has any more.
    await setDoc(doc(db, "groups", "legacy"), { name: "Old", members: [me.uid], color: 5 });
    await setDoc(doc(db, "groups", "g1", "things", "full"), stored("thing_full"));
    await setDoc(doc(db, "groups", "g1", "things", "minimal"), stored("thing_minimal"));
    // A legacy Thing: the early minimal shape plus the old keys `priority` and `completionDate`.
    await setDoc(doc(db, "groups", "g1", "things", "legacy"), { ...stored("thing_minimal"), priority: 0.9, completionDate: "2024-03-05T06:07:08.009Z" });
    await setDoc(doc(db, "users", me.uid), stored("user_full"));
    await setDoc(doc(db, "users", "legacy-user"), { ...stored("user_minimal"), unmetNeeds: ["n1"] });
  });
});

function db(person = me) {
  return env.authenticatedContext(person.uid, { email: person.email, email_verified: true }).firestore();
}

const thing = (id) => doc(db(), "groups", "g1", "things", id);
const thingIds = ["full", "minimal", "legacy"];

// The partial updates of the app (thing_repository.dart) and of the core mutations used by the CLI.
const thingUpdates = {
  "softDelete / reject --delete": { deletionDate: date, updateDate: date },
  "restore from deletion": { deletionDate: null, updateDate: date },
  "complete": { completionDates: [date, date], updateDate: date },
  "remove completion": { completionDates: [], updateDate: date },
  "reject": { lastRejection: date, updateDate: date },
  "durations": { durationMin: 60000000, durationMax: 3600000000, updateDate: date },
  "importance (whole numbers arrive as ints)": { priority: null, importance: 1, updateDate: date },
  "importance (fraction)": { priority: null, importance: 0.25, updateDate: date },
  "schedule": { startDate: date, weeklySchedule: fixtures.thing_full.weeklySchedule, updateDate: date },
  "schedule cleared": { startDate: null, weeklySchedule: null, updateDate: date },
  "schedule with a null list": { weeklySchedule: { list: null }, updateDate: date },
  "frequency": { repetitionsUnit: -1, waitUnit: -2, repetitions: 3, wait: 0, finishDate: null, updateDate: date },
  "dependencies": { dependencies: fixtures.thing_full.dependencies, updateDate: date },
  "needs": { needs: ["n1", "n2"], updateDate: date },
  "dependants update": { lastUpdateOfDependants: date },
  "CLI edit": { name: "New", description: "", importance: 0, durationMin: 0, durationMax: 300000000, startDate: null, finishDate: null, priority: null, updateDate: date },
};

describe("Thing writes that the app and the CLI send today", () => {
  test("create: the full and the default Thing (app create, CLI add, CLI move, app move)", async () => {
    await assertSucceeds(setDoc(thing("new-full"), stored("thing_full")));
    await assertSucceeds(setDoc(thing("new-defaults"), stored("thing_defaults")));
  });

  for (const id of thingIds) {
    test(`full set over the ${id} Thing (thing page save, dependants rewrite)`, async () => {
      await assertSucceeds(setDoc(thing(id), stored("thing_full")));
    });

    for (const [name, fields] of Object.entries(thingUpdates)) {
      test(`update "${name}" on the ${id} Thing`, async () => {
        await assertSucceeds(updateDoc(thing(id), fields));
      });
    }

    test(`delete the ${id} Thing`, async () => {
      await assertSucceeds(deleteDoc(thing(id)));
    });
  }
});

describe("group writes that the app and the CLI send today", () => {
  const group = (id) => doc(db(), "groups", id);

  test("create: the app's new group with only the creator", async () => {
    await assertSucceeds(setDoc(group("new"), { ...stored("group_defaults"), name: "New", members: [me.uid] }));
    await assertSucceeds(setDoc(group("new-full"), stored("group_full")));
  });

  for (const id of ["g1", "legacy"]) {
    test(`full set of the ${id} group (group page save, add need, app move)`, async () => {
      await assertSucceeds(setDoc(group(id), { ...stored("group_full"), needs: [{ id: "n1", name: "Need" }, { id: "n2", name: "Other" }] }));
    });

    test(`update of needs only (CLI move) on the ${id} group`, async () => {
      await assertSucceeds(updateDoc(group(id), { needs: [{ id: "n9", name: "Moved" }] }));
    });

    test(`update of members only (member editor, leave group) on the ${id} group`, async () => {
      await assertSucceeds(updateDoc(group(id), { members: [me.uid] }));
      await assertSucceeds(updateDoc(group(id), { members: [] }));
    });
  }
});

describe("user writes that the app and the CLI send today", () => {
  const user = (id = me.uid) => doc(db(id === me.uid ? me : { uid: id, email: `${id}@example.com` }), "users", id);
  const userUpdates = {
    "auth sync": { displayName: "Me", email: "u1@example.com", photoURL: null },
    "active Thing (app, CLI next --set-active)": { activeThing: "t1", activeThingGroup: "g1", activeThingSetDate: date },
    "active Thing cleared (complete, reject)": { activeThing: null, activeThingGroup: null, activeThingSetDate: date },
    "session": { sessionDuration: 3600000000, sessionStart: date },
    "avoided groups": { avoidedGroups: ["g1", "g2"] },
    "unmet needs": { unmetGroupNeeds: { g1: ["n1"] } },
    "group avoidance type": { groupAvoidanceType: 2 },
    "minimum importance (whole number arrives as an int)": { minimumImportanceRequired: 0 },
    "minimum importance (fraction)": { minimumImportanceRequired: 0.5 },
  };

  test("create: the app's new user with defaults", async () => {
    await assertSucceeds(setDoc(user("new-user"), stored("user_defaults")));
  });

  for (const id of [me.uid, "legacy-user"]) {
    test(`full set of the ${id} user (settings save)`, async () => {
      await assertSucceeds(setDoc(user(id), stored("user_full")));
    });

    for (const [name, fields] of Object.entries(userUpdates)) {
      test(`update "${name}" on the ${id} user`, async () => {
        await assertSucceeds(updateDoc(user(id), fields));
      });
    }
  }
});

describe("writes that are clearly out of shape fail", () => {
  const huge = "x".repeat(200001);

  test("a Thing: an unknown key, a wrong type, or a huge text or list", async () => {
    await assertFails(setDoc(thing("junk"), { ...stored("thing_full"), junk: "x" }));
    await assertFails(updateDoc(thing("full"), { junk: "x" }));
    await assertFails(updateDoc(thing("full"), { name: 5 }));
    await assertFails(updateDoc(thing("full"), { importance: "high" }));
    await assertFails(updateDoc(thing("full"), { completionDates: "today" }));
    await assertFails(updateDoc(thing("full"), { durationMin: "1h" }));
    await assertFails(updateDoc(thing("full"), { weeklySchedule: "daily" }));
    await assertFails(updateDoc(thing("full"), { name: "x".repeat(10001) }));
    await assertFails(updateDoc(thing("full"), { description: huge }));
    await assertFails(updateDoc(thing("full"), { needs: Array.from({ length: 1001 }, (_, i) => `n${i}`) }));
    await assertFails(updateDoc(thing("full"), { updateDate: "x".repeat(1501) }));
  });

  test("a group: an unknown key, a wrong type, or a huge text or list", async () => {
    const ref = doc(db(), "groups", "g1");
    await assertFails(updateDoc(ref, { junk: "x" }));
    await assertFails(updateDoc(ref, { name: ["G"] }));
    await assertFails(updateDoc(ref, { needs: "n1" }));
    await assertFails(updateDoc(ref, { members: "u1" }));
    await assertFails(updateDoc(ref, { description: huge }));
    await assertFails(updateDoc(ref, { needs: Array.from({ length: 1001 }, (_, i) => ({ id: `n${i}`, name: "N" })) }));
  });

  test("a user: an unknown key, a wrong type, or a huge text or list", async () => {
    const ref = doc(db(), "users", me.uid);
    await assertFails(updateDoc(ref, { junk: "x" }));
    await assertFails(updateDoc(ref, { colorSelected: "teal" }));
    await assertFails(updateDoc(ref, { use24hourFormat: "yes" }));
    await assertFails(updateDoc(ref, { avoidedGroups: Array.from({ length: 10001 }, (_, i) => `g${i}`) }));
    await assertFails(updateDoc(ref, { displayName: "x".repeat(10001) }));
  });
});
