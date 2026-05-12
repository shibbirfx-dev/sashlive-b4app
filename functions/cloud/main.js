/**
 * SashLive — Parse Cloud Code Functions
 *
 * This file contains the complete, regenerated server-side logic for Back4App.
 * Responsibilities include:
 *  - Auth (OTP generation and verification)
 *  - Gift transactions and accounting
 *  - Withdrawal processing
 *  - Leaderboard and User updates
 *  - Live streaming triggers and token generation (Agora)
 *  - Content Moderation (Sightengine)
 *  - Data cleanup and GDPR requests
 */

const axios = require('axios');
const { RtcTokenBuilder, RtcRole } = require('agora-access-token');
const admin = require('firebase-admin');

let firebaseReady = false;
try {
  if (!admin.apps.length) {
    const serviceAccountJson = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
    if (serviceAccountJson) {
      admin.initializeApp({
        credential: admin.credential.cert(JSON.parse(serviceAccountJson)),
      });
      firebaseReady = true;
      console.log('[Firebase Admin] Initialized using FIREBASE_SERVICE_ACCOUNT_JSON');
    } else {
      console.warn('[Firebase Admin] FIREBASE_SERVICE_ACCOUNT_JSON missing, Firebase token verification disabled');
    }
  } else {
    firebaseReady = true;
  }
} catch (e) {
  console.error('[Firebase Admin] Failed to initialize:', e);
}

async function resolveUserFromRequest(request) {
  if (request.user) {
    return request.user;
  }

  const idToken = request.params?.firebaseIdToken || request.headers?.['x-firebase-token'];
  if (!idToken || !firebaseReady) {
    return null;
  }

  try {
    const decoded = await admin.auth().verifyIdToken(idToken);
    const userQuery = new Parse.Query(Parse.User);
    userQuery.equalTo('firebaseUid', decoded.uid);
    let user = await userQuery.first({ useMasterKey: true });

    if (!user && decoded.email) {
      const emailQuery = new Parse.Query(Parse.User);
      emailQuery.equalTo('email', decoded.email);
      user = await emailQuery.first({ useMasterKey: true });
      if (user) {
        user.set('firebaseUid', decoded.uid);
        user.set('firebaseEmail', decoded.email);
        await user.save(null, { useMasterKey: true });
      }
    }

    return user || null;
  } catch (e) {
    throw new Parse.Error(Parse.Error.AUTHENTICATION_ERROR, `Invalid Firebase token: ${e.message}`);
  }
}

// ── Constants ──────────────────────────────────────────────────────────────
const PLATFORM_CUT = 0.30; // 30% platform fee
const HOST_CUT = 0.70; // 70% to host
const AGENCY_CUT = 0.10; // 10% of host earnings to agency (if applicable)
const MIN_WITHDRAWAL_DIAMONDS = 1000;
const COINS_PER_USD = 10000;
const REFERRAL_REWARD = 500;

// ── Phone OTP Authentication ───────────────────────────────────────────────
Parse.Cloud.define('sendOtp', async (request) => {
  const { phoneNumber } = request.params;
  if (!phoneNumber) throw new Parse.Error(400, 'phoneNumber is required');

  // Generate a random 6-digit OTP
  const otp = Math.floor(100000 + Math.random() * 900000).toString();
  
  const OtpRecord = Parse.Object.extend('OtpLog');
  const record = new OtpRecord();
  record.set('phoneNumber', phoneNumber);
  record.set('otp', otp);
  record.set('expiresAt', new Date(Date.now() + 5 * 60 * 1000)); // 5 mins expiration
  
  await record.save(null, { useMasterKey: true });
  console.log(`[OTP] Sent ${otp} to ${phoneNumber}`);
  
  // Note: Integrate Twilio or MessageBird here in production
  return { success: true, message: 'OTP sent successfully' };
});

