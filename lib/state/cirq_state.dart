import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product.dart';
import '../services/supabase_service.dart';
import '../services/auth_service.dart';

class CirqState extends ChangeNotifier {
  final SupabaseService _supabase = SupabaseService();
  
  // Current User Session
  Session? _session;
  Map<String, dynamic>? _userProfile;
  // Mock Colleges for Nagpur scaling
  final List<College> _colleges = [
    College(id: 'iiitn', name: 'IIIT Nagpur', city: 'Nagpur', domain: 'iiitn.ac.in'),
    College(id: 'ycce', name: 'YCCE Nagpur', city: 'Nagpur', domain: 'ycce.edu'),
  ];

  // Currently selected college (Stage 1)
  late College _currentCollege;
  
  // View mode: 'college' (Stage 1) or 'city' (Stage 2)
  bool _isCityView = false;
  bool _isLoading = false;

  CirqState() {
    _currentCollege = _colleges[0]; // Default
    _initAuthListener();
  }

  void _initAuthListener() {
    _supabase.client.auth.onAuthStateChange.listen((data) {
      _session = data.session;
      if (_session != null) {
        _syncProfile();
      } else {
        _userProfile = null;
        _allProducts = [];
        notifyListeners();
      }
    });
  }

  Future<void> _syncProfile() async {
    final user = _session?.user;
    if (user != null) {
      _userProfile = await _supabase.getProfile(user.id);
      if (_userProfile != null) {
        final colId = _userProfile!['college_id'];
        _currentCollege = _colleges.firstWhere((c) => c.id == colId, orElse: () => _colleges[0]);
        loadProducts();
      }
    }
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

  List<Product> get favorites => _allProducts.where((p) => p.isFavorite).toList();
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  int get currentTab => _currentTab;
  College get currentCollege => _currentCollege;
  bool get isCityView => _isCityView;
  bool get isLoading => _isLoading;
  List<College> get availableColleges => _colleges;

  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _supabase.fetchProducts(
        collegeId: _isCityView ? null : _currentCollege.id,
        city: _isCityView ? _currentCollege.city : null,
      );

      _allProducts = data.map((json) => Product(
        id: json['id'],
        title: json['title'],
        price: '₹${json['price']}',
        condition: json['condition'],
        collegeId: json['college_id'],
        category: json['category'],
        sellerId: json['seller_id'] ?? '', 
        sellerName: 'Student', // Updated profile logic later
        imageUrl: (json['image_urls'] as List).isNotEmpty ? json['image_urls'][0] : 'https://picsum.photos/200',
        rating: (json['rating'] ?? 5.0).toDouble(),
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
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final auth = AuthService();
      final user = auth.currentUser;
      if (user == null) return false;

      String imageUrl = 'https://picsum.photos/400/300';
      
      if (auth.isMock) {
        // SIMULATOR MODE: Add to local list and skip DB
        debugPrint('🛠️ Simulator: Mocking listing creation...');
        if (imageFile != null) {
          imageUrl = imageFile.path; // Local path works for preview on Web
        }
        
        final newProduct = Product(
          id: 'mock-${DateTime.now().millisecondsSinceEpoch}',
          title: title,
          price: '₹$price',
          condition: condition,
          collegeId: _currentCollege.id,
          category: category,
          sellerId: user.id,
          sellerName: 'You (Simulator)',
          imageUrl: imageUrl, 
          rating: 5.0,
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
        'price': price,
        'category': category,
        'condition': condition,
        'description': description,
        'college_id': _currentCollege.id,
        'seller_id': user.id,
        'image_urls': [imageUrl],
        'created_at': DateTime.now().toIso8601String(),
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
}
