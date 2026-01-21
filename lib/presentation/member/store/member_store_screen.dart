import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';

class MemberStoreScreen extends StatefulWidget {
  const MemberStoreScreen({super.key});

  @override
  State<MemberStoreScreen> createState() => _MemberStoreScreenState();
}

class _MemberStoreScreenState extends State<MemberStoreScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<_ProductCategory> _categories = [
    _ProductCategory(name: '전체', icon: Icons.apps),
    _ProductCategory(name: '보충제', icon: Icons.fitness_center),
    _ProductCategory(name: '운동용품', icon: Icons.sports_gymnastics),
    _ProductCategory(name: '건강식품', icon: Icons.restaurant),
    _ProductCategory(name: '웨어', icon: Icons.checkroom),
  ];

  // 샘플 상품 데이터 (실제로는 쿠팡파트너스 API 연동)
  final List<_Product> _products = [
    _Product(
      id: '1',
      name: '옵티멈 뉴트리션 골드스탠다드 웨이 프로틴',
      category: '보충제',
      price: 89000,
      discountPrice: 75900,
      imageUrl: 'https://via.placeholder.com/200x200',
      affiliateUrl: 'https://link.coupang.com/example1',
      rating: 4.8,
      reviewCount: 12453,
    ),
    _Product(
      id: '2',
      name: '마이프로틴 임팩트 웨이 프로틴 2.5kg',
      category: '보충제',
      price: 65000,
      discountPrice: 52000,
      imageUrl: 'https://via.placeholder.com/200x200',
      affiliateUrl: 'https://link.coupang.com/example2',
      rating: 4.7,
      reviewCount: 8234,
    ),
    _Product(
      id: '3',
      name: '나이키 남성 드라이핏 트레이닝 티셔츠',
      category: '웨어',
      price: 45000,
      discountPrice: 35900,
      imageUrl: 'https://via.placeholder.com/200x200',
      affiliateUrl: 'https://link.coupang.com/example3',
      rating: 4.6,
      reviewCount: 3421,
    ),
    _Product(
      id: '4',
      name: '아디다스 파워리프팅 웨이트 벨트',
      category: '운동용품',
      price: 89000,
      discountPrice: 69000,
      imageUrl: 'https://via.placeholder.com/200x200',
      affiliateUrl: 'https://link.coupang.com/example4',
      rating: 4.9,
      reviewCount: 2156,
    ),
    _Product(
      id: '5',
      name: '헬스 그립 스트랩 손목보호대 세트',
      category: '운동용품',
      price: 25000,
      discountPrice: 18900,
      imageUrl: 'https://via.placeholder.com/200x200',
      affiliateUrl: 'https://link.coupang.com/example5',
      rating: 4.5,
      reviewCount: 5678,
    ),
    _Product(
      id: '6',
      name: '무설탕 프로틴바 12개입 박스',
      category: '건강식품',
      price: 32000,
      discountPrice: 25600,
      imageUrl: 'https://via.placeholder.com/200x200',
      affiliateUrl: 'https://link.coupang.com/example6',
      rating: 4.4,
      reviewCount: 9876,
    ),
    _Product(
      id: '7',
      name: 'BCAA 아미노산 파우더 500g',
      category: '보충제',
      price: 38000,
      discountPrice: 29800,
      imageUrl: 'https://via.placeholder.com/200x200',
      affiliateUrl: 'https://link.coupang.com/example7',
      rating: 4.6,
      reviewCount: 4532,
    ),
    _Product(
      id: '8',
      name: '룰루레몬 여성 요가 레깅스',
      category: '웨어',
      price: 128000,
      discountPrice: 98000,
      imageUrl: 'https://via.placeholder.com/200x200',
      affiliateUrl: 'https://link.coupang.com/example8',
      rating: 4.8,
      reviewCount: 6789,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<_Product> _getFilteredProducts(int tabIndex) {
    if (tabIndex == 0) return _products;
    final category = _categories[tabIndex].name;
    return _products.where((p) => p.category == category).toList();
  }

  void _openAffiliateLink(_Product product) {
    // 실제로는 url_launcher 패키지로 외부 링크 열기
    // 현재는 링크 복사 및 안내 메시지 표시
    Clipboard.setData(ClipboardData(text: product.affiliateUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} 링크가 복사되었습니다'),
        action: SnackBarAction(
          label: '확인',
          onPressed: () {},
        ),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 헤더
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '추천 상품',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '트레이너가 추천하는 운동/건강 용품',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // 카테고리 탭
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(color: AppColors.border),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                labelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                tabs: _categories.map((c) => Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(c.icon, size: 18),
                      const SizedBox(width: 6),
                      Text(c.name),
                    ],
                  ),
                )).toList(),
              ),
            ),

            // 상품 그리드
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: List.generate(_categories.length, (index) {
                  final products = _getFilteredProducts(index);
                  if (products.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 64,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '해당 카테고리에 상품이 없습니다',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, i) => _ProductCard(
                      product: products[i],
                      onTap: () => _openAffiliateLink(products[i]),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final _Product product;
  final VoidCallback onTap;

  const _ProductCard({
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final discountPercent = ((product.price - product.discountPrice) / product.price * 100).round();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 상품 이미지
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  child: Stack(
                    children: [
                      Center(
                        child: Icon(
                          Icons.shopping_bag,
                          size: 48,
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      // 할인율 배지
                      if (discountPercent > 0)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '$discountPercent%',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            // 상품 정보
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 상품명
                    Expanded(
                      child: Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // 별점
                    Row(
                      children: [
                        const Icon(Icons.star, size: 14, color: Colors.amber),
                        const SizedBox(width: 2),
                        Text(
                          product.rating.toString(),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${_formatNumber(product.reviewCount)})',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // 가격
                    if (discountPercent > 0) ...[
                      Text(
                        '${_formatPrice(product.price)}원',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                    Text(
                      '${_formatPrice(product.discountPrice)}원',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: discountPercent > 0 ? AppColors.error : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  String _formatNumber(int number) {
    if (number >= 10000) {
      return '${(number / 10000).toStringAsFixed(1)}만';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}천';
    }
    return number.toString();
  }
}

class _ProductCategory {
  final String name;
  final IconData icon;

  _ProductCategory({required this.name, required this.icon});
}

class _Product {
  final String id;
  final String name;
  final String category;
  final int price;
  final int discountPrice;
  final String imageUrl;
  final String affiliateUrl;
  final double rating;
  final int reviewCount;

  _Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.discountPrice,
    required this.imageUrl,
    required this.affiliateUrl,
    required this.rating,
    required this.reviewCount,
  });
}
