import 'package:flutter/material.dart';
import 'dart:math';

class LiquidBudgetWidget extends StatefulWidget {
  final double currentSpent;
  final double totalBudget;
  final double width;
  final double height;
  final bool showLabels;
  final VoidCallback? onTap;
  
  const LiquidBudgetWidget({
    super.key,
    required this.currentSpent,
    required this.totalBudget,
    this.width = 100,
    this.height = 200,
    this.showLabels = true,
    this.onTap,
  });
  
  @override
  State<LiquidBudgetWidget> createState() => _LiquidBudgetWidgetState();
}

class _LiquidBudgetWidgetState extends State<LiquidBudgetWidget> 
    with SingleTickerProviderStateMixin {
  
  late AnimationController _controller;
  late Animation<double> _liquidAnimation;
  double _previousFillPercentage = 0;
  double _targetFillPercentage = 0;
  
  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _liquidAnimation = Tween<double>(
      begin: _previousFillPercentage,
      end: _targetFillPercentage,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    
    _updateFillPercentage();
  }
  
  void _updateFillPercentage() {
    final percentage = widget.totalBudget > 0 
        ? (widget.currentSpent / widget.totalBudget).clamp(0.0, 1.0)
        : 0.0;
    
    setState(() {
      _previousFillPercentage = _targetFillPercentage;
      _targetFillPercentage = percentage;
    });
    
    _controller
      ..reset()
      ..forward();
  }
  
  @override
  void didUpdateWidget(LiquidBudgetWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (oldWidget.currentSpent != widget.currentSpent ||
        oldWidget.totalBudget != widget.totalBudget) {
      _updateFillPercentage();
    }
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  Color _getLiquidColor(double percentage) {
    if (percentage >= 1.0) {
      return Colors.red.shade700; // Exceeded
    } else if (percentage >= 0.8) {
      return Colors.orange.shade600; // Warning
    } else if (percentage >= 0.5) {
      return Colors.yellow.shade600; // Caution
    } else {
      return Colors.blue.shade500; // Safe
    }
  }
  
  Color _getWaveColor(double percentage) {
    final baseColor = _getLiquidColor(percentage);
    return baseColor.withOpacity(0.8);
  }
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300, width: 2),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.blue.shade50,
                    Colors.white,
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            
            // Liquid Fill
            AnimatedBuilder(
              animation: _liquidAnimation,
              builder: (context, child) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CustomPaint(
                    size: Size(widget.width, widget.height),
                    painter: _LiquidPainter(
                      fillPercentage: _liquidAnimation.value,
                      liquidColor: _getLiquidColor(_liquidAnimation.value),
                      waveColor: _getWaveColor(_liquidAnimation.value),
                    ),
                  ),
                );
              },
            ),
            
            // Glass effect overlay
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.2),
                    Colors.transparent,
                    Colors.black.withOpacity(0.05),
                  ],
                ),
              ),
            ),
            
            // Labels
            if (widget.showLabels) _buildLabels(),
            
            // Cap/top cover
            Container(
              height: 20,
              decoration: BoxDecoration(
                color: Colors.grey.shade800,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              child: Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade600,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildLabels() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top label - Budget
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Text(
              '₹${widget.totalBudget.toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          // Middle - Fill percentage
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    '${(_targetFillPercentage * 100).toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _getLiquidColor(_targetFillPercentage),
                    ),
                  ),
                  Text(
                    '₹${widget.currentSpent.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Bottom label - Remaining
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Text(
              '₹${(widget.totalBudget - widget.currentSpent).toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiquidPainter extends CustomPainter {
  final double fillPercentage;
  final Color liquidColor;
  final Color waveColor;
  final double _waveSpeed = 2.0;
  final double _waveHeight = 10.0;
  final double _waveFrequency = 0.02;
  
  _LiquidPainter({
    required this.fillPercentage,
    required this.liquidColor,
    required this.waveColor,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    final height = size.height;
    final width = size.width;
    
    // Calculate liquid height (from bottom)
    final liquidHeight = height * fillPercentage;
    final liquidTop = height - liquidHeight;
    
    if (liquidHeight <= 0) return;
    
    // Main liquid fill
    final liquidPaint = Paint()
      ..color = liquidColor
      ..style = PaintingStyle.fill;
    
    // Create liquid path with waves
    final path = Path();
    path.moveTo(0, height);
    path.lineTo(0, liquidTop + _waveHeight);
    
    // Add wave effect
    final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
    for (double x = 0; x <= width; x++) {
      final y = liquidTop + 
                sin((x * _waveFrequency) + (time * _waveSpeed)) * 
                _waveHeight * (1 - fillPercentage);
      path.lineTo(x, y);
    }
    
    path.lineTo(width, height);
    path.close();
    
    canvas.drawPath(path, liquidPaint);
    
    // Add wave highlights
    final wavePaint = Paint()
      ..color = waveColor
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.plus;
    
    final wavePath = Path();
    wavePath.moveTo(0, height);
    wavePath.lineTo(0, liquidTop + _waveHeight * 0.7);
    
    for (double x = 0; x <= width; x++) {
      final y = liquidTop + 
                sin((x * _waveFrequency * 1.5) + (time * _waveSpeed * 1.2) + 1) * 
                _waveHeight * 0.7 * (1 - fillPercentage);
      wavePath.lineTo(x, y);
    }
    
    wavePath.lineTo(width, height);
    wavePath.close();
    
    canvas.drawPath(wavePath, wavePaint);
    
    // Add bubbles
    final bubblePaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    final random = Random(DateTime.now().millisecond);
    final bubbleCount = (liquidHeight / 20).toInt();
    
    for (int i = 0; i < bubbleCount; i++) {
      final bubbleX = random.nextDouble() * width;
      final bubbleY = liquidTop + random.nextDouble() * liquidHeight;
      final bubbleRadius = 1 + random.nextDouble() * 3;
      
      canvas.drawCircle(
        Offset(bubbleX, bubbleY),
        bubbleRadius,
        bubblePaint,
      );
    }
  }
  
  @override
  bool shouldRepaint(_LiquidPainter oldDelegate) {
    return oldDelegate.fillPercentage != fillPercentage;
  }
}