/*
 * FCM Web : recopier les valeurs publiques de la configuration Web depuis
 * lib/firebase_options.dart -> DefaultFirebaseOptions.web.
 * Ne jamais placer une clé de compte de service ou une clé serveur ici.
 * Documentation: https://firebase.google.com/docs/cloud-messaging/flutter/receive-messages
 */
importScripts('https://www.gstatic.com/firebasejs/13.0.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/13.0.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyD_SRwbjtMqIi_3aSqgKKG0yCR6FiJ9uWM',
  authDomain: 'fridgechef-5d183.firebaseapp.com',
  projectId: 'fridgechef-5d183',
  messagingSenderId: '197865395045',
  appId: '1:197865395045:web:d1c1a61f72df1339a5078c',
});

const messaging = firebase.messaging();

// Le SDK affiche normalement lui-même les messages avec champ notification.
// Ici, afficher uniquement les messages *data-only* pour éviter les doublons.
messaging.onBackgroundMessage((payload) => {
  if (payload.notification) return;
  const title = payload.data?.title || 'FridgeChef';
  const body = payload.data?.body || '';
  self.registration.showNotification(title, {
    body,
    icon: '/icons/Icon-192.png',
    data: { url: '/' },
  });
});