Parse.Cloud.define('verifyOtp', async (request) => {
  const { phoneNumber, otp } = request.params;
  
  const query = new Parse.Query('OtpLog');
  query.equalTo('phoneNumber', phoneNumber);
  query.equalTo('otp', otp);
  query.greaterThan('expiresAt', new Date());
  query.descending('createdAt');

  const record = await query.first({ useMasterKey: true });
  if (!record) {
    throw new Parse.Error(Parse.Error.OBJECT_NOT_FOUND, 'Invalid or expired OTP');
  }

  await record.destroy({ useMasterKey: true });

  let userQuery = new Parse.Query(Parse.User);
  userQuery.equalTo('username', phoneNumber);
  let user = await userQuery.first({ useMasterKey: true });

  if (!user) {
    user = new Parse.User();
    user.set('username', phoneNumber);
    user.set('password', Math.random().toString(36).slice(-12) + Math.random().toString(36).slice(-12));
    user.set('phone', phoneNumber);
    await user.signUp(null, { useMasterKey: true });
  }

  const session = new Parse.Object('_Session');
  session.set('user', user);
  session.set('createdWith', { action: 'login', authProvider: 'phone' });
  session.set('restricted', false);
  
  const token = 'r:' + Math.random().toString(36).substring(2, 18) + Math.random().toString(36).substring(2, 18);
  session.set('sessionToken', token);
  
  await session.save(null, { useMasterKey: true });

  return { success: true, token: token };
});

Parse.Cloud.define('verifyFirebaseAuth', async (request) => {
  if (!firebaseReady) {
    throw new Parse.Error(Parse.Error.SCRIPT_FAILED, 'Firebase Admin is not configured');
  }

  const { firebaseIdToken } = request.params;
  if (!firebaseIdToken) {
    throw new Parse.Error(Parse.Error.INVALID_QUERY, 'firebaseIdToken is required');
  }

  const decoded = await admin.auth().verifyIdToken(firebaseIdToken);
  return {
    success: true,
    uid: decoded.uid,
    email: decoded.email || null,
    phoneNumber: decoded.phone_number || null,
    emailVerified: !!decoded.email_verified,
  };
});

Parse.Cloud.define('linkFirebaseAuth', async (request) => {
  if (!request.user) {
    throw new Parse.Error(Parse.Error.AUTHENTICATION_ERROR, 'Must be logged in');
  }
  if (!firebaseReady) {
    throw new Parse.Error(Parse.Error.SCRIPT_FAILED, 'Firebase Admin is not configured');
  }

  const { firebaseIdToken } = request.params;
  if (!firebaseIdToken) {
    throw new Parse.Error(Parse.Error.INVALID_QUERY, 'firebaseIdToken is required');
  }

  const decoded = await admin.auth().verifyIdToken(firebaseIdToken);
  const user = request.user;
  user.set('firebaseUid', decoded.uid);
  if (decoded.email) user.set('firebaseEmail', decoded.email);
  if (decoded.phone_number) user.set('phone', decoded.phone_number);
  await user.save(null, { useMasterKey: true });

  return { success: true, userId: user.id, firebaseUid: decoded.uid };
});

