// Tests of things/firestore.rules. Run them with `npm test` in this folder: the script starts the
// Firestore emulator, runs these tests against it, and stops it.
import { after, before, beforeEach, describe, test } from "node:test";
import { readFileSync } from "node:fs";
import { assertFails, assertSucceeds, initializeTestEnvironment } from "@firebase/rules-unit-testing";
import { collection, collectionGroup, deleteDoc, doc, getDoc, getDocs, limit, query, setDoc, updateDoc, where } from "firebase/firestore";

const alice = { uid: "alice", email: "alice@example.com" };
const bob = { uid: "bob", email: "bob@example.com" };
const carol = { uid: "carol", email: "carol@example.com" };

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: "demo-things-rules",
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
    for (const person of [alice, bob]) {
      await setDoc(doc(db, "users", person.uid), {
        email: person.email,
        displayName: person.uid,
        photoURL: null,
        colorSelected: 1,
        activeThing: "thing-1",
        activeThingGroup: "group-1",
        avoidedGroups: ["group-1"],
        sessionDuration: 3600,
      });
      await setDoc(doc(db, "publicProfiles", person.uid), { displayName: person.uid, photoURL: null, colorSelected: 1 });
    }
    // Alice allows Bob to add her to groups. Nobody allows Carol.
    await setDoc(doc(db, "users", alice.uid, "inviters", bob.email), { email: bob.email });
    await setDoc(doc(db, "users", carol.uid, "inviters", "dave@example.com"), { email: "dave@example.com" });
    await setDoc(doc(db, "groups", "group-1"), { members: [alice.uid] });
    await setDoc(doc(db, "groups", "group-1", "things", "thing-1"), { title: "A Thing" });
  });
});

function as(person, { emailVerified = true } = {}) {
  return env.authenticatedContext(person.uid, { email: person.email, email_verified: emailVerified }).firestore();
}

function whoAllowed(db, email) {
  return getDocs(query(collectionGroup(db, "inviters"), where("email", "==", email)));
}

describe("users", () => {
  test("a signed-in user cannot list the users collection", async () => {
    await assertFails(getDocs(collection(as(bob), "users")));
  });

  test("a signed-in user cannot query the users collection", async () => {
    await assertFails(getDocs(query(collection(as(bob), "users"), where("email", "==", alice.email))));
    await assertFails(getDocs(query(collection(as(bob), "users"), where("displayName", ">=", "a"), limit(1))));
  });

  test("a signed-in user cannot read another user's document (active Thing, groups, session settings)", async () => {
    await assertFails(getDoc(doc(as(bob), "users", alice.uid)));
  });

  test("a signed-out person cannot read a user document", async () => {
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), "users", alice.uid)));
  });

  test("a user can read and write their own document", async () => {
    await assertSucceeds(getDoc(doc(as(alice), "users", alice.uid)));
    await assertSucceeds(updateDoc(doc(as(alice), "users", alice.uid), { activeThing: null }));
    await assertSucceeds(setDoc(doc(as({ uid: "new", email: "new@example.com" }), "users", "new"), { colorSelected: 2 }));
  });

  test("a user cannot write another user's document", async () => {
    await assertFails(updateDoc(doc(as(bob), "users", alice.uid), { activeThing: null }));
  });
});

describe("publicProfiles", () => {
  test("a signed-in user can read one profile by its ID", async () => {
    await assertSucceeds(getDoc(doc(as(bob), "publicProfiles", alice.uid)));
  });

  test("a signed-out person cannot read a profile", async () => {
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), "publicProfiles", alice.uid)));
  });

  test("nobody can list or query the profiles", async () => {
    await assertFails(getDocs(collection(as(bob), "publicProfiles")));
    await assertFails(getDocs(query(collection(as(bob), "publicProfiles"), where("displayName", "==", alice.uid))));
  });

  test("a user can write their own profile with the public fields only", async () => {
    await assertSucceeds(setDoc(doc(as(alice), "publicProfiles", alice.uid), { displayName: "Alice", photoURL: "https://x/y.png", colorSelected: 3 }));
    await assertFails(setDoc(doc(as(alice), "publicProfiles", alice.uid), { displayName: "Alice", email: alice.email }));
  });

  test("a profile holds only values of the right type and size", async () => {
    const own = doc(as(alice), "publicProfiles", alice.uid);
    await assertSucceeds(setDoc(own, { displayName: null, photoURL: null, colorSelected: 1 }));
    await assertFails(setDoc(own, { displayName: "Alice", photoURL: null, colorSelected: "red" }));
    await assertFails(setDoc(own, { displayName: "Alice", photoURL: 5, colorSelected: 1 }));
    await assertFails(setDoc(own, { displayName: "x".repeat(201), photoURL: null, colorSelected: 1 }));
    await assertFails(setDoc(own, { displayName: "Alice", photoURL: "https://x/" + "y".repeat(2048), colorSelected: 1 }));
  });

  test("a user cannot write another user's profile", async () => {
    await assertFails(setDoc(doc(as(bob), "publicProfiles", alice.uid), { displayName: "Not Alice" }));
    await assertFails(deleteDoc(doc(as(bob), "publicProfiles", alice.uid)));
  });
});

