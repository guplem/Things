// Replays every write shape that the app, the core mutations and the `things` CLI send today, and checks
// that firestore.rules accepts each one, also on minimal and legacy documents. Then checks that a document
// clearly out of shape fails. The documents come from the stored-document fixtures of packages/things_core,
// which the Dart tests keep equal to each model's toMap().
import { after, before, beforeEach, describe, test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { assertFails, assertSucceeds, initializeTestEnvironment } from "@firebase/rules-unit-testing";
import { arrayRemove, arrayUnion, collection, collectionGroup, deleteDoc, deleteField, doc, getDoc, getDocs, query, runTransaction, setDoc, updateDoc, where, writeBatch } from "firebase/firestore";

const fixture = (name) => JSON.parse(readFileSync(new URL(`../../packages/things_core/test/fixtures/${name}`, import.meta.url), "utf8"));
const fixtures = fixture("stored_documents.json");
// Generated from the core mutations by packages/things_core/test/mutation_writes_fixture_test.dart.
const mutationWrites = fixture("mutation_writes.json");
const emailCases = fixture("email_cases.json");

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
    // Documents that hold a key that no client knows any more.
    await setDoc(doc(db, "groups", "g1", "things", "unknown-key"), { ...stored("thing_full"), oldKey: { any: "value" } });
    await setDoc(doc(db, "groups", "unknown-key"), { ...stored("group_full"), oldKey: 1 });
    await setDoc(doc(db, "users", "unknown-key"), { ...stored("user_full"), oldKey: "x" });
    await setDoc(doc(db, "groups", "g2"), { ...stored("group_full"), name: "Other" });
  });
});

function db(person = me) {
  return env.authenticatedContext(person.uid, { email: person.email, email_verified: true }).firestore();
}

const thing = (id) => doc(db(), "groups", "g1", "things", id);
const thingIds = ["full", "minimal", "legacy", "unknown-key"];

