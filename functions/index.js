const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

/**
 * دي الفنكشن اللي هتشتغل أوتوماتيك لما عربية جديدة تتضاف
 * في كولكشن "cars" في Firestore
 */
exports.onNewCarCreated = functions.firestore
  .document("cars/{carId}") // لو عندك اسم تاني للكولكشن غيّر cars هنا
  .onCreate(async (snap, context) => {
    const car = snap.data() || {};

    const title = car.title || "سيارة جديدة";
    const year = car.year ? `موديل ${car.year}` : "";
    const price = car.price ? `بسعر ${car.price} جـ` : "";

    const payload = {
      notification: {
        title: "🚗 عربية جديدة في Elite Hub!",
        body: `${title} ${year} ${price}`.trim(),
      },
      data: {
        carId: context.params.carId,
      },
    };

    // إرسال الإشعار لكل اللي مشتركين في topic "new_cars"
    await admin.messaging().sendToTopic("new_cars", payload);

    console.log("Notification sent for new car:", context.params.carId);
    return null;
  });