describe("inviters (the allow-list of who may add a user to groups)", () => {
  test("a user with a verified email can find the users who allowed that email", async () => {
    const snapshot = await assertSucceeds(whoAllowed(as(bob), bob.email));
    const owners = snapshot.docs.map((d) => d.ref.parent.parent.id);
    if (owners.length !== 1 || owners[0] !== alice.uid) throw new Error(`Expected only alice, got ${owners}`);
  });

  test("the email of the sign-in token matches in any letter case", async () => {
    await assertSucceeds(whoAllowed(as({ uid: bob.uid, email: "Bob@Example.com" }), bob.email));
  });

  test("a token without an email, or with a non-boolean email_verified claim, cannot ask", async () => {
    const noEmail = env.authenticatedContext(bob.uid).firestore();
    await assertFails(whoAllowed(noEmail, bob.email));
    const stringClaim = env.authenticatedContext(bob.uid, { email: bob.email, email_verified: "true" }).firestore();
    await assertFails(whoAllowed(stringClaim, bob.email));
  });

  test("a user cannot ask who allowed another email", async () => {
    await assertFails(whoAllowed(as(carol), bob.email));
  });

  test("a user with an unverified email cannot ask who allowed it", async () => {
    await assertFails(whoAllowed(as(bob, { emailVerified: false }), bob.email));
  });

  test("nobody can list all the allow-lists, or another user's allow-list", async () => {
    await assertFails(getDocs(collectionGroup(as(bob), "inviters")));
    await assertFails(getDocs(collection(as(bob), "users", alice.uid, "inviters")));
    await assertFails(getDoc(doc(as(bob), "users", alice.uid, "inviters", bob.email)));
  });

  test("a user can read and change their own allow-list", async () => {
    await assertSucceeds(getDocs(collection(as(alice), "users", alice.uid, "inviters")));
    await assertSucceeds(setDoc(doc(as(alice), "users", alice.uid, "inviters", carol.email), { email: carol.email }));
    await assertSucceeds(deleteDoc(doc(as(alice), "users", alice.uid, "inviters", bob.email)));
  });

  test("an allow-list entry holds only its own normalized email", async () => {
    await assertFails(setDoc(doc(as(alice), "users", alice.uid, "inviters", "Carol@Example.com"), { email: "Carol@Example.com" }));
    await assertFails(setDoc(doc(as(alice), "users", alice.uid, "inviters", carol.email), { email: "other@example.com" }));
    await assertFails(setDoc(doc(as(alice), "users", alice.uid, "inviters", carol.email), { email: carol.email, uid: carol.uid }));
  });

  test("a user cannot change another user's allow-list", async () => {
    await assertFails(setDoc(doc(as(bob), "users", alice.uid, "inviters", carol.email), { email: carol.email }));
    await assertFails(deleteDoc(doc(as(bob), "users", alice.uid, "inviters", bob.email)));
  });
});

describe("groups (unchanged by issue #66)", () => {
  test("a member can read the group and its Things; a non-member cannot", async () => {
    await assertSucceeds(getDoc(doc(as(alice), "groups", "group-1")));
    await assertSucceeds(getDoc(doc(as(alice), "groups", "group-1", "things", "thing-1")));
    await assertFails(getDoc(doc(as(bob), "groups", "group-1")));
    await assertFails(getDoc(doc(as(bob), "groups", "group-1", "things", "thing-1")));
  });
});
