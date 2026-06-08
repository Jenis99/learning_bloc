import 'package:flutter/material.dart';
import '../models/asset.dart';
import 'price_sparkline.dart';

/// Individual interactive card displaying real-time asset stats.
/// Includes visual flash indicators (green/red background flash) on price ticks.
class AssetCard extends StatefulWidget {
  final Asset asset;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const AssetCard({
    super.key,
    required this.asset,
    required this.isSelected,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  State<AssetCard> createState() => _AssetCardState();
}

class _AssetCardState extends State<AssetCard> with SingleTickerProviderStateMixin {
  late AnimationController _flashController;
  late Animation<Color?> _flashColorAnimation;

  @override
  void initState() {
    super.initState();
    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _flashColorAnimation = ColorTween(
      begin: Colors.transparent,
      end: Colors.transparent,
    ).animate(_flashController);
  }

  @override
  void didUpdateWidget(covariant AssetCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Trigger price change background flash
    if (widget.asset.currentPrice != oldWidget.asset.currentPrice) {
      final bool isUp = widget.asset.currentPrice > oldWidget.asset.currentPrice;
      final Color flashColor = isUp 
          ? const Color(0xFF10B981).withOpacity(0.15) // Green flash
          : const Color(0xFFEF4444).withOpacity(0.15); // Red flash

      _flashColorAnimation = ColorTween(
        begin: flashColor,
        end: Colors.transparent,
      ).animate(CurvedAnimation(
        parent: _flashController,
        curve: Curves.easeOut,
      ));

      _flashController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _flashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isPositive = widget.asset.changePercentage >= 0;
    final String formattedPrice = widget.asset.currentPrice >= 1000
        ? '\$${widget.asset.currentPrice.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}'
        : '\$${widget.asset.currentPrice.toStringAsFixed(2)}';

    final String formattedChange = '${isPositive ? '+' : ''}${widget.asset.changePercentage.toStringAsFixed(2)}%';
    final Color trendColor = isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return AnimatedBuilder(
      animation: _flashColorAnimation,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: widget.isSelected 
                ? const Color(0xFF1E293B) // slate-800
                : const Color(0xFF0F172A).withOpacity(0.6), // slate-900 with opacity
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.isSelected 
                  ? const Color(0xFF6366F1) // indigo-500
                  : const Color(0xFF334155).withOpacity(0.5), // slate-700
              width: widget.isSelected ? 1.5 : 1.0,
            ),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: Stack(
            children: [
              // Animated color flash overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: _flashColorAnimation.value,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              // Main content
              InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      // Asset details (Symbol & Name)
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  widget.asset.symbol,
                                  style: const TextStyle(
                                    color: Color(0xFFF8FAFC),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (widget.asset.isFavorite)
                                  const Icon(
                                    Icons.star,
                                    color: Color(0xFFF59E0B), // Amber star
                                    size: 14,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.asset.name,
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      
                      // Mini Sparkline
                      Expanded(
                        flex: 3,
                        child: SizedBox(
                          height: 35,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: PriceSparkline(
                              data: widget.asset.priceHistory,
                              isPositive: isPositive,
                              fillGradient: false,
                            ),
                          ),
                        ),
                      ),
                      
                      // Price & Live Change
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              formattedPrice,
                              style: const TextStyle(
                                color: Color(0xFFF8FAFC),
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Courier', // Monospace font helps prevent text shifting on updates
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: trendColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                formattedChange,
                                style: TextStyle(
                                  color: trendColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Favorite Toggle Button
                      IconButton(
                        icon: Icon(
                          widget.asset.isFavorite ? Icons.star : Icons.star_border,
                          color: widget.asset.isFavorite ? const Color(0xFFF59E0B) : const Color(0xFF64748B),
                          size: 20,
                        ),
                        onPressed: widget.onFavoriteTap,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
