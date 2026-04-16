// lib/core/models/models.dart

class User {
  final String id, name, email, role;
  final String? phone, avatarUrl;
  const User({required this.id, required this.name, required this.email, required this.role, this.phone, this.avatarUrl});
  factory User.fromJson(Map<String, dynamic> j) => User(
    id: j['id'], name: j['name'], email: j['email'], role: j['role'],
    phone: j['phone'], avatarUrl: j['avatar_url'],
  );
}

class Store {
  final String id, storeName, address;
  final double latitude, longitude, ratingAvg;
  final int ratingCount;
  final String? logoUrl, bannerUrl, description, phone;
  final List<String> tags;
  final double? distanceKm;
  const Store({
    required this.id, required this.storeName, required this.address,
    required this.latitude, required this.longitude,
    required this.ratingAvg, required this.ratingCount,
    this.logoUrl, this.bannerUrl, this.description, this.phone,
    this.tags = const [], this.distanceKm,
  });
  factory Store.fromJson(Map<String, dynamic> j) => Store(
    id: j['id'], storeName: j['store_name'], address: j['address'],
    latitude: (j['latitude'] as num).toDouble(), longitude: (j['longitude'] as num).toDouble(),
    ratingAvg: (j['rating_avg'] as num?)?.toDouble() ?? 0.0,
    ratingCount: (j['rating_count'] as num?)?.toInt() ?? 0,
    logoUrl: j['logo_url'], bannerUrl: j['banner_url'],
    description: j['description'], phone: j['phone'],
    tags: (j['tags'] as List?)?.cast<String>() ?? [],
    distanceKm: (j['distance_km'] as num?)?.toDouble(),
  );
}

class FoodListing {
  final String id, storeId, storeName, title, status;
  final double originalPrice, discountedPrice;
  final double? discountPct, distanceKm;
  final int quantityTotal, quantityAvailable;
  final DateTime pickupStart, pickupEnd;
  final String? imageUrl, storeLogoUrl, storeAddress;
  final double? storeRating;
  final int? storeRatingCount;
  final List<String> dietaryTags, allergens;

  const FoodListing({
    required this.id, required this.storeId, required this.storeName,
    required this.title, required this.status, required this.originalPrice,
    required this.discountedPrice, required this.quantityTotal,
    required this.quantityAvailable, required this.pickupStart, required this.pickupEnd,
    this.discountPct, this.distanceKm, this.imageUrl, this.storeLogoUrl,
    this.storeAddress, this.storeRating, this.storeRatingCount,
    this.dietaryTags = const [], this.allergens = const [],
  });

  factory FoodListing.fromJson(Map<String, dynamic> j) => FoodListing(
    id: j['id'], storeId: j['store_id'], storeName: j['store_name'] ?? '',
    title: j['title'], status: j['status'],
    originalPrice: (j['original_price'] as num).toDouble(),
    discountedPrice: (j['discounted_price'] as num).toDouble(),
    discountPct: (j['discount_pct'] as num?)?.toDouble(),
    distanceKm: (j['distance_km'] as num?)?.toDouble(),
    quantityTotal: j['quantity_total'], quantityAvailable: j['quantity_available'],
    pickupStart: DateTime.parse(j['pickup_start']),
    pickupEnd: DateTime.parse(j['pickup_end']),
    imageUrl: j['image_url'], storeLogoUrl: j['store_logo'],
    storeAddress: j['store_address'],
    storeRating: (j['store_rating'] as num?)?.toDouble(),
    storeRatingCount: j['store_rating_count'],
    dietaryTags: (j['dietary_tags'] as List?)?.cast<String>() ?? [],
    allergens: (j['allergens'] as List?)?.cast<String>() ?? [],
  );

  bool get isSoldOut => status == 'sold_out' || quantityAvailable == 0;
  bool get isExpired => pickupEnd.isBefore(DateTime.now());
  double get savings => originalPrice - discountedPrice;
}

class Reservation {
  final String id, listingId, storeId, status;
  final int quantity;
  final double totalPrice;
  final DateTime reservedAt;
  final DateTime? collectedAt, cancelledAt;
  final String? listingTitle, listingImage, storeName, storeAddress, storeLogoUrl, notes, qrCode;
  final DateTime? pickupStart, pickupEnd;
  final double? storeLat, storeLng;

  const Reservation({
    required this.id, required this.listingId, required this.storeId,
    required this.status, required this.quantity, required this.totalPrice,
    required this.reservedAt, this.collectedAt, this.cancelledAt,
    this.listingTitle, this.listingImage, this.storeName, this.storeAddress,
    this.storeLogoUrl, this.notes, this.qrCode, this.pickupStart, this.pickupEnd,
    this.storeLat, this.storeLng,
  });

  factory Reservation.fromJson(Map<String, dynamic> j) => Reservation(
    id: j['id'], listingId: j['listing_id'], storeId: j['store_id'], status: j['status'],
    quantity: j['quantity'], totalPrice: (j['total_price'] as num).toDouble(),
    reservedAt: DateTime.parse(j['reserved_at']),
    collectedAt: j['collected_at'] != null ? DateTime.parse(j['collected_at']) : null,
    cancelledAt: j['cancelled_at'] != null ? DateTime.parse(j['cancelled_at']) : null,
    listingTitle: j['listing_title'], listingImage: j['listing_image'],
    storeName: j['store_name'], storeAddress: j['store_address'],
    storeLogoUrl: j['store_logo'], notes: j['notes'], qrCode: j['qr_code'],
    pickupStart: j['pickup_start'] != null ? DateTime.parse(j['pickup_start']) : null,
    pickupEnd: j['pickup_end'] != null ? DateTime.parse(j['pickup_end']) : null,
    storeLat: (j['store_lat'] as num?)?.toDouble(),
    storeLng: (j['store_lng'] as num?)?.toDouble(),
  );
}

class Review {
  final String id, userId, storeId;
  final int rating;
  final String? comment, customerName, customerAvatar;
  final DateTime createdAt;
  const Review({required this.id, required this.userId, required this.storeId, required this.rating, required this.createdAt, this.comment, this.customerName, this.customerAvatar});
  factory Review.fromJson(Map<String, dynamic> j) => Review(
    id: j['id'], userId: j['user_id'], storeId: j['store_id'],
    rating: j['rating'], comment: j['comment'],
    customerName: j['customer_name'], customerAvatar: j['customer_avatar'],
    createdAt: DateTime.parse(j['created_at']),
  );
}

class ChatMessage {
  final String id, chatId, senderId, message;
  final bool isRead;
  final DateTime createdAt;
  final String? senderName, senderAvatar;
  const ChatMessage({required this.id, required this.chatId, required this.senderId, required this.message, required this.isRead, required this.createdAt, this.senderName, this.senderAvatar});
  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    id: j['id'], chatId: j['chat_id'], senderId: j['sender_id'], message: j['message'],
    isRead: j['is_read'] ?? false, createdAt: DateTime.parse(j['created_at']),
    senderName: j['sender_name'], senderAvatar: j['sender_avatar'],
  );
}

class AppNotification {
  final String id, title, message, type;
  final bool isRead;
  final DateTime createdAt;
  final Map<String, dynamic>? data;
  const AppNotification({required this.id, required this.title, required this.message, required this.type, required this.isRead, required this.createdAt, this.data});
  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
    id: j['id'], title: j['title'], message: j['message'], type: j['type'],
    isRead: j['is_read'] ?? false, createdAt: DateTime.parse(j['created_at']),
    data: j['data'],
  );
}
