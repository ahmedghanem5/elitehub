const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

exports.onNewCarCreated = functions.firestore
  .document('cars/{carId}')
  .onCreate(async (snap, context) => {
    const carId = context.params.carId;
    const data = snap.data() || {};

    const title = data.title || 'عربية جديدة متاحة';
    const brand = data.brand || '';
    const model = data.model || '';

    const body =
      (brand + ' ' + model).trim() || 'تم إضافة عربية جديدة، اضغط للتفاصيل';

    const payload = {
      notification: {
        title: title,
        body: body,
      },
      data: {
        carId: carId,
        click_action: 'FLUTTER_NOTIFICATION_CLICK',
      },
    };

    try {
      await admin.messaging().sendToTopic('new_cars', payload);
      console.log('Notification sent for car:', carId);
    } catch (error) {
      console.error('Error sending notification:', error);
    }
  });
