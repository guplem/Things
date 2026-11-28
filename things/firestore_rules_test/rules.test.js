// Tests of things/firestore.rules. Run them with `npm test` in this folder: the script starts the
// Firestore emulator, runs these tests against it, and stops it.
import { after, before, beforeEach, describe, test } from "node:test";
import { readFileSync } from "node:fs";
import { assertFails, assertSucceeds, initializeTestEnvironment } from "@firebase/rules-unit-testing";
import { arrayRemove, arrayUnion, collection, collectionGroup, deleteDoc, deleteField, doc, getDoc, getDocs, limit, orderBy, query, setDoc, updateDoc, where } from "firebase/firestore";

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
    await setDoc(doc(db, "users", alice.uid, "inviters", bob.email), { email: bob.email, ownerEmail: alice.email });
    await setDoc(doc(db, "users", carol.uid, "inviters", "dave@example.com"), { email: "dave@example.com", ownerEmail: carol.email });
    await setDoc(doc(db, "groups", "group-1"), { members: [alice.uid] });
    await setDoc(doc(db, "groups", "group-1", "things", "thing-1"), { title: "A Thing" });
  });
});

function as(person, { emailVerified = true } = {}) {
  return env.authenticatedContext(person.uid, { email: person.email, email_verified: emailVerified }).firestore();
}

function entry(email, owner) {
  return { email, ownerEmail: owner.email };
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

  test("a user cannot create another user's document", async () => {
    await assertFails(setDoc(doc(as(bob), "users", "someone-else"), { colorSelected: 2 }));
  });

  test("a user cannot write another user's document", async () => {
    await assertFails(updateDoc(doc(as(bob), "users", alice.uid), { activeThing: null }));
  });
});