// ── Gift Transaction ────────────────────────────────────────────────────────
Parse.Cloud.define('sendGift', async (request) => {
  const { giftId, hostId, liveId } = request.params;
  const authUser = await resolveUserFromRequest(request);
  const senderId = authUser?.id;

  if (!senderId) throw new Parse.Error(Parse.Error.AUTHENTICATION_ERROR, 'Must be logged in');
  if (!giftId || !hostId) throw new Parse.Error(Parse.Error.INVALID_QUERY, 'Missing giftId or hostId');

  const giftQuery = new Parse.Query('Gift');
  const gift = await giftQuery.get(giftId).catch(() => null);
  if (!gift) throw new Parse.Error(Parse.Error.OBJECT_NOT_FOUND, 'Gift not found');

  const coinCost = gift.get('coins') || 0;

  // Fetch sender and host users
  const senderQuery = new Parse.Query(Parse.User);
  const hostQuery = new Parse.Query(Parse.User);
  
  const [senderObj, hostObj] = await Promise.all([
    senderQuery.get(senderId, { useMasterKey: true }).catch(() => null),
    hostQuery.get(hostId, { useMasterKey: true }).catch(() => null),
  ]);

  if (!senderObj || !hostObj) {
    throw new Parse.Error(Parse.Error.OBJECT_NOT_FOUND, 'User not found');
  }

  const senderCoins = senderObj.get('coins') || 0;
  if (senderCoins < coinCost) {
    throw new Parse.Error(Parse.Error.OPERATION_FORBIDDEN, 'Insufficient coins');
  }

  const diamondCredit = Math.floor(coinCost * HOST_CUT);
  const agencyId = hostObj.get('agencyId');
  let agencyCommission = 0;
  
  if (agencyId) {
    agencyCommission = Math.floor(diamondCredit * AGENCY_CUT);
  }
  const hostDiamonds = diamondCredit - agencyCommission;

  senderObj.increment('coins', -coinCost);
  senderObj.increment('totalGiftsSent', coinCost);

  hostObj.increment('diamonds', hostDiamonds);
  hostObj.increment('totalGiftsReceived', coinCost);

  await Parse.Object.saveAll([senderObj, hostObj], { useMasterKey: true });

  if (agencyId && agencyCommission > 0) {
    const agencyQuery = new Parse.Query('Agency');
    const agency = await agencyQuery.get(agencyId).catch(() => null);
    if (agency) {
      agency.increment('totalEarnings', agencyCommission);
      await agency.save(null, { useMasterKey: true });
    }
  }

  if (liveId) {
    const liveQuery = new Parse.Query('Live');
    const live = await liveQuery.get(liveId).catch(() => null);
    if (live) {
      live.increment('totalGifts', coinCost);
      await live.save(null, { useMasterKey: true });
    }
  }

  const transaction = new Parse.Object('GiftTransaction');
  transaction.set('senderId', senderId);
  transaction.set('receiverId', hostId);
  transaction.set('giftId', giftId);
  transaction.set('giftName', gift.get('name'));
  transaction.set('coins', coinCost);
  transaction.set('diamonds', diamondCredit);
  transaction.set('liveId', liveId);
  await transaction.save(null, { useMasterKey: true });

  return {
    success: true,
    coinsDebited: coinCost,
    diamondsCredit: diamondCredit,
    transactionId: transaction.id,
  };
});

// ── Withdraw Diamonds ──────────────────────────────────────────────────────
Parse.Cloud.define('withdrawDiamonds', async (request) => {
  const { diamonds, paymentMethod } = request.params;
  const authUser = await resolveUserFromRequest(request);
  const userId = authUser?.id;

  if (!userId) throw new Parse.Error(Parse.Error.AUTHENTICATION_ERROR, 'Must be logged in');
  if (!diamonds || diamonds < MIN_WITHDRAWAL_DIAMONDS) {
    throw new Parse.Error(Parse.Error.INVALID_QUERY, `Minimum withdrawal is ${MIN_WITHDRAWAL_DIAMONDS} diamonds`);
  }

  const userQuery = new Parse.Query(Parse.User);
  const user = await userQuery.get(userId).catch(() => null);
  if (!user) throw new Parse.Error(Parse.Error.OBJECT_NOT_FOUND, 'User not found');

  const userDiamonds = user.get('diamonds') || 0;
  if (userDiamonds < diamonds) {
    throw new Parse.Error(Parse.Error.OPERATION_FORBIDDEN, 'Insufficient diamonds');
  }

  const usdValue = diamonds / COINS_PER_USD;

  const withdrawal = new Parse.Object('Withdrawal');
  withdrawal.set('userId', userId);
  withdrawal.set('diamonds', diamonds);
  withdrawal.set('usdValue', usdValue);
  withdrawal.set('paymentMethod', paymentMethod);
  withdrawal.set('status', 'pending');
  withdrawal.set('requestedAt', new Date());

  await withdrawal.save(null, { useMasterKey: true });

  user.increment('diamonds', -diamonds);
  await user.save(null, { useMasterKey: true });

  return { success: true, withdrawalId: withdrawal.id, diamonds, usdValue, status: 'pending' };
});

