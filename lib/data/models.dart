class User {
  const User({required this.id, required this.identifier, required this.name});

  final int id;
  final String identifier;
  final String name;

  factory User.fromRow(Map<String, Object?> r) => User(
    id: r['id'] as int,
    identifier: r['identifier'] as String,
    name: r['name'] as String,
  );
}

class Category {
  const Category({
    required this.id,
    required this.groupName,
    required this.name,
  });

  final int id;
  final String groupName;
  final String name;

  factory Category.fromRow(Map<String, Object?> r) => Category(
    id: r['id'] as int,
    groupName: r['group_name'] as String,
    name: r['name'] as String,
  );
}

class Variant {
  const Variant({
    required this.id,
    required this.productId,
    required this.label,
    required this.price,
    this.originalPrice,
  });

  final int id;
  final int productId;
  final String label;
  final int price;
  final int? originalPrice;

  int? get discountPercent {
    final o = originalPrice;
    if (o == null || o <= price) return null;
    return ((o - price) * 100 / o).round();
  }

  factory Variant.fromRow(Map<String, Object?> r) => Variant(
    id: r['id'] as int,
    productId: r['product_id'] as int,
    label: r['label'] as String,
    price: r['price'] as int,
    originalPrice: r['original_price'] as int?,
  );
}

/// A product as shown on cards: carries its cheapest variant's price.
class Product {
  const Product({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.image,
    required this.rating,
    required this.sold,
    required this.freeShipping,
    required this.description,
    required this.price,
    this.originalPrice,
  });

  final int id;
  final int categoryId;
  final String name;
  final String? image;
  final double rating;
  final int sold;
  final bool freeShipping;
  final String description;
  final int price;
  final int? originalPrice;

  factory Product.fromRow(Map<String, Object?> r) => Product(
    id: r['id'] as int,
    categoryId: r['category_id'] as int,
    name: r['name'] as String,
    image: r['image'] as String?,
    rating: (r['rating'] as num).toDouble(),
    sold: r['sold'] as int,
    freeShipping: (r['free_shipping'] as int) == 1,
    description: r['description'] as String,
    price: r['price'] as int,
    originalPrice: r['original_price'] as int?,
  );
}

class Review {
  const Review({
    required this.userName,
    required this.rating,
    required this.body,
  });

  final String userName;
  final int rating;
  final String body;

  factory Review.fromRow(Map<String, Object?> r) => Review(
    userName: r['user_name'] as String,
    rating: r['rating'] as int,
    body: r['body'] as String,
  );
}

class CartLine {
  const CartLine({
    required this.id,
    required this.productId,
    required this.variantId,
    required this.qty,
    required this.selected,
    required this.productName,
    required this.image,
    required this.variantLabel,
    required this.price,
  });

  final int id;
  final int productId;
  final int variantId;
  final int qty;
  final bool selected;
  final String productName;
  final String? image;
  final String variantLabel;
  final int price;

  int get lineTotal => price * qty;

  factory CartLine.fromRow(Map<String, Object?> r) => CartLine(
    id: r['id'] as int,
    productId: r['product_id'] as int,
    variantId: r['variant_id'] as int,
    qty: r['qty'] as int,
    selected: (r['selected'] as int) == 1,
    productName: r['product_name'] as String,
    image: r['image'] as String?,
    variantLabel: r['variant_label'] as String,
    price: r['price'] as int,
  );
}

class Address {
  const Address({
    required this.recipient,
    required this.phone,
    required this.street,
    required this.city,
  });

  final String recipient;
  final String phone;
  final String street;
  final String city;

  String get fullText => '$street\n$city';

  factory Address.fromRow(Map<String, Object?> r) => Address(
    recipient: r['recipient'] as String,
    phone: r['phone'] as String,
    street: r['street'] as String,
    city: r['city'] as String,
  );
}

/// One line going into checkout: from the cart ([cartItemId] set) or "Beli" now.
class CheckoutLine {
  const CheckoutLine({
    required this.productId,
    required this.variantId,
    required this.qty,
    required this.productName,
    required this.image,
    required this.variantLabel,
    required this.price,
    this.cartItemId,
  });

  final int productId;
  final int variantId;
  final int qty;
  final String productName;
  final String? image;
  final String variantLabel;
  final int price;
  final int? cartItemId;

  int get lineTotal => price * qty;

  factory CheckoutLine.fromCart(CartLine c) => CheckoutLine(
    productId: c.productId,
    variantId: c.variantId,
    qty: c.qty,
    productName: c.productName,
    image: c.image,
    variantLabel: c.variantLabel,
    price: c.price,
    cartItemId: c.id,
  );
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.variantLabel,
    required this.price,
    required this.qty,
    required this.image,
  });

  final int productId;
  final String name;
  final String variantLabel;
  final int price;
  final int qty;
  final String? image;

  factory OrderItem.fromRow(Map<String, Object?> r) => OrderItem(
    productId: r['product_id'] as int,
    name: r['name'] as String,
    variantLabel: r['variant_label'] as String,
    price: r['price'] as int,
    qty: r['qty'] as int,
    image: r['image'] as String?,
  );
}

class Order {
  const Order({
    required this.id,
    required this.subtotal,
    required this.shippingFee,
    required this.serviceFee,
    required this.total,
    required this.shippingMethod,
    required this.paymentMethod,
    required this.status,
    required this.address,
    required this.createdAt,
    required this.items,
  });

  final int id;
  final int subtotal;
  final int shippingFee;
  final int serviceFee;
  final int total;
  final String shippingMethod;
  final String paymentMethod;
  final String status;
  final Address address;
  final DateTime createdAt;
  final List<OrderItem> items;

  String get code => 'PSN-${id.toString().padLeft(6, '0')}';

  int get itemCount => items.fold(0, (sum, i) => sum + i.qty);
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.orderId,
    required this.title,
    required this.image,
    required this.createdAt,
  });

  final int id;
  final int? orderId;
  final String title;
  final String? image;
  final DateTime createdAt;

  factory AppNotification.fromRow(Map<String, Object?> r) => AppNotification(
    id: r['id'] as int,
    orderId: r['order_id'] as int?,
    title: r['title'] as String,
    image: r['image'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
  );
}
