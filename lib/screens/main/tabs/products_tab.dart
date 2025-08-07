import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tarim_piyasa/providers/product_provider.dart';
import 'package:tarim_piyasa/providers/auth_provider.dart';
import 'package:tarim_piyasa/models/product_model.dart';
import 'package:tarim_piyasa/utils/theme.dart';
import 'package:tarim_piyasa/widgets/product_card.dart';
import 'package:tarim_piyasa/widgets/filter_bottom_sheet.dart';
import 'package:tarim_piyasa/screens/product/product_detail_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class ProductsTab extends StatefulWidget {
  const ProductsTab({super.key});

  @override
  State<ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<ProductsTab> {
  final RefreshController _refreshController = RefreshController();
  final TextEditingController _searchController = TextEditingController();
  bool _showSearchBar = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      productProvider.clearFilters();
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onRefresh() async {
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    await productProvider._loadProducts();
    _refreshController.refreshCompleted();
  }

  void _onLoading() async {
    // Daha fazla ürün yükleme (pagination)
    _refreshController.loadComplete();
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const FilterBottomSheet(),
    );
  }

  void _onProductTap(ProductModel product) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    
    // Görüntülenme sayısını artır
    productProvider.incrementViewCount(product.id);
    
    // Kullanıcının görüntülediği ürünlere ekle
    if (authProvider.currentUser != null) {
      authProvider.addViewedProduct(product.id);
    }
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: _showSearchBar
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Ürün ara...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: AppTheme.white.withOpacity(0.7)),
                ),
                style: const TextStyle(color: AppTheme.white),
                onChanged: (value) {
                  final productProvider = Provider.of<ProductProvider>(context, listen: false);
                  productProvider.setSearchQuery(value);
                },
              )
            : const Text('Tarım Piyasa'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: AppTheme.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_showSearchBar ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _showSearchBar = !_showSearchBar;
                if (!_showSearchBar) {
                  _searchController.clear();
                  final productProvider = Provider.of<ProductProvider>(context, listen: false);
                  productProvider.setSearchQuery('');
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, child) {
          if (productProvider.isLoading && productProvider.products.isEmpty) {
            return _buildLoadingShimmer();
          }

          if (productProvider.filteredProducts.isEmpty) {
            return _buildEmptyState();
          }

          return SmartRefresher(
            controller: _refreshController,
            enablePullDown: true,
            enablePullUp: false,
            onRefresh: _onRefresh,
            onLoading: _onLoading,
            header: const WaterDropHeader(),
            child: CustomScrollView(
              slivers: [
                // Kategori filtreleri
                SliverToBoxAdapter(
                  child: _buildCategoryFilters(),
                ),
                
                // Ürün listesi
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final product = productProvider.filteredProducts[index];
                        return ProductCard(
                          product: product,
                          onTap: () => _onProductTap(product),
                        );
                      },
                      childCount: productProvider.filteredProducts.length,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            height: 200,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: AppTheme.grey.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Ürün bulunamadı',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppTheme.grey,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Arama kriterlerinizi değiştirmeyi deneyin',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.grey.withOpacity(0.7),
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              final productProvider = Provider.of<ProductProvider>(context, listen: false);
              productProvider.clearFilters();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: AppTheme.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Filtreleri Temizle'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilters() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildCategoryChip('Tümü', null),
          _buildCategoryChip('Tarım Aletleri', ProductCategory.tarimAletleri),
          _buildCategoryChip('Gübre', ProductCategory.gubre),
          _buildCategoryChip('İlaç', ProductCategory.ilac),
          _buildCategoryChip('Sebze', ProductCategory.sebze),
          _buildCategoryChip('Meyve', ProductCategory.meyve),
          _buildCategoryChip('Tohum', ProductCategory.tohum),
          _buildCategoryChip('Fide', ProductCategory.fide),
          _buildCategoryChip('Hayvan Yemi', ProductCategory.hayvanYemi),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, ProductCategory? category) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        final isSelected = productProvider.selectedCategory == category;
        
        return Container(
          margin: const EdgeInsets.only(right: 8),
          child: FilterChip(
            label: Text(
              label,
              style: TextStyle(
                color: isSelected ? AppTheme.white : AppTheme.grey,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontFamily: 'Poppins',
              ),
            ),
            selected: isSelected,
            onSelected: (selected) {
              productProvider.setCategory(selected ? category : null);
            },
            backgroundColor: AppTheme.white,
            selectedColor: AppTheme.primaryGreen,
            checkmarkColor: AppTheme.white,
            side: BorderSide(
              color: isSelected ? AppTheme.primaryGreen : AppTheme.grey.withOpacity(0.3),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        );
      },
    );
  }
} 