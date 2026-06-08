import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/asset.dart';
import 'price_sparkline.dart';

/// Shows detail analysis card for the focused asset.
/// Auto-calculates stats (High, Low, Average) from historical prices.
class DetailPanel extends StatelessWidget {
  final Asset? asset;
  final VoidCallback onFavoriteToggle;

  const DetailPanel({
    super.key,
    required this.asset,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    if (asset == null) {
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A).withOpacity(0.6), // slate-900
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF334155).withOpacity(0.4)),
        ),
        padding: const EdgeInsets.all(24),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 64,
                color: Color(0xFF475569), // slate-600
              ),
              SizedBox(height: 16),
              Text(
                'No Asset Selected',
                style: TextStyle(
                  color: Color(0xFFF8FAFC),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Select a cryptocurrency or stock from the panel on the left to see live charting and stats.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF64748B), // slate-500
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final double currentPrice = asset!.currentPrice;
    final List<double> history = asset!.priceHistory;
    final bool isPositive = asset!.changePercentage >= 0;
    
    // Dynamic Stats calculation
    final double high = history.isNotEmpty ? history.reduce(math.max) : currentPrice;
    final double low = history.isNotEmpty ? history.reduce(math.min) : currentPrice;
    final double average = history.isNotEmpty 
        ? history.reduce((value, element) => value + element) / history.length 
        : currentPrice;

    final String formattedPrice = _formatCurrency(currentPrice);
    final String formattedChange = '${isPositive ? '+' : ''}${asset!.changePercentage.toStringAsFixed(2)}%';
    final Color trendColor = isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withOpacity(0.6), // slate-900
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF334155).withOpacity(0.4)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6366F1).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          asset!.symbol,
                          style: const TextStyle(
                            color: Color(0xFF818CF8), // indigo-400
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        asset!.name,
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        formattedPrice,
                        style: const TextStyle(
                          color: Color(0xFFF8FAFC),
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Courier',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: trendColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          formattedChange,
                          style: TextStyle(
                            color: trendColor,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              // Favorite Toggle
              ElevatedButton.icon(
                onPressed: onFavoriteToggle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: asset!.isFavorite 
                      ? const Color(0xFFF59E0B).withOpacity(0.15)
                      : const Color(0xFF1E293B),
                  foregroundColor: asset!.isFavorite 
                      ? const Color(0xFFF59E0B)
                      : const Color(0xFF94A3B8),
                  elevation: 0,
                  side: BorderSide(
                    color: asset!.isFavorite 
                        ? const Color(0xFFF59E0B).withOpacity(0.4)
                        : const Color(0xFF334155),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                icon: Icon(asset!.isFavorite ? Icons.star : Icons.star_border, size: 18),
                label: Text(asset!.isFavorite ? 'Favorited' : 'Favorite'),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          const Divider(color: Color(0xFF334155)),
          const SizedBox(height: 16),
          
          const Text(
            'Live Performance (Last 20 ticks)',
            style: TextStyle(
              color: Color(0xFFF8FAFC),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          // Chart Container
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF020617).withOpacity(0.4), // dark background
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF334155).withOpacity(0.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: PriceSparkline(
                  data: history,
                  isPositive: isPositive,
                  fillGradient: true,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          const Text(
            'Session Overview',
            style: TextStyle(
              color: Color(0xFFF8FAFC),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          
          // Stats Row
          Row(
            children: [
              _buildStatCard('HIGH PRICE', _formatCurrency(high), Icons.arrow_upward, const Color(0xFF10B981)),
              const SizedBox(width: 12),
              _buildStatCard('LOW PRICE', _formatCurrency(low), Icons.arrow_downward, const Color(0xFFEF4444)),
              const SizedBox(width: 12),
              _buildStatCard('AVERAGE PRICE', _formatCurrency(average), Icons.analytics, const Color(0xFF6366F1)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF334155).withOpacity(0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                Icon(icon, size: 14, color: color),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: Color(0xFFF8FAFC),
                fontSize: 15,
                fontWeight: FontWeight.bold,
                fontFamily: 'Courier',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  String _formatCurrency(double val) {
    if (val >= 1000) {
      return '\$${val.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}'
          .replaceAll('.00', '');
    }
    return '\$${val.toStringAsFixed(3)}';
  }
}