// ── New User Setup ─────────────────────────────────────────────────────────
Parse.Cloud.afterSave(Parse.User, async (request) => {
  const user = request.object;
  if (user.existed()) return; 

  const userId = user.id;

  const defaultMissions = [
    { type: 'daily', category: 'live', title: 'Go Live for 2 Hours', target: 120, reward: 20000 },
    { type: 'daily', category: 'gift', title: 'Receive 10 Gifts', target: 10, reward: 5000 },
    { type: 'daily', category: 'follow', title: 'Gain 5 New Followers', target: 5, reward: 3000 },
    { type: 'weekly', category: 'live', title: 'Stream 7 Days in a Row', target: 7, reward: 100000 },
  ];

  const missions = defaultMissions.map((mission) => {
    const m = new Parse.Object('Mission');
    m.set('userId', userId);
    m.set('type', mission.type);
    m.set('category', mission.category);
    m.set('title', mission.title);
    m.set('target', mission.target);
    m.set('progress', 0);
    m.set('reward', mission.reward);
    m.set('isCompleted', false);
    m.set('isClaimed', false);
    return m;
  });

  const checkin = new Parse.Object('DailyCheckin');
  checkin.set('userId', userId);
  checkin.set('currentStreak', 0);
  checkin.set('monthlyCheckins', 0);
  checkin.set('totalCheckins', 0);
  checkin.set('checkedDays', []);
  checkin.set('currentDay', 1);

  user.set('coins', (user.get('coins') || 0) + 100);

  await Parse.Object.saveAll([...missions, checkin, user], { useMasterKey: true });
  console.log(`New user setup complete: ${userId}`);
});

// ── Gift Notification ──────────────────────────────────────────────────────
Parse.Cloud.afterSave('GiftTransaction', async (request) => {
  const tx = request.object;
  const { receiverId, senderId, giftName, coins } = tx.attributes;

  const receiverQuery = new Parse.Query(Parse.User);
  const receiver = await receiverQuery.get(receiverId).catch(() => null);
  if (!receiver) return;

  const senderQuery = new Parse.Query(Parse.User);
  const sender = await senderQuery.get(senderId).catch(() => null);
  const senderName = sender ? sender.get('displayName') : 'Someone';

  const notification = new Parse.Object('Notification');
  notification.set('userId', receiverId);
  notification.set('type', 'gift');
  notification.set('title', `${senderName} sent you a ${giftName}!`);
  notification.set('body', `Worth ${coins} coins`);
  notification.set('fromUserId', senderId);
  notification.set('isRead', false);
  
  await notification.save(null, { useMasterKey: true });
});

// ── Follow Notification ────────────────────────────────────────────────────
Parse.Cloud.afterSave('FollowRelation', async (request) => {
  const relation = request.object;
  if (relation.existed()) return; 

  const { userId, followerId } = relation.attributes;

  const userQuery = new Parse.Query(Parse.User);
  const followerQuery = new Parse.Query(Parse.User);

  const [user, follower] = await Promise.all([
    userQuery.get(userId).catch(() => null),
    followerQuery.get(followerId).catch(() => null),
  ]);

  if (!user || !follower) return;

  const followerName = follower.get('displayName');

  const notification = new Parse.Object('Notification');
  notification.set('userId', userId);
  notification.set('type', 'follow');
  notification.set('title', `${followerName} followed you`);
  notification.set('body', 'Tap to view their profile');
  notification.set('fromUserId', followerId);
  notification.set('isRead', false);
  
  await notification.save(null, { useMasterKey: true });
});

// ── Leaderboard Jobs ───────────────────────────────────────────────────────
Parse.Cloud.job('resetDailyLeaderboard', async (request) => {
  console.log('Resetting daily leaderboard...');
  const userQuery = new Parse.Query(Parse.User);
  userQuery.descending('dailyGiftsReceived');
  userQuery.limit(10);

  const topUsers = await userQuery.find({ useMasterKey: true });
  const today = new Date().toISOString().split('T')[0];
  const archives = [];

  topUsers.forEach((user, index) => {
    const archive = new Parse.Object('LeaderboardArchive');
    archive.set('rank', index + 1);
    archive.set('userId', user.id);
    archive.set('displayName', user.get('displayName'));
    archive.set('avatar', user.get('avatar'));
    archive.set('dailyGiftsReceived', user.get('dailyGiftsReceived') || 0);
    archive.set('date', today);
    archives.push(archive);

    user.set('dailyGiftsReceived', 0);
  });

  await Parse.Object.saveAll([...archives, ...topUsers], { useMasterKey: true });
  return `Daily leaderboard reset complete. Archived ${topUsers.length} users.`;
});

