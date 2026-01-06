const functions = require('firebase-functions');
const admin = require('firebase-admin');
const { geohashForLocation, geohashQueryBounds, distanceBetween } = require('geofire-common');

admin.initializeApp();

const db = admin.firestore();

// ============================================================================
// Lost Post Created - Send Push Notifications to Nearby Users
// ============================================================================
exports.onLostPostCreated = functions.firestore
  .document('lostPosts/{postId}')
  .onCreate(async (snap, context) => {
    const post = snap.data();
    const postId = context.params.postId;

    try {
      // Get geohash for the lost location
      const lat = post.lastSeenLocation.latitude;
      const lng = post.lastSeenLocation.longitude;
      const radiusMiles = post.alertRadius || 5;
      const radiusMeters = radiusMiles * 1609.34; // Convert miles to meters

      // Find users within radius
      const center = [lat, lng];
      const bounds = geohashQueryBounds(center, radiusMeters);

      const promises = [];
      for (const bound of bounds) {
        const query = db.collection('fcmTokens')
          .orderBy('geohash')
          .startAt(bound[0])
          .endAt(bound[1]);

        promises.push(query.get());
      }

      const snapshots = await Promise.all(promises);
      const matchingDocs = [];

      for (const snapshot of snapshots) {
        for (const doc of snapshot.docs) {
          const userLocation = doc.data().location;

          // Filter out users outside the radius
          const distanceInMeters = distanceBetween(
            [userLocation.latitude, userLocation.longitude],
            center
          );

          if (distanceInMeters <= radiusMeters) {
            matchingDocs.push(doc);
          }
        }
      }

      // Send push notifications to matching users
      const tokens = matchingDocs.map(doc => doc.data().token).filter(Boolean);

      if (tokens.length > 0) {
        const message = {
          notification: {
            title: '🚨 Lost Pet Alert Nearby',
            body: `${post.petName} was last seen near ${post.lastSeenLocation.address || 'your area'}`,
          },
          data: {
            type: 'lostPet',
            postId: postId,
            petName: post.petName,
          },
          tokens: tokens,
        };

        const response = await admin.messaging().sendMulticast(message);
        console.log(`Sent ${response.successCount} notifications for lost post ${postId}`);
      }

      return null;
    } catch (error) {
      console.error('Error sending lost pet notifications:', error);
      return null;
    }
  });

// ============================================================================
// Sighting Created - Notify Post Owner
// ============================================================================
exports.onSightingCreated = functions.firestore
  .document('lostPosts/{postId}/sightings/{sightingId}')
  .onCreate(async (snap, context) => {
    const sighting = snap.data();
    const postId = context.params.postId;

    try {
      // Get the lost post to find the owner
      const postDoc = await db.collection('lostPosts').doc(postId).get();

      if (!postDoc.exists) {
        console.log('Lost post not found');
        return null;
      }

      const post = postDoc.data();
      const ownerId = post.userId;

      // Get owner's FCM token
      const tokenDoc = await db.collection('fcmTokens').doc(ownerId).get();

      if (!tokenDoc.exists || !tokenDoc.data().token) {
        console.log('Owner FCM token not found');
        return null;
      }

      const token = tokenDoc.data().token;

      // Send notification to owner
      const message = {
        notification: {
          title: '👀 New Sighting Reported',
          body: `Someone reported seeing ${post.petName} near ${sighting.location.address || 'a location'}`,
        },
        data: {
          type: 'sighting',
          postId: postId,
          sightingId: context.params.sightingId,
        },
        token: token,
      };

      await admin.messaging().send(message);
      console.log(`Sent sighting notification for post ${postId}`);

      return null;
    } catch (error) {
      console.error('Error sending sighting notification:', error);
      return null;
    }
  });

// ============================================================================
// User Location Update - Store Geohash for Geoqueries
// ============================================================================
exports.updateUserLocation = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'User must be authenticated'
    );
  }

  const userId = context.auth.uid;
  const { latitude, longitude } = data;

  if (!latitude || !longitude) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'Location coordinates required'
    );
  }

  try {
    const geohash = geohashForLocation([latitude, longitude]);

    await db.collection('fcmTokens').doc(userId).set({
      location: {
        latitude,
        longitude,
      },
      geohash,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, { merge: true });

    return { success: true };
  } catch (error) {
    console.error('Error updating user location:', error);
    throw new functions.https.HttpsError('internal', 'Failed to update location');
  }
});

// ============================================================================
// Store FCM Token
// ============================================================================
exports.storeFCMToken = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'User must be authenticated'
    );
  }

  const userId = context.auth.uid;
  const { token } = data;

  if (!token) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'FCM token required'
    );
  }

  try {
    await db.collection('fcmTokens').doc(userId).set({
      token,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    }, { merge: true });

    return { success: true };
  } catch (error) {
    console.error('Error storing FCM token:', error);
    throw new functions.https.HttpsError('internal', 'Failed to store token');
  }
});

// ============================================================================
// Clean Up Old Resolved Posts (Scheduled Function)
// ============================================================================
exports.cleanupOldPosts = functions.pubsub
  .schedule('every 24 hours')
  .onRun(async (context) => {
    const thirtyDaysAgo = new Date();
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

    try {
      // Clean up old resolved lost posts
      const lostPostsQuery = db.collection('lostPosts')
        .where('status', '==', 'resolved')
        .where('updatedAt', '<', thirtyDaysAgo);

      const lostPostsSnapshot = await lostPostsQuery.get();
      const lostPostsDeletes = [];

      lostPostsSnapshot.forEach(doc => {
        lostPostsDeletes.push(doc.ref.delete());
      });

      await Promise.all(lostPostsDeletes);
      console.log(`Deleted ${lostPostsDeletes.length} old resolved lost posts`);

      // Clean up old resolved found posts
      const foundPostsQuery = db.collection('foundPosts')
        .where('status', '==', 'resolved')
        .where('updatedAt', '<', thirtyDaysAgo);

      const foundPostsSnapshot = await foundPostsQuery.get();
      const foundPostsDeletes = [];

      foundPostsSnapshot.forEach(doc => {
        foundPostsDeletes.push(doc.ref.delete());
      });

      await Promise.all(foundPostsDeletes);
      console.log(`Deleted ${foundPostsDeletes.length} old resolved found posts`);

      return null;
    } catch (error) {
      console.error('Error cleaning up old posts:', error);
      return null;
    }
  });
