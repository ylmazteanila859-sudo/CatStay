// Sends the push notifications. Deploying functions needs the Firebase Blaze plan
// (it has a free tier that normally covers a small campus app).
const { onDocumentCreated, onDocumentUpdated } = require('firebase-functions/v2/firestore');
const admin = require('firebase-admin');
admin.initializeApp();
const db = admin.firestore();

async function pushTo(uid, title, body) {
  const snap = await db.doc(`users/${uid}`).get();
  const token = snap.data()?.fcmToken;
  if (!token) return;
  await admin.messaging().send({
    token,
    notification: { title, body },
    android: { priority: 'high' },
    apns: { headers: { 'apns-priority': '10' } },
  });
}

// Admin announcement -> topic (everyone, students or owners)
exports.onAnnouncement = onDocumentCreated('announcements/{id}', async (e) => {
  const a = e.data.data();
  const topic = a.audience === 'students' ? 'student' : a.audience === 'owners' ? 'owner' : 'all';
  await admin.messaging().send({ topic, notification: { title: a.title, body: a.body } });
});

// Student sends a request -> notify owner
exports.onReservationCreated = onDocumentCreated('reservations/{id}', async (e) => {
  const r = e.data.data();
  await pushTo(r.ownerId, 'New reservation request', `${r.studentName} wants to move in to ${r.listingName}.`);
});

// Owner confirms/declines or student cancels -> notify the other side
exports.onReservationUpdated = onDocumentUpdated('reservations/{id}', async (e) => {
  const before = e.data.before.data(), after = e.data.after.data();
  if (before.status === after.status) return;
  if (after.status === 'cancelled') {
    await pushTo(after.ownerId, 'Request cancelled', `${after.studentName} cancelled a request for ${after.listingName}.`);
  } else {
    await pushTo(after.studentId, 'Reservation update', `Your request for ${after.listingName} was ${after.status}.`);
  }
});

// New chat message -> notify the other person
exports.onMessage = onDocumentCreated('conversations/{cid}/messages/{mid}', async (e) => {
  const m = e.data.data();
  const convo = (await db.doc(`conversations/${e.params.cid}`).get()).data();
  const to = convo.participants.find((p) => p !== m.senderId);
  if (to) await pushTo(to, `Message about ${convo.listingName}`, m.text);
});
