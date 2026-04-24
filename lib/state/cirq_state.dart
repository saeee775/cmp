import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product.dart';
import '../services/supabase_service.dart';
import '../services/auth_service.dart';

class CirqState extends ChangeNotifier {
  final SupabaseService _supabase = SupabaseService();
  final AuthService _auth = AuthService();
  
  // Currently selected college (Stage 1)
  College? _currentCollege;
  
  // View mode: 'college' (Stage 1) or 'city' (Stage 2)
  bool _isCityView = false;
  bool _isLoading = false;

  // Notifications
  int _unreadCount = 2; // Initial mock
  final List<Map<String, dynamic>> _notifications = [
    {'title': 'New Message', 'body': 'Alex: Is the calculator still available?', 'time': '2m ago', 'isUnread': true},
    {'title': 'Item Sold!', 'body': 'Your "Physics Notes" has been sold.', 'time': '1h ago', 'isUnread': true},
    {'title': 'Verified', 'body': 'Your student ID has been verified.', 'time': '1d ago', 'isUnread': false},
  ];

  CirqState() {
    _auth.addListener(_onAuthChanged);
    _onAuthChanged(); // Initial state check
  }

  void _onAuthChanged() {
    if (_auth.isAuthenticated) {
      if (_auth.profile != null) {
        final profile = _auth.profile!;
        // Sync current college from profile
        if (profile['college_id'] != null) {
          final colData = profile['colleges']; // Joined data if fetched, else we fallback
          _currentCollege = College(
            id: profile['college_id'],
            name: colData?['name'] ?? 'Your Campus',
            city: colData?['city'] ?? 'Nagpur',
            domain: colData?['domain'] ?? '',
          );
        }
      }
      loadProducts();
    } else {
      _allProducts = [];
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  List<Product> _allProducts = [];

  String _searchQuery = '';
  String _selectedCategory = 'All';
  int _currentTab = 0;

  List<Product> get products {
    return _allProducts.where((p) {
      final matchesSearch = p.title.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCat = _selectedCategory == 'All' || p.category == _selectedCategory;
      return matchesSearch && matchesCat;
    }).toList();
  }

  List<Product> get myListings {
    final userId = _auth.currentUser?.id;
    return _allProducts.where((p) => p.sellerId == userId).toList();
  }

  String get userName => _auth.profile?['full_name'] ?? (_auth.isMock ? 'Simulator User' : 'Student');
  String get userEmail => _auth.currentUser?.email ?? 'No email';
  
  List<Product> get favorites => _allProducts.where((p) => p.isFavorite).toList();
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  int get currentTab => _currentTab;
  
  College get currentCollege => _currentCollege ?? College(id: '', name: 'Loading...', city: '', domain: '');
  
  bool get isCityView => _isCityView;
  bool get isLoading => _isLoading;
  int get unreadCount => _unreadCount;
  List<Map<String, dynamic>> get notifications => _notifications;

  void clearNotifications() {
    _unreadCount = 0;
    for (var n in _notifications) { n['isUnread'] = false; }
    notifyListeners();
  }

  Future<void> loadProducts() async {
    // Prevent double loading if not needed
    if (_auth.isMock) {
      _allProducts = []; // Add mocks here if needed
      notifyListeners();
      return;
    }

    if (!_auth.isAuthenticated || _currentCollege == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final data = await _supabase.fetchProducts(
        collegeId: _isCityView ? null : _currentCollege!.id,
        city: _isCityView ? _currentCollege!.city : null,
      );

      _allProducts = data.map<Product>((json) => Product(
        id: json['id'],
        title: json['title'],
        price: '₹${json['price']}',
        condition: json['condition'],
        collegeId: json['college_id'],
        category: json['category'],
        sellerId: json['seller_id'] ?? '', 
        sellerName: json['seller']?['full_name'] ?? 'Student',
        isSellerVerified: true, 
        status: (json['is_sold'] ?? false) ? 'sold' : 'available',
        imageUrl: (json['image_urls'] as List).isNotEmpty ? json['image_urls'][0] : 'https://picsum.photos/200',
        campusLocation: json['campus_location'] ?? 'Main Gate',
        purchaseYear: json['purchase_year'] ?? '2023',
        isNegotiable: json['is_negotiable'] ?? true,
      )).toList();
    } catch (e) {
      debugPrint('Error loading products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearch(String q) { _searchQuery = q; notifyListeners(); }
  void setCategory(String c) { _selectedCategory = c; notifyListeners(); }
  void toggleFavorite(String id) {
    final i = _allProducts.indexWhere((p) => p.id == id);
    if (i != -1) {
      _allProducts[i].isFavorite = !_allProducts[i].isFavorite;
      notifyListeners();
    }
  }
  void setTab(int i) { _currentTab = i; notifyListeners(); }
  
  Future<void> updateProfile({required String fullName}) async {
    await _auth.updateProfile(fullName: fullName);
  }

  void setCollege(College c) {
    _currentCollege = c;
    loadProducts();
  }

  void toggleCityView(bool val) {
    _isCityView = val;
    loadProducts();
  }

  Future<bool> addProduct({
    required String title,
    required double price,
    required String category,
    required String condition,
    XFile? imageFile,
    String? description,
    required String campusLocation,
    required String purchaseYear,
    required bool isNegotiable,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = _auth.currentUser;
      if (user == null || _currentCollege == null) return false;

      String imageUrl = 'https://picsum.photos/400/300';
      
      if (_auth.isMock) {
        debugPrint('🛠️ Simulator: Mocking listing creation...');
        if (imageFile != null) imageUrl = imageFile.path;
        
        final newProduct = Product(
          id: 'mock-${DateTime.now().millisecondsSinceEpoch}',
          title: title,
          price: '₹$price',
          condition: condition,
          collegeId: _currentCollege!.id,
          category: category,
          sellerId: user.id,
          sellerName: 'You (Simulator)',
          imageUrl: imageUrl, 
          campusLocation: campusLocation,
          purchaseYear: purchaseYear,
          isNegotiable: isNegotiable,
        );
        
        _allProducts.insert(0, newProduct);
        _isLoading = false;
        notifyListeners();
        return true;
      }

      // REAL MODE: Upload to Supabase
      if (imageFile != null) {
        imageUrl = await _supabase.uploadImage(imageFile);
      }

      await _supabase.createProduct({
        'title': title,
        'description': description,
        'price': price,
        'category': category == 'Other' ? 'Electronics' : category, 
        'condition': condition,
        'college_id': _currentCollege!.id,
        'seller_id': user.id,
        'image_urls': [imageUrl],
        'is_sold': false,
        'created_at': DateTime.now().toIso8601String(),
        'campus_location': campusLocation,
        'purchase_year': purchaseYear,
        'is_negotiable': isNegotiable,
      });

      await loadProducts();
      return true;
    } catch (e) {
      debugPrint('Error adding product: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsSold(String productId) async {
    final auth = AuthService();
    if (auth.isMock) {
      final i = _allProducts.indexWhere((p) => p.id == productId);
      if (i != -1) {
        _allProducts[i] = _allProducts[i].copyWith(status: 'sold');
        notifyListeners();
      }
      return;
    }

    try {
      await _supabase.updateProductStatus(productId, 'sold');
      await loadProducts();
    } catch (e) {
      debugPrint('Error marking as sold: $e');
    }
  }
}

extension ProductExtension on Product {
  Product copyWith({String? status}) {
    return Product(
      id: id,
      title: title,
      price: price,
      condition: condition,
      collegeId: collegeId,
      imageUrl: imageUrl,
      category: category,
      sellerId: sellerId,
      sellerName: sellerName,
      campusLocation: campusLocation,
      purchaseYear: purchaseYear,
      isNegotiable: isNegotiable,
      isSellerVerified: isSellerVerified,
      status: status ?? this.status,
      isFavorite: isFavorite,
    );
  }
}
