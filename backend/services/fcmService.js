const { initFirebase, isFirebaseReady } = require('../config/firebase');

const formatInr = (amount) =>
  Number(amount || 0).toLocaleString('en-IN');

const sendNewPgNotification = async (pg) => {
  const admin = initFirebase();
  const title = 'New PG Added!';
  const shortArea = (pg.address || '').split(',')[0].trim() || 'your area';
  const body = `New PG added: ${pg.name} in ${shortArea} - Rs. ${formatInr(
    pg.rentMin
  )} to Rs. ${formatInr(pg.rentMax)}`;

  const message = {
    topic: 'all_users',
    notification: {
      title,
      body,
    },
    data: {
      pgId: String(pg._id),
      type: 'new_pg',
      click_action: 'FLUTTER_NOTIFICATION_CLICK',
    },
    android: {
      priority: 'high',
      notification: {
        channelId: 'pg_updates',
      },
    },
  };

  if (!isFirebaseReady()) {
    console.log('[FCM Mock] Would send to topic "all_users":', {
      title,
      body,
      data: message.data,
    });
    return { mocked: true };
  }

  try {
    const response = await admin.messaging().send(message);
    console.log('[FCM] Sent new PG notification:', response);
    return { mocked: false, messageId: response };
  } catch (err) {
    console.error('[FCM] Failed to send notification:', err.message);
    return { error: err.message };
  }
};

module.exports = { sendNewPgNotification };
