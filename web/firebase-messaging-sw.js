/* Firebase Cloud Messaging service worker (web background pushes).
 *
 * The config below is the PUBLIC Firebase web-app config (the same values that
 * end up in lib/firebase_options.dart). It is not a secret; protect it by
 * restricting the API key to your domains in Google Cloud Console.
 *
 * Fill these in after creating the new Firebase project:
 *   Firebase console → Project settings → Your apps → Web app → SDK setup and configuration
 */
importScripts('https://www.gstatic.com/firebasejs/11.6.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/11.6.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'BGU-KLDnbKRQYHn_fR4jrs_mWOuhAxiy9YYkNIgDcJQhL9YV_KyQVHDMqiaWrR8Z-Jhxus-ABopOPPV513SQW98',
  authDomain: 'linklaw-72a38.firebaseapp.com',
  projectId: 'linklaw-72a38',
  storageBucket: 'linklaw-72a38.firebasestorage.app',
  messagingSenderId: '228784848463',
  appId: '1:228784848463:web:cfc4762ebc81ba16f1f43a',
});

const messaging = firebase.messaging();

// Messages that include a `notification` block are displayed automatically by
// the Firebase SDK. Only data-only messages need to be shown manually here —
// showing both caused every push to appear twice.
messaging.onBackgroundMessage((payload) => {
  if (payload.notification) return;

  const data = payload.data || {};
  if (!data.title && !data.body) return;

  self.registration.showNotification(data.title || 'LawLink', {
    body: data.body || '',
    icon: '/icons/Icon-192.png',
    data,
  });
});
