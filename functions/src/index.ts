// 🧹 Clean wishlists when a product is deleted
export const cleanWishlistsOnProductDelete = onDocumentDeleted(
  "products/{productId}",
  async (event) => {
    const productId = event.params.productId;
    logger.info(`🧹 Product deleted: ${productId}. Cleaning wishlists...`);

    try {
      const snapshot = await db
        .collectionGroup("wishlist")
        .where(admin.firestore.FieldPath.documentId(), "==", productId)
        .get();

      if (snapshot.empty) {
        logger.info("⚠️ No wishlists contain this product.");
        return null;
      }

      // 🧭 Log every matched path
      logger.info(`🔍 Found ${snapshot.size} wishlist docs:`);
      snapshot.forEach((doc) => {
        logger.info(`📍 ${doc.ref.path}`);
      });

      const validDocs = snapshot.docs.filter((doc) =>
        doc.ref.path.startsWith("users/")
      );

      const batch = db.batch();
      validDocs.forEach((doc) => batch.delete(doc.ref));
      await batch.commit();

      logger.info(`✅ Removed ${productId} from ${validDocs.length} user wishlists.`);
    } catch (error) {
      logger.error("❌ Error cleaning wishlists:", error);
    }

    return null;
  }
);
