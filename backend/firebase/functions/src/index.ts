import * as admin from 'firebase-admin';
import * as functions from 'firebase-functions';

admin.initializeApp();
const db = admin.firestore();

type PrayerName = 'fajr' | 'dhuhr' | 'asr' | 'maghrib' | 'isha';

type AlertJob = {
  user_id: string;
  date: string;
  prayer: PrayerName;
  run_at: admin.firestore.Timestamp;
  fired: boolean;
  fired_at?: admin.firestore.Timestamp;
};

export const scheduleDailyJobs = functions.pubsub.schedule('every 30 minutes').onRun(async () => {
  const usersSnap = await db.collection('users').get();

  for (const userDoc of usersSnap.docs) {
    const user = userDoc.data() as { prayer_schedule?: Record<string, Record<PrayerName, { alert_at: FirebaseFirestore.Timestamp }>> };
    const todayKey = new Date().toISOString().slice(0, 10);
    const schedule = user.prayer_schedule?.[todayKey];

    if (!schedule) {
      continue;
    }

    for (const prayer of Object.keys(schedule) as PrayerName[]) {
      const jobId = `${todayKey}_${userDoc.id}_${prayer}`;
      await db.collection('support_alert_jobs').doc(jobId).set({
        user_id: userDoc.id,
        date: todayKey,
        prayer,
        run_at: schedule[prayer].alert_at,
        fired: false
      }, { merge: true });
    }
  }

  return null;
});

export const runDueJobs = functions.pubsub.schedule('*/5 * * * *').onRun(async () => {
  const now = admin.firestore.Timestamp.now();
  const due = await db.collection('support_alert_jobs')
    .where('run_at', '<=', now)
    .where('fired', '==', false)
    .get();

  for (const doc of due.docs) {
    const job = doc.data() as AlertJob;
    const statusDoc = await db.collection('day_statuses').doc(`${job.date}_${job.user_id}`).get();
    const status = statusDoc.data() as Record<string, { status?: string }> | undefined;
    const marked = status?.[job.prayer]?.status === 'marked';

    if (!marked) {
      const buddies = await getDistinctBuddies(job.user_id);
      const body = `${await displayName(job.user_id)} hasn’t marked ${capitalize(job.prayer)} yet (ends soon).`;
      await sendPushes(buddies, body, {
        type: 'support_alert',
        user_id: job.user_id,
        date: job.date,
        prayer: job.prayer
      });
    }

    await doc.ref.update({ fired: true, fired_at: admin.firestore.Timestamp.now() });
  }

  return null;
});

export const onMarkPrayer = functions.firestore.document('day_statuses/{docId}').onWrite(async (change) => {
  if (!change.after.exists) {
    return null;
  }

  const before = change.before.data() ?? {};
  const after = change.after.data() ?? {};
  const changedPrayer = (['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'] as PrayerName[]).find((prayer) => {
    return before[prayer]?.status !== 'marked' && after[prayer]?.status === 'marked';
  });

  if (!changedPrayer) {
    return null;
  }

  const userId = after.user_id as string;
  const date = after.date as string;
  const buddies = await getDistinctBuddies(userId);
  const body = `All good — ${await displayName(userId)} marked ${capitalize(changedPrayer)}.`;

  await sendPushes(buddies, body, {
    type: 'support_resolved',
    user_id: userId,
    date,
    prayer: changedPrayer
  });

  return null;
});

async function getDistinctBuddies(userId: string): Promise<Array<{ user_id: string; token: string }>> {
  const groups = await db.collectionGroup('members').where(admin.firestore.FieldPath.documentId(), '==', userId).get();
  const buddyIds = new Set<string>();

  for (const membership of groups.docs) {
    const groupRef = membership.ref.parent.parent;
    if (!groupRef) {
      continue;
    }

    const members = await groupRef.collection('members').get();
    for (const member of members.docs) {
      if (member.id !== userId) {
        buddyIds.add(member.id);
      }
    }
  }

  const buddies: Array<{ user_id: string; token: string }> = [];
  for (const buddyId of buddyIds) {
    const tokens = await db.collection('device_tokens').where('user_id', '==', buddyId).get();
    for (const tokenDoc of tokens.docs) {
      const token = tokenDoc.data().token as string | undefined;
      if (token) {
        buddies.push({ user_id: buddyId, token });
      }
    }
  }

  return buddies;
}

async function sendPushes(
  buddies: Array<{ user_id: string; token: string }>,
  body: string,
  data: Record<string, string>
) {
  await Promise.all(buddies.map(async (buddy) => {
    await admin.messaging().send({
      token: buddy.token,
      data,
      apns: {
        headers: { 'apns-priority': '10' },
        payload: {
          aps: {
            alert: { title: 'Buddy Salah', body },
            sound: 'default',
            'content-available': 1
          }
        }
      }
    });
  }));
}

function capitalize(value: string) {
  return value.charAt(0).toUpperCase() + value.slice(1);
}

async function displayName(userId: string) {
  const userDoc = await db.collection('users').doc(userId).get();
  return userDoc.exists ? userDoc.data()?.display_name ?? 'Your buddy' : 'Your buddy';
}