Parse.Cloud.job('resetWeeklyLeaderboard', async (request) => {
  console.log('Resetting weekly leaderboard...');
  const userQuery = new Parse.Query(Parse.User);
  userQuery.descending('weeklyGiftsReceived');
  userQuery.limit(50);

  const topUsers = await userQuery.find({ useMasterKey: true });
  topUsers.forEach((user) => user.set('weeklyGiftsReceived', 0));
  
  await Parse.Object.saveAll(topUsers, { useMasterKey: true });
  return `Weekly leaderboard reset complete. Reset ${topUsers.length} users.`;
});

// ── Live Stream Cleanup ────────────────────────────────────────────────────
Parse.Cloud.job('cleanupStaleLives', async (request) => {
  const cutoff = new Date(Date.now() - 8 * 60 * 60 * 1000);
  const liveQuery = new Parse.Query('Live');
  liveQuery.equalTo('status', 'live');
  liveQuery.lessThan('startedAt', cutoff);

  const staleLives = await liveQuery.find({ useMasterKey: true });
  staleLives.forEach((live) => {
    live.set('status', 'ended');
    live.set('endedAt', new Date());
  });

  await Parse.Object.saveAll(staleLives, { useMasterKey: true });
  return `Cleaned up ${staleLives.length} stale live streams.`;
});

// ── Referral System ────────────────────────────────────────────────────────
Parse.Cloud.define('processReferral', async (request) => {
  const { inviteCode } = request.params;
  const authUser = await resolveUserFromRequest(request);
  const newUserId = authUser?.id;

  if (!newUserId) throw new Parse.Error(Parse.Error.AUTHENTICATION_ERROR, 'Must be logged in');
  if (!inviteCode) throw new Parse.Error(Parse.Error.INVALID_QUERY, 'Missing invite code');

  const referrerQuery = new Parse.Query(Parse.User);
  referrerQuery.equalTo('inviteCode', inviteCode);
  const referrer = await referrerQuery.first({ useMasterKey: true });

  if (!referrer) throw new Parse.Error(Parse.Error.OBJECT_NOT_FOUND, 'Invalid invite code');
  if (referrer.id === newUserId) throw new Parse.Error(Parse.Error.INVALID_QUERY, 'Cannot refer yourself');

  const existingRefQuery = new Parse.Query('Referral');
  existingRefQuery.equalTo('newUserId', newUserId);
  const existingRef = await existingRefQuery.first({ useMasterKey: true });

  if (existingRef) throw new Parse.Error(Parse.Error.DUPLICATE_VALUE, 'Already referred');

  const newUserQuery = new Parse.Query(Parse.User);
  const newUser = await newUserQuery.get(newUserId).catch(() => null);
  if (!newUser) throw new Parse.Error(Parse.Error.OBJECT_NOT_FOUND, 'User not found');

  referrer.increment('coins', REFERRAL_REWARD);
  referrer.increment('totalInvites', 1);

  newUser.increment('coins', REFERRAL_REWARD);
  newUser.set('invitedBy', referrer.id);

  await Parse.Object.saveAll([referrer, newUser], { useMasterKey: true });

  const referralRecord = new Parse.Object('Referral');
  referralRecord.set('referrerId', referrer.id);
  referralRecord.set('newUserId', newUserId);
  referralRecord.set('inviteCode', inviteCode);
  referralRecord.set('rewardCoins', REFERRAL_REWARD);
  await referralRecord.save(null, { useMasterKey: true });

  return { success: true, coinsAwarded: REFERRAL_REWARD, referralId: referralRecord.id };
});

// ── Agora Token Generation ─────────────────────────────────────────────────
Parse.Cloud.define('generateAgoraToken', async (request) => {
  const { channelName, uid, role } = request.params;
  const authUser = await resolveUserFromRequest(request);
  const userId = authUser?.id;

  if (!userId) throw new Parse.Error(Parse.Error.AUTHENTICATION_ERROR, 'Must be logged in');
  if (!channelName) throw new Parse.Error(Parse.Error.INVALID_QUERY, 'Missing channelName');

  const appId = process.env.AGORA_APP_ID;
  const appCertificate = process.env.AGORA_APP_CERTIFICATE;

  if (!appId || !appCertificate) {
    throw new Parse.Error(Parse.Error.SCRIPT_FAILED, 'Agora credentials not configured');
  }

  const expiresAt = Math.floor(Date.now() / 1000) + 3600;

  const token = RtcTokenBuilder.buildTokenWithUid(
    appId,
    appCertificate,
    channelName,
    uid || 0,
    role === 'publisher' ? RtcRole.PUBLISHER : RtcRole.SUBSCRIBER,
    expiresAt
  );

  return { token, expiresAt, channelName };
});

