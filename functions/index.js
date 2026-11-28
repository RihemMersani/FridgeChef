// Cloud Functions for Firebase v2 — code serveur sécurisé.
// Se déclenche lorsqu'un utilisateur génère des recettes.
// Ne jamais envoyer de notifications FCM depuis Dart avec des identifiants Admin.
const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { logger } = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

exports.onRecipeGeneratedNotification = onDocumentCreated(
  'users/{uid}/notificationEvents/{eventId}',
  async (event) => {
    const uid = event.params.uid;
    const data = event.data?.data();
    if (!data || data.type !== 'recipe_generated') return;

    const tokenSnapshot = await admin.firestore()
      .collection('users').doc(uid).collection('fcmTokens').get();
    const tokens = [...new Set(tokenSnapshot.docs
      .map((doc) => doc.data().token)
      .filter((token) => typeof token === 'string' && token.length > 0))];
    if (tokens.length === 0) return;

    const count = Number(data.recipeCount || 0);
    const lang = data.languageCode || 'fr';
    const texts = {
      fr: ['Recettes prêtes !', `${count} recette(s) générée(s) avec Gemini.`],
      en: ['Recipes ready!', `${count} recipe(s) generated with Gemini.`],
      ar: ['الوصفات جاهزة!', `تم إنشاء ${count} وصفات باستخدام Gemini.`],
    };
    const [title, body] = texts[lang] || texts.fr;
    const appUrl = process.env.APP_URL;
    const webpush = appUrl && /^https:\/\//.test(appUrl)
      ? { fcmOptions: { link: appUrl } }
      : undefined;

    const response = await admin.messaging().sendEachForMulticast({
      tokens,
      notification: { title, body },
      data: { type: 'recipe_generated' },
      ...(webpush ? { webpush } : {}),
    });
    response.responses.forEach((result, index) => {
      if (!result.success) {
        logger.warn('FCM delivery error', {
          uid, index, code: result.error?.code,
        });
      }
    });
  },
);