describe("publicProfiles", () => {
  test("a signed-in user can read one profile by its ID", async () => {
    await assertSucceeds(getDoc(doc(as(bob), "publicProfiles", alice.uid)));
  });

  test("a signed-in user can get a profile that does not exist (the member has not opened the app yet)", async () => {
    await assertSucceeds(getDoc(doc(as(bob), "publicProfiles", "nobody")));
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

  test("a profile photo is an https URL or null, because other members' apps load it", async () => {
    const own = doc(as(alice), "publicProfiles", alice.uid);
    await assertSucceeds(setDoc(own, { displayName: "Alice", photoURL: "https://lh3.googleusercontent.com/a/x", colorSelected: 1 }));
    await assertFails(setDoc(own, { displayName: "Alice", photoURL: "http://tracker.example.com/pixel.png", colorSelected: 1 }));
    await assertFails(setDoc(own, { displayName: "Alice", photoURL: "data:image/png;base64,AAAA", colorSelected: 1 }));
    await assertFails(setDoc(own, { displayName: "Alice", photoURL: "javascript:alert(1)", colorSelected: 1 }));
    await assertFails(setDoc(own, { displayName: "Alice", photoURL: "HTTPS://x.example.com/a.png", colorSelected: 1 }));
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
    await assertSucceeds(setDoc(doc(as(alice), "users", alice.uid, "inviters", carol.email), entry(carol.email, alice)));
    await assertSucceeds(deleteDoc(doc(as(alice), "users", alice.uid, "inviters", bob.email)));
  });

  test("an allow-list entry holds only its own normalized email and the owner's email", async () => {
    const own = (id) => doc(as(alice), "users", alice.uid, "inviters", id);
    await assertFails(setDoc(own("Carol@Example.com"), entry("Carol@Example.com", alice)));
    await assertFails(setDoc(own(carol.email), entry("other@example.com", alice)));
    await assertFails(setDoc(own(carol.email), { ...entry(carol.email, alice), uid: carol.uid }));
    await assertFails(setDoc(own(carol.email), { email: carol.email }));
  });

  test("the owner's email in an entry is the writer's own verified email, so the picker shows who really allowed you", async () => {
    const own = (db) => doc(db, "users", alice.uid, "inviters", carol.email);
    // Without this check, an attacker could name themselves "Mom" and look like Mom in the victim's picker.
    await assertFails(setDoc(own(as(alice)), entry(carol.email, { email: "mom@example.com" })));
    await assertSucceeds(setDoc(own(as({ uid: alice.uid, email: "Alice@Example.com" })), entry(carol.email, alice)));
    // An unverified email may belong to someone else, so it cannot sign an entry.
    await assertFails(setDoc(own(as(alice, { emailVerified: false })), entry(carol.email, alice)));
  });

  test("entries use plain ASCII emails, so Dart toLowerCase and the rules lower() always agree", async () => {
    const own = (id) => doc(as(alice), "users", alice.uid, "inviters", id);
    await assertFails(setDoc(own("çarol@example.com"), entry("çarol@example.com", alice)));
    const nonAsciiOwner = { uid: "eve", email: "évé@example.com" };
    await assertFails(setDoc(doc(as(nonAsciiOwner), "users", "eve", "inviters", carol.email), { email: carol.email, ownerEmail: nonAsciiOwner.email }));
  });

  test("a user cannot change another user's allow-list", async () => {
    await assertFails(setDoc(doc(as(bob), "users", alice.uid, "inviters", carol.email), entry(carol.email, bob)));
    await assertFails(deleteDoc(doc(as(bob), "users", alice.uid, "inviters", bob.email)));
  });

  test("nobody can write an inviters document outside users/{uid}", async () => {
    await assertFails(setDoc(doc(as(bob), "inviters", bob.email), entry(bob.email, bob)));
    await assertFails(setDoc(doc(as(alice), "groups", "group-1", "inviters", bob.email), entry(bob.email, alice)));
    await assertFails(setDoc(doc(as(bob), "publicProfiles", bob.uid, "inviters", bob.email), entry(bob.email, bob)));
  });

  test("query shapes: only an equality on the asker's own email passes", async () => {
    const group = collectionGroup(as(bob), "inviters");
    // An equality with order or limit still names only the asker's entries.
    await assertSucceeds(getDocs(query(group, where("email", "==", bob.email), orderBy("email"))));
    await assertSucceeds(getDocs(query(group, where("email", "==", bob.email), limit(1))));
    // An "in" list with only the asker's email is the same set as the equality.
    await assertSucceeds(getDocs(query(group, where("email", "in", [bob.email]))));
    // Any other shape could return entries that name someone else.
    await assertFails(getDocs(query(group, where("email", "in", [bob.email, carol.email]))));
    await assertFails(getDocs(query(group, where("email", ">=", bob.email))));
    await assertFails(getDocs(query(group, orderBy("email"), limit(1))));
  });

  test("tokens that cannot ask: verified but without an email, anonymous, signed out", async () => {
    const verifiedNoEmail = env.authenticatedContext(bob.uid, { email_verified: true }).firestore();
    await assertFails(whoAllowed(verifiedNoEmail, bob.email));
    const anonymous = env.authenticatedContext("anon", { firebase: { sign_in_provider: "anonymous" } }).firestore();
    await assertFails(whoAllowed(anonymous, bob.email));
    await assertFails(whoAllowed(env.unauthenticatedContext().firestore(), bob.email));
  });

  test("a plain query on one user's allow-list returns only the entry that names the asker", async () => {
    // Intended: the collection group rule also matches this path, and it shows Bob nothing that whoAllowed does not.
    await assertSucceeds(getDocs(query(collection(as(bob), "users", alice.uid, "inviters"), where("email", "==", bob.email))));
    await assertFails(getDocs(query(collection(as(bob), "users", alice.uid, "inviters"), where("email", "==", carol.email))));
  });
});

describe("groups: reading (only members)", () => {
  test("a member can read the group and its Things; a non-member cannot", async () => {
    await assertSucceeds(getDoc(doc(as(alice), "groups", "group-1")));
    await assertSucceeds(getDoc(doc(as(alice), "groups", "group-1", "things", "thing-1")));
    await assertFails(getDoc(doc(as(bob), "groups", "group-1")));
    await assertFails(getDoc(doc(as(bob), "groups", "group-1", "things", "thing-1")));
  });
});

describe("groups: adding members needs the consent of each added person (issue #67)", () => {
  // Five people who allow Alice (alice@example.com) to add them, and one who does not.
  const allowing = ["p1", "p2", "p3", "p4", "p5", "p6"];
  const stranger = "stranger";

  beforeEach(async () => {
    await env.withSecurityRulesDisabled(async (context) => {
      const db = context.firestore();
      for (const uid of allowing) {
        await setDoc(doc(db, "users", uid, "inviters", alice.email), entry(alice.email, { email: `${uid}@example.com` }));
      }
      // The stranger allows someone else, not Alice.
      await setDoc(doc(db, "users", stranger, "inviters", carol.email), entry(carol.email, { email: "stranger@example.com" }));
      // An existing group whose members never allowed each other: it stays as it is.
      await setDoc(doc(db, "groups", "old-group"), { name: "Old", description: null, members: [alice.uid, stranger], needs: [], creationId: "", documentType: "Group" });
    });
  });

  const group = (members) => ({ name: "G", description: null, members, needs: [], creationId: "c", documentType: "Group" });

  test("a user can create a group with only themselves", async () => {
    await assertSucceeds(setDoc(doc(as(alice), "groups", "new"), group([alice.uid])));
  });

  test("a creator can add people who allowed the creator's verified email", async () => {
    await assertSucceeds(setDoc(doc(as(alice), "groups", "new"), group([alice.uid, "p1", "p2"])));
  });

  test("a creator cannot add a person who did not allow them", async () => {
    await assertFails(setDoc(doc(as(alice), "groups", "new"), group([alice.uid, stranger])));
    await assertFails(setDoc(doc(as(alice), "groups", "new"), group([alice.uid, "p1", stranger])));
  });

  test("a creator with an unverified email cannot add anyone else", async () => {
    await assertFails(setDoc(doc(as(alice, { emailVerified: false }), "groups", "new"), group([alice.uid, "p1"])));
    await assertSucceeds(setDoc(doc(as(alice, { emailVerified: false }), "groups", "new"), group([alice.uid])));
  });

  test("the creator must be a member, and cannot create a group only of others", async () => {
    await assertFails(setDoc(doc(as(alice), "groups", "new"), group(["p1"])));
  });

  test("a member can add people who allowed them, with an update of members or a full set", async () => {
    const ref = doc(as(alice), "groups", "group-1");
    await assertSucceeds(updateDoc(ref, { members: [alice.uid, "p1"] }));
    await assertSucceeds(setDoc(ref, group([alice.uid, "p1", "p2"])));
  });

  test("a member cannot add a person who did not allow them", async () => {
    const ref = doc(as(alice), "groups", "group-1");
    await assertFails(updateDoc(ref, { members: [alice.uid, stranger] }));
    await assertFails(setDoc(ref, group([alice.uid, stranger])));
  });

  test("the allow-list entry must name the writer: an entry for someone else does not count", async () => {
    // The stranger allowed Carol. Carol is not a member of group-1, so make her one first.
    await env.withSecurityRulesDisabled(async (context) => {
      await setDoc(doc(context.firestore(), "groups", "carol-group"), group([carol.uid]));
    });
    await assertSucceeds(updateDoc(doc(as(carol), "groups", "carol-group"), { members: [carol.uid, stranger] }));
    await assertFails(updateDoc(doc(as(alice), "groups", "group-1"), { members: [alice.uid, stranger] }));
  });

  test("one write can add at most 5 people", async () => {
    const ref = doc(as(alice), "groups", "group-1");
    await assertSucceeds(updateDoc(ref, { members: [alice.uid, "p1", "p2", "p3", "p4", "p5"] }));
    await assertSucceeds(updateDoc(ref, { members: [alice.uid, "p1", "p2", "p3", "p4", "p5", "p6"] }));
    await assertFails(setDoc(doc(as(alice), "groups", "new"), group([alice.uid, "p1", "p2", "p3", "p4", "p5", "p6"])));
  });

  test("existing members who never allowed anyone stay: other changes still pass", async () => {
    const ref = doc(as(alice), "groups", "old-group");
    await assertSucceeds(updateDoc(ref, { needs: [{ id: "n1", name: "Need" }] }));
    await assertSucceeds(setDoc(ref, { ...group([stranger, alice.uid]), name: "Renamed" }));
  });

  test("any member can remove a member, leave, or delete the group (unchanged)", async () => {
    const ref = doc(as(alice), "groups", "old-group");
    await assertSucceeds(updateDoc(ref, { members: [alice.uid] }));
    await assertSucceeds(updateDoc(doc(as(alice), "groups", "group-1"), { members: [] }));
    await assertSucceeds(deleteDoc(ref));
  });

  test("duplicate uids: each added person still needs consent", async () => {
    const ref = doc(as(alice), "groups", "group-1");
    await assertSucceeds(updateDoc(ref, { members: [alice.uid, "p1", "p1"] }));
    await assertFails(updateDoc(ref, { members: [alice.uid, "p1", stranger, stranger] }));
  });

  test("arrayUnion adds only with consent; the clients use it so a stale copy never re-adds a removed person", async () => {
    const ref = doc(as(alice), "groups", "old-group");
    await assertSucceeds(updateDoc(ref, { members: arrayUnion("p1") }));
    await assertSucceeds(updateDoc(ref, { members: arrayUnion("p1", "p2") }));
    await assertFails(updateDoc(ref, { members: arrayUnion(carol.uid) }));
  });

  test("arrayRemove: leave, or remove a member, in a group whose members never allowed each other", async () => {
    await assertSucceeds(updateDoc(doc(as(alice), "groups", "old-group"), { members: arrayRemove(stranger) }));
    await assertSucceeds(updateDoc(doc(as(alice), "groups", "old-group"), { members: arrayRemove(alice.uid) }));
  });

  test("an update cannot remove the members key", async () => {
    await assertFails(updateDoc(doc(as(alice), "groups", "group-1"), { members: deleteField() }));
  });

  test("a non-member cannot add themselves or anyone to a group", async () => {
    await assertFails(updateDoc(doc(as(bob), "groups", "group-1"), { members: [alice.uid, bob.uid] }));
  });
});