// The partial updates of the core mutations (generated), used by the app and the CLI.
const thingUpdates = { ...mutationWrites.thing };
// The partial updates that the app builds itself in things/lib/module/thing/data/thing_repository.dart.
Object.assign(thingUpdates, {
  "app updateSchedule": { startDate: date, weeklySchedule: fixtures.thing_full.weeklySchedule, updateDate: date },
  "app updateSchedule (cleared)": { startDate: null, weeklySchedule: null, updateDate: date },
  "app updateSchedule (null list)": { weeklySchedule: { list: null }, updateDate: date },
  "app updateFrequency": { repetitionsUnit: -1, waitUnit: -2, repetitions: 3, wait: 0, finishDate: null, updateDate: date },
  "app updateDependencies": { dependencies: fixtures.thing_full.dependencies, updateDate: date },
  "app updateNeeds": { needs: ["n1", "n2"], updateDate: date },
  "app dependantsUpdate": { lastUpdateOfDependants: date },
});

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

  for (const id of ["g1", "legacy", "unknown-key"]) {
    for (const [name, fields] of Object.entries(mutationWrites.group)) {
      test(`update "${name}" on the ${id} group`, async () => {
        await assertSucceeds(updateDoc(group(id), fields));
      });
    }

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

describe("the CLI's group and allow-list writes (things group, things allow-list)", () => {
  const cli = mutationWrites.cliGroup;
  const friend = { uid: "u2", email: "u2@example.com" };

  beforeEach(async () => {
    await env.withSecurityRulesDisabled(async (context) => {
      const db = context.firestore();
      // u2 allowed me to add them; g3 has me and u2, so I can leave it.
      await setDoc(doc(db, "users", friend.uid, "inviters", me.email), { email: me.email, ownerEmail: friend.email });
      await setDoc(doc(db, "groups", "g3"), { ...stored("group_full"), members: [me.uid, friend.uid] });
    });
  });

  test("create: a new group with and without a description", async () => {
    await assertSucceeds(setDoc(doc(db(), "groups", "cli-new"), cli.groupCreate));
    await assertSucceeds(setDoc(doc(db(), "groups", "cli-new-2"), cli.groupCreateNoDescription));
  });

  test("delete: the group where I am the only member", async () => {
    await assertSucceeds(deleteDoc(doc(db(), "groups", "g1")));
  });

  test("leave and remove-member: an array remove on members", async () => {
    await assertSucceeds(updateDoc(doc(db(), "groups", "g3"), { members: arrayRemove(friend.uid) }));
    await assertSucceeds(updateDoc(doc(db(), "groups", "g3"), { members: arrayRemove(me.uid) }));
  });

  test("add-member: the people who allowed me, found with the collection-group query, then an array union on members", async () => {
    const allowed = await assertSucceeds(getDocs(query(collectionGroup(db(), "inviters"), where("email", "==", me.email))));
    assert.deepStrictEqual(allowed.docs.map((d) => d.ref.parent.parent.id), [friend.uid]);
    await assertSucceeds(updateDoc(doc(db(), "groups", "g1"), { members: arrayUnion(friend.uid) }));
  });

  test("add-member of a person who did not allow me fails", async () => {
    await assertFails(updateDoc(doc(db(), "groups", "g1"), { members: arrayUnion("u9") }));
  });

  test("add-need: an array union on needs", async () => {
    for (const id of ["g1", "legacy", "unknown-key"]) {
      await assertSucceeds(updateDoc(doc(db(), "groups", id), { needs: arrayUnion(cli.needUnionElement) }));
    }
  });

  test("allow-list add, then remove, then remove again", async () => {
    const entry = doc(db(), "users", me.uid, "inviters", cli.inviter.email);
    await assertSucceeds(setDoc(entry, cli.inviter));
    await assertSucceeds(deleteDoc(entry));
    await assertSucceeds(deleteDoc(entry));
  });
});

describe("the CLI's real REST bodies, replayed through the emulator's REST endpoint", () => {
  // Generated by packages/things_cli/test/rest_bodies_fixture_test.dart from what the commands send.
  const rest = JSON.parse(readFileSync(new URL("../../packages/things_cli/test/fixtures/rest_bodies.json", import.meta.url), "utf8"));
  const projectId = "demo-things-rules-shapes";
  const base = () => `http://${env.emulators.firestore.host}:${env.emulators.firestore.port}/v1/projects/${projectId}/databases/(default)/documents`;
  // The emulator accepts an unsigned ID token, like the mock tokens of @firebase/rules-unit-testing.
  const part = (value) => Buffer.from(JSON.stringify(value)).toString("base64url");
  const now = Math.floor(Date.now() / 1000);
  const token = `${part({ alg: "none", kid: "fakekid", typ: "JWT" })}.${part({
    iss: `https://securetoken.google.com/${projectId}`,
    aud: projectId,
    iat: now,
    exp: now + 3600,
    auth_time: now,
    sub: rest.uid,
    user_id: rest.uid,
    email: rest.email,
    email_verified: true,
    firebase: { sign_in_provider: "password", identities: {} },
  })}.`;

  beforeEach(async () => {
    await env.withSecurityRulesDisabled(async (context) => {
      for (const [path, data] of Object.entries(rest.seed)) await setDoc(doc(context.firestore(), path), data);
    });
  });

  // "Bearer owner" is the emulator's admin access: it reads the update time that a precondition names.
  async function updateTime(path) {
    const response = await fetch(`${base()}/${path}`, { headers: { Authorization: "Bearer owner" } });
    return (await response.json()).updateTime;
  }

  async function send(request, replace = (text) => text) {
    let text = JSON.stringify(request.body).replaceAll("{{project}}", projectId).replaceAll("{{newId}}", "need-new");
    for (const [placeholder, path] of [...text.matchAll(/\{\{updateTime:([^}]+)\}\}/g)]) text = text.replace(placeholder, await updateTime(path));
    // A create is a POST to the collection, with the id that the CLI chose; the other requests go to the database root.
    const url = request.endpoint === "create" ? `${base()}/${request.path}?documentId=${request.documentId}` : `${base()}:${request.endpoint}`;
    return fetch(url, {
      method: "POST",
      headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
      body: replace(text),
    });
  }

  for (const [name, requests] of Object.entries(rest.scenarios)) {
    test(`things ${name}`, async () => {
      for (const request of requests) {
        const response = await send(request);
        assert.equal(response.status, 200, `${request.endpoint}: ${await response.text()}`);
      }
    });
  }

  test("things group leave with a stale update time fails and changes nothing", async () => {
    const request = rest.scenarios["group leave"].find((r) => r.endpoint === "commit");
    const response = await send(request, (text) => text.replace(/"updateTime":"[^"]+"/, '"updateTime":"2020-01-01T00:00:00.000000Z"'));
    assert.equal(response.status, 400, await response.text());
    const after = await fetch(`${base()}/groups/g1`, { headers: { Authorization: "Bearer owner" } });
    assert.equal((await after.json()).fields.members.arrayValue.values.length, 2);
  });
;
});

describe("user writes that the app and the CLI send today", () => {
  const user = (id = me.uid) => doc(db(id === me.uid ? me : { uid: id, email: `${id}@example.com` }), "users", id);
  const userUpdates = {
    ...mutationWrites.user,
    // The partial updates that the app builds itself in things/lib/module/user/data/user_repository.dart.
    "app updateDatabaseWithFirebaseAuthUserData": { displayName: "Me", email: "u1@example.com", photoURL: null },
    "app updateSessionDuration": { sessionDuration: 3600000000, sessionStart: date },
    "app updateAvoidedGroups": { avoidedGroups: ["g1", "g2"] },
    "app updateUnmetNeeds": { unmetGroupNeeds: { g1: ["n1"] } },
    "app updateGroupAvoidanceType": { groupAvoidanceType: 2 },
    "app updateMinimumImportanceRequired (whole)": { minimumImportanceRequired: 0 },
    "app updateMinimumImportanceRequired (fraction)": { minimumImportanceRequired: 0.5 },
  };

  test("create: the app's new user with defaults", async () => {
    await assertSucceeds(setDoc(user("new-user"), stored("user_defaults")));
  });

  for (const id of [me.uid, "legacy-user", "unknown-key"]) {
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
    await assertFails(updateDoc(ref, { displayName: "x".repeat(10001) }));
  });
});

describe("lists that real use grows without end have no cap", () => {
  test("a Thing completed many times a day for years, and a user who avoided many groups", async () => {
    const many = Array.from({ length: 25000 }, () => date);
    await assertSucceeds(updateDoc(thing("full"), { completionDates: many, updateDate: date }));
    await assertSucceeds(updateDoc(doc(db(), "users", me.uid), { avoidedGroups: Array.from({ length: 12000 }, (_, i) => `g${i}`) }));
  });
});

describe("batched writes that the app and the CLI send", () => {
  test("the CLI's things move: group needs, Thing create, dependant update, user update and delete in one commit", async () => {
    const d = db();
    const batch = writeBatch(d);
    batch.update(doc(d, "groups", "g2"), { needs: [{ id: "n1", name: "Need" }, { id: "n9", name: "Moved" }] });
    batch.set(doc(d, "groups", "g2", "things", "moved"), { ...stored("thing_full"), creationId: "new" });
    batch.update(doc(d, "groups", "g1", "things", "minimal"), { dependencies: [{ thingId: "moved", groupId: "g2", completionCriteria: 1, dependantThingId: "minimal" }], updateDate: date });
    batch.update(doc(d, "users", me.uid), { activeThing: "moved", activeThingGroup: "g2", activeThingSetDate: date });
    batch.delete(doc(d, "groups", "g1", "things", "full"));
    await assertSucceeds(batch.commit());
  });

  test("the app's deleteHard and its batched set of several Things", async () => {
    const d = db();
    const sets = writeBatch(d);
    for (const id of ["a", "b", "c"]) sets.set(doc(d, "groups", "g1", "things", id), stored("thing_full"));
    await assertSucceeds(sets.commit());
    const deletes = writeBatch(d);
    for (const id of ["a", "b", "c"]) deletes.delete(doc(d, "groups", "g1", "things", id));
    await assertSucceeds(deletes.commit());
  });

  test("access calls: a commit of 25 Thing updates in one group, one get() of the group each (see the PR)", async () => {
    const d = db();
    await env.withSecurityRulesDisabled(async (context) => {
      for (let i = 0; i < 25; i++) await setDoc(doc(context.firestore(), "groups", "g1", "things", `dep${i}`), stored("thing_minimal"));
    });
    const batch = writeBatch(d);
    for (let i = 0; i < 25; i++) batch.update(doc(d, "groups", "g1", "things", `dep${i}`), { dependencies: [], updateDate: date });
    // The emulator accepts this. Production allows 20 access calls per commit; the docs do not say whether
    // repeated get() calls of the same group count once. This is older than issue #67.
    await assertSucceeds(batch.commit());
  });
});

describe("the allow-list emails: the rules accept exactly the emails that UserDirectory.normalizedEmail accepts", () => {
  // The same cases as packages/things_core/test/user_directory_test.dart.
  for (const email of emailCases.valid) {
    test(`accepts ${email}`, async () => {
      const writer = env.authenticatedContext("w", { email, email_verified: true }).firestore();
      await assertSucceeds(setDoc(doc(writer, "users", "w", "inviters", email), { email, ownerEmail: email }));
    });
  }
  for (const email of emailCases.invalid) {
    test(`refuses ${email}`, async () => {
      const writer = env.authenticatedContext("w", { email, email_verified: true }).firestore();
      // The document ID cannot hold a "/", so this case puts the email only in ownerEmail.
      await assertFails(setDoc(doc(writer, "users", "w", "inviters", "valid@example.com"), { email: "valid@example.com", ownerEmail: email }));
      if (!email.includes("/")) {
        const valid = env.authenticatedContext("w", { email: "valid@example.com", email_verified: true }).firestore();
        await assertFails(setDoc(doc(valid, "users", "w", "inviters", email), { email, ownerEmail: "valid@example.com" }));
      }
    });
  }
});

describe("deleting a group together with its Things (issue #87)", () => {
  // GroupDeletion.run in packages/things_core, as the app writes it (things/lib/module/group/data/group_repository.dart):
  // each dependant in a transaction, the Things in commits of at most 10 until none is left, then one transaction for
  // the user and the group. The values come from the core (generated by mutation_writes_fixture_test.dart).
  const plan = mutationWrites.groupDeletion;
  const groupId = plan.groupId;
  const thingCount = 25;

  beforeEach(async () => {
    await env.withSecurityRulesDisabled(async (context) => {
      const d = context.firestore();
      await setDoc(doc(d, "groups", groupId), { ...stored("group_full"), name: "Doomed", members: [me.uid] });
      for (let i = 0; i < thingCount; i++) await setDoc(doc(d, "groups", groupId, "things", `t${i}`), stored("thing_full"));
      // A legacy dependant: the early minimal shape, the old key `priority`, and no `updateDate`.
      await setDoc(doc(d, "groups", "g1", "things", "dependant"), {
        ...stored("thing_minimal"),
        priority: 0.9,
        dependencies: [
          { thingId: "t0", groupId, completionCriteria: 1, dependantThingId: "dependant" },
          { thingId: "x", groupId: "g2", completionCriteria: 1, dependantThingId: "dependant" },
        ],
      });
      await updateDoc(doc(d, "users", me.uid), {
        activeThing: "t0",
        activeThingGroup: groupId,
        avoidedGroups: [groupId, "g2"],
        unmetGroupNeeds: { [groupId]: ["n1"], g2: ["n2"] },
      });
    });
  });

  async function updateDependant(d) {
    const reference = doc(d, "groups", "g1", "things", "dependant");
    await runTransaction(d, async (transaction) => {
      await transaction.get(reference);
      transaction.update(reference, mutationWrites.thing["GroupDeletion.dependantFields"]);
    });
  }

  async function deleteRound(d) {
    const ids = (await getDocs(collection(d, "groups", groupId, "things"))).docs.map((document) => document.id);
    for (let start = 0; start < ids.length; start += plan.maxThingWritesPerCommit) {
      const batch = writeBatch(d);
      for (const id of ids.slice(start, start + plan.maxThingWritesPerCommit)) batch.delete(doc(d, "groups", groupId, "things", id));
      await batch.commit();
    }
    return ids.length;
  }

  async function finish(d) {
    await runTransaction(d, async (transaction) => {
      const group = doc(d, "groups", groupId);
      const user = doc(d, "users", me.uid);
      await transaction.get(group);
      await transaction.get(user);
      transaction.update(user, {
        ...plan.activeThingFields,
        [plan.arrayRemoveFrom]: arrayRemove(groupId),
        [`${plan.deleteKeyOf}.${groupId}`]: deleteField(),
      });
      transaction.delete(group);
    });
  }

  async function remaining() {
    let left = 0;
    await env.withSecurityRulesDisabled(async (context) => {
      left = (await getDocs(collection(context.firestore(), "groups", groupId, "things"))).size + ((await getDoc(doc(context.firestore(), "groups", groupId))).exists() ? 1 : 0);
    });
    return left;
  }

  async function storedUser() {
    let data;
    await env.withSecurityRulesDisabled(async (context) => {
      data = (await getDoc(doc(context.firestore(), "users", me.uid))).data();
    });
    return data;
  }

  // The emulator does not enforce the limit of 20 rules access calls per commit (see issue #84), so these tests
  // prove the order and the resume, not the batch size. GroupDeletion.maxThingWritesPerCommit keeps each commit
  // at 10 get() calls of a group, which stays under the documented limit even if repeated calls are not cached.
  test("the legacy dependant, then the Things in commits of 10, then the user and the group: every write passes", async () => {
    const d = db();
    await assertSucceeds(updateDependant(d));
    assert.equal(await deleteRound(d), thingCount);
    assert.equal(await deleteRound(d), 0);
    await assertSucceeds(finish(d));
    assert.equal(await remaining(), 0);
    const user = await storedUser();
    assert.equal(user.activeThing, null);
    assert.deepEqual(user.avoidedGroups, ["g2"]);
    assert.deepEqual(user.unmetGroupNeeds, { g2: ["n2"] });
  });

  test("a Thing added during the run: the next round finds it, and the group goes only after it", async () => {
    const d = db();
    await deleteRound(d);
    await assertSucceeds(setDoc(doc(d, "groups", groupId, "things", "added"), stored("thing_defaults")));
    assert.equal(await deleteRound(d), 1);
    assert.equal(await deleteRound(d), 0);
    await assertSucceeds(finish(d));
    assert.equal(await remaining(), 0);
  });

  test("a failure halfway: the group and the rest stay reachable, and running the deletion again finishes it", async () => {
    const d = db();
    const batch = writeBatch(d);
    for (let i = 0; i < 10; i++) batch.delete(doc(d, "groups", groupId, "things", `t${i}`));
    await assertSucceeds(batch.commit());
    // The run stops here. The next run reads what is left.
    await assertSucceeds(getDoc(doc(d, "groups", groupId, "things", "t10")));
    assert.equal(await deleteRound(d), thingCount - 10);
    await assertSucceeds(finish(d));
    assert.equal(await remaining(), 0);
  });

  test("the app's reads before the delete: a member can read the group and list and count its Things on the server", async () => {
    const { getCountFromServer } = await import("firebase/firestore");
    const things = collection(db(), "groups", groupId, "things");
    await assertSucceeds(getDoc(doc(db(), "groups", groupId)));
    const listed = await assertSucceeds(getDocs(things));
    const counted = await assertSucceeds(getCountFromServer(things));
    if (listed.size !== thingCount || counted.data().count !== thingCount) throw new Error("The app would plan without every Thing.");
    await assertFails(getDocs(collection(env.authenticatedContext("stranger", { email: "s@example.com", email_verified: true }).firestore(), "groups", groupId, "things")));
  });

  test("why the group goes last: once it is gone, nobody can delete or read its Things", async () => {
    const d = db();
    await assertSucceeds(deleteDoc(doc(d, "groups", groupId)));
    await assertFails(deleteDoc(doc(d, "groups", groupId, "things", "t1")));
    await assertFails(getDoc(doc(d, "groups", groupId, "things", "t1")));
  });
});