// ── Content Moderation ─────────────────────────────────────────────────────
Parse.Cloud.define('moderateContent', async (request) => {
  const { text, imageUrl } = request.params;
  const SIGHTENGINE_USER = process.env.SIGHTENGINE_USER;
  const SIGHTENGINE_SECRET = process.env.SIGHTENGINE_SECRET;

  if (!SIGHTENGINE_USER || !SIGHTENGINE_SECRET) {
    return { status: 'skipped', reason: 'Moderation credentials not set' };
  }

  try {
    let result = { approved: true };

    if (imageUrl) {
      const response = await axios.get('https://api.sightengine.com/1.0/check.json', {
        params: {
          url: imageUrl,
          models: 'nudity,wad,offensive',
          api_user: SIGHTENGINE_USER,
          api_secret: SIGHTENGINE_SECRET,
        }
      });
      if (response.data.status === 'success') {
        const nudity = response.data.nudity;
        if (nudity.raw > 0.5 || nudity.partial > 0.7) {
          result.approved = false;
          result.reason = 'Inappropriate image content';
        }
      }
    }

    if (text && result.approved) {
      const response = await axios.get('https://api.sightengine.com/1.0/text/check.json', {
        params: {
          text: text,
          lang: 'en',
          mode: 'standard',
          api_user: SIGHTENGINE_USER,
          api_secret: SIGHTENGINE_SECRET,
        }
      });
      if (response.data.status === 'success' && response.data.profanity.matches.length > 0) {
        result.approved = false;
        result.reason = 'Profanity detected';
      }
    }

    return result;
  } catch (error) {
    console.error('Moderation error:', error);
    return { approved: true, error: 'Moderation service error' };
  }
});

// ── GDPR Data Cleanup ──────────────────────────────────────────────────────
Parse.Cloud.define('deleteUserData', async (request) => {
  const authUser = await resolveUserFromRequest(request);
  const userId = authUser?.id;
  if (!userId) throw new Parse.Error(Parse.Error.AUTHENTICATION_ERROR, 'Must be logged in');

  const collections = [
    'Post', 'Live', 'Message', 'FollowRelation', 'Notification',
    'Mission', 'DailyCheckin', 'GiftTransaction', 'Withdrawal', 'Referral'
  ];

  for (const className of collections) {
    const query = new Parse.Query(className);
    if (['Post', 'Live', 'Notification', 'Mission', 'DailyCheckin', 'Withdrawal'].includes(className)) {
      query.equalTo('userId', userId);
    } else if (className === 'Message') {
      query.equalTo('senderId', userId);
    } else if (className === 'FollowRelation') {
      const q1 = new Parse.Query('FollowRelation').equalTo('userId', userId);
      const q2 = new Parse.Query('FollowRelation').equalTo('followerId', userId);
      query._orQuery([q1, q2]);
    } else if (className === 'GiftTransaction') {
      const q1 = new Parse.Query('GiftTransaction').equalTo('senderId', userId);
      const q2 = new Parse.Query('GiftTransaction').equalTo('receiverId', userId);
      query._orQuery([q1, q2]);
    }

    const objects = await query.find({ useMasterKey: true });
    await Parse.Object.destroyAll(objects, { useMasterKey: true });
  }

  const user = authUser;
  await user.destroy({ useMasterKey: true });

  return { success: true, message: 'All user data deleted' };
});

Parse.Cloud.afterDelete(Parse.User, async (request) => {
  const user = request.object;
  const userId = user.id;

  const liveQuery = new Parse.Query('Live');
  liveQuery.equalTo('hostId', userId);
  liveQuery.equalTo('status', 'live');
  const activeLives = await liveQuery.find({ useMasterKey: true });
  
  activeLives.forEach(live => {
    live.set('status', 'ended');
    live.set('endedAt', new Date());
  });
  
  await Parse.Object.saveAll(activeLives, { useMasterKey: true });
});
