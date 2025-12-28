import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';
import 'memory_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedMemoryTab = 0;
  
  int years = 2;
  int months = 3;
  int days = 24;

  bool _showFortuneWheel = false;
  bool _isSpinning = false;
  double _wheelAngle = 0.0;
  final List<String> _wheelNames = ['Ариана', 'Амина', 'Ариана', 'Амина', 'Ариана', 'Амина'];
  String _resultText = 'Кто сегодня опоздает?';
  String _lastResult = '';

  final TextEditingController _textController = TextEditingController();

  final List<String> memoryImages = [
    'assets/images/img1.jpg',
    'assets/images/img2.jpg',
    'assets/images/img3.jpg',
  ];
  
  final List<Map<String, dynamic>> memories = [
    {
      'title': 'Ханбоки день',
      'location': 'Колледж, Астана',
      'category': 'new',
      'date': '15/05/2023',
    },
    {
      'title': 'Поход в горы',
      'location': 'Медеу, Алматы',
      'category': 'old',
      'date': '22/08/2022',
    },
    {
      'title': 'Ночевка у Арианы',
      'location': 'Дом Арианы, Астана',
      'category': 'old',
      'date': '10/03/2023',
    },
  ];

  static const double sidePadding = 20.0;

  @override
  void initState() {
    super.initState();
    _scheduleMidnightUpdate();
    _textController.text = _resultText;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _scheduleMidnightUpdate() {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final durationUntilMidnight = midnight.difference(now);
    
    Future.delayed(durationUntilMidnight, () {
      if (mounted) {
        setState(() {
          days++;
          if (days >= 30) {
            days = 0;
            months++;
            if (months >= 12) {
              months = 0;
              years++;
            }
          }
        });
        _scheduleMidnightUpdate();
      }
    });
  }

  Future<void> _spinWheel() async {
    if (_isSpinning) return;
    
    setState(() {
      _isSpinning = true;
      _lastResult = '';
    });

    final random = Random();
    final double targetAngle = 360 * 5 + (random.nextDouble() * 360);
    const double spinDuration = 3.0;
    
    final controller = AnimationController(
      duration: Duration(milliseconds: (spinDuration * 1000).toInt()),
      vsync: ScaffoldMessenger.of(context),
    );
    
    final curvedAnimation = CurvedAnimation(
      parent: controller,
      curve: Curves.decelerate,
    );
    
    final animation = Tween<double>(
      begin: _wheelAngle,
      end: _wheelAngle + targetAngle,
    ).animate(curvedAnimation);
    
    animation.addListener(() {
      setState(() {
        _wheelAngle = animation.value % 360;
      });
    });
    
    controller.forward();
    
    await Future.delayed(Duration(milliseconds: (spinDuration * 1000).toInt()));
    
    final double finalAngle = _wheelAngle;
    final int segmentCount = _wheelNames.length;
    final double segmentAngle = 360 / segmentCount;
    int winningSegment = (segmentCount - ((finalAngle % 360) ~/ segmentAngle)) % segmentCount;
    
    setState(() {
      _isSpinning = false;
      _lastResult = _wheelNames[winningSegment];
    });
  }

  void _saveText() {
    setState(() {
      _resultText = _textController.text;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Текст сохранен!'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _toggleFortuneWheel() {
    setState(() {
      _showFortuneWheel = !_showFortuneWheel;
      if (!_showFortuneWheel) {
        _lastResult = '';
        _textController.text = _resultText;
      }
    });
  }

  List<Map<String, dynamic>> _getFilteredMemories() {
    if (_selectedMemoryTab == 0) {
      return memories;
    } else if (_selectedMemoryTab == 1) {
      return memories.where((memory) => memory['category'] == 'new').toList();
    } else {
      return memories.where((memory) => memory['category'] == 'old').toList();
    }
  }

  Widget _buildFortuneWheelModal() {
    return Positioned(
      top: kToolbarHeight + MediaQuery.of(context).padding.top,
      right: 20,
      child: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 340,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ФОРТУНА',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Montserrat',
                      color: Colors.black,
                      letterSpacing: 1.2,
                    ),
                  ),
                  IconButton(
                    onPressed: _toggleFortuneWheel,
                    icon: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.close, size: 18, color: Colors.grey),
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200, width: 1),
                ),
                child: TextField(
                  controller: _textController,
                  decoration: const InputDecoration(
                    hintText: 'Введите вопрос...',
                    border: InputBorder.none,
                    hintStyle: TextStyle(
                      color: Colors.grey,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Montserrat',
                    color: Colors.black,
                  ),
                  maxLines: 1,
                  onSubmitted: (value) {
                    _saveText();
                  },
                ),
              ),
              
              const SizedBox(height: 24),
              
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.grey.shade300,
                            Colors.white,
                            Colors.grey.shade200,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 20,
                            spreadRadius: 0,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                    ),
                    
                    Transform.rotate(
                      angle: _wheelAngle * (pi / 180),
                      child: Container(
                        width: 240,
                        height: 240,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: SweepGradient(
                            center: Alignment.center,
                            colors: [
                              const Color(0xFFFF6B9D),
                              const Color(0xFFFF8FB4),
                              const Color(0xFFE080BA),
                              const Color(0xFFD46FAF),
                              const Color(0xFFFF6B9D),
                            ],
                            stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 15,
                              spreadRadius: 1,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: CustomPaint(
                          painter: WheelPainter(_wheelNames),
                        ),
                      ),
                    ),
                    
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFFF6B9D),
                                Color(0xFFE080BA),
                              ],
                            ),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.star,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    
                    Positioned(
                      top: 5,
                      child: Column(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE080BA),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.arrow_drop_down,
                                size: 24,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Container(
                            width: 0,
                            height: 20,
                            decoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(
                                  color: const Color(0xFFE080BA),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    if (!_isSpinning)
                      Positioned(
                        top: 20,
                        right: 20,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              Center(
                child: Container(
                  width: 180,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFFFF6B9D),
                        const Color(0xFFE080BA),
                        const Color(0xFFD46FAF),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFE080BA).withOpacity(0.4),
                        blurRadius: 15,
                        spreadRadius: 2,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                    child: InkWell(
                      onTap: _isSpinning ? null : _spinWheel,
                      borderRadius: BorderRadius.circular(30),
                      child: Center(
                        child: _isSpinning
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  color: Colors.white,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.autorenew,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'КРУТИТЬ',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'Montserrat',
                                      color: Colors.white,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  color: _lastResult.isEmpty ? Colors.grey.shade50 : const Color(0xFFE080BA).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _lastResult.isEmpty ? Colors.grey.shade200 : const Color(0xFFE080BA).withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      _lastResult.isEmpty ? _resultText : 'РЕЗУЛЬТАТ',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Montserrat',
                        color: _lastResult.isEmpty ? Colors.grey : const Color(0xFFE080BA),
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (_lastResult.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        _lastResult,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Montserrat',
                          color: Color(0xFFE080BA),
                          letterSpacing: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                pinned: false,
                floating: false,
                snap: false,
                expandedHeight: 0,
                title: Padding(
                  padding: const EdgeInsets.only(left: sidePadding),
                  child: const Text(
                    'AriAmi',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Montserrat',
                      color: Colors.black,
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: sidePadding),
                    child: GestureDetector(
                      onTap: _toggleFortuneWheel,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _showFortuneWheel ? const Color(0xFFE080BA).withOpacity(0.1) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Image.asset(
                            'assets/icons/leading.png',
                            width: 24,
                            height: 24,
                            color: _showFortuneWheel ? const Color(0xFFE080BA) : Colors.black,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                _showFortuneWheel ? Icons.close : Icons.menu,
                                color: _showFortuneWheel ? const Color(0xFFE080BA) : Colors.black,
                                size: 24,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SliverList(
                delegate: SliverChildListDelegate([
                  Padding(
                    padding: const EdgeInsets.only(
                      left: sidePadding,
                      right: sidePadding,
                      top: 24,
                      bottom: 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ДРУЖИМ',
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Montserrat',
                            color: Colors.black,
                            height: 1.0,
                          ),
                        ),
                        
                        const SizedBox(height: 4),
                        
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'УЖЕ',
                              style: TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Montserrat',
                                color: const Color(0xFFE080BA),
                                height: 1.0,
                              ),
                            ),
                            
                            const SizedBox(width: 12),
                            
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE080BA).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE080BA).withOpacity(0.3),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildTimePart(years, 'г'),
                                    
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 6),
                                      child: Text(
                                        '|',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: 'Montserrat',
                                          color: const Color(0xFFE080BA).withOpacity(0.7),
                                        ),
                                      ),
                                    ),
                                    
                                    _buildTimePart(months, 'м'),
                                    
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 6),
                                      child: Text(
                                        '|',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: 'Montserrat',
                                          color: const Color(0xFFE080BA).withOpacity(0.7),
                                        ),
                                      ),
                                    ),
                                    
                                    _buildTimePart(days, 'д'),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: sidePadding),
                    child: Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            const Color.fromARGB(255, 0, 0, 0).withOpacity(0.3),
                            const Color.fromARGB(255, 0, 0, 0).withOpacity(0.3),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.1, 0.9, 1.0],
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 18),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: sidePadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Общие воспоминания',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Montserrat',
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        Row(
                          children: [
                            _buildMemoryTab('Все', 0),
                            const SizedBox(width: 4),
                            _buildMemoryTab('Новые', 1),
                            const SizedBox(width: 4),
                            _buildMemoryTab('Старые', 2),
                          ],
                        ),
                        const SizedBox(height: 20),
                        
                        SizedBox(
                          height: 405,
                          child: _buildFilteredMemoriesList(),
                        ),
                      ],
                    ),
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.only(
                      left: sidePadding,
                      right: sidePadding,
                      top: 40,
                      bottom: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Где находится',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Montserrat',
                                color: Colors.black,
                                height: 1.0,
                              ),
                            ),
                            
                            const SizedBox(height: 4),
                            
                            Text(
                              'Ариана?',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Montserrat',
                                color: const Color(0xFFE080BA),
                                height: 1.0,
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 3),
                        
                        Text(
                          'Данные получены по API',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Montserrat',
                            color: Colors.black.withOpacity(0.5),
                          ),
                        ),
                        
                        const SizedBox(height: 14),
                        
                        Container(
                          height: 200,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                                spreadRadius: -2,
                              ),
                            ],
                            image: const DecorationImage(
                              image: NetworkImage(
                                'https://static-maps.yandex.ru/1.x/?ll=71.4704,51.1605&z=12&l=map&size=600,200&pt=71.4704,51.1605,pm2rdm'
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                bottom: 12,
                                left: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.location_on,
                                        size: 16,
                                        color: const Color(0xFFE080BA),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Астана, Казахстан',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'Montserrat',
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'Яндекс Карты',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: 'Montserrat',
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Text(
                                  'Zoom: 11.0',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Montserrat',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.only(
                      left: sidePadding,
                      right: sidePadding,
                      top: 10,
                      bottom: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          'Общая информация',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Montserrat',
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 10),
                        
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 15,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Colors.grey.shade300,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        decoration: BoxDecoration(
                                          border: Border(
                                            right: BorderSide(
                                              color: Colors.grey.shade300,
                                              width: 1,
                                            ),
                                          ),
                                        ),
                                        child: const Text(
                                          'ЦЕЛЬ',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            fontFamily: 'Montserrat',
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                    ),
                                    
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        decoration: BoxDecoration(
                                          border: Border(
                                            right: BorderSide(
                                              color: Colors.grey.shade300,
                                              width: 1,
                                            ),
                                          ),
                                        ),
                                        child: const Text(
                                          'СОБЫТИЯ',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            fontFamily: 'Montserrat',
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                    ),
                                    
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        child: const Text(
                                          'ПЛАНЫ',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            fontFamily: 'Montserrat',
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          right: BorderSide(
                                            color: Colors.grey.shade300,
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                      child: const Text(
                                        'стать богатыми',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w400,
                                          fontFamily: 'Montserrat',
                                          color: Color(0xFF718096),
                                        ),
                                      ),
                                    ),
                                  ),
                                  
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          right: BorderSide(
                                            color: Colors.grey.shade300,
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                      child: const Text(
                                        'уник',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w400,
                                          fontFamily: 'Montserrat',
                                          color: Color(0xFF718096),
                                        ),
                                      ),
                                    ),
                                  ),
                                  
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      child: const Text(
                                        'поступить в уник',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w400,
                                          fontFamily: 'Montserrat',
                                          color: Color(0xFF718096),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 0),
                ]),
              ),
            ],
          ),
          
          if (_showFortuneWheel)
            GestureDetector(
              onTap: _toggleFortuneWheel,
              child: Container(
                color: Colors.black.withOpacity(0.4),
              ),
            ),
          
          if (_showFortuneWheel) _buildFortuneWheelModal(),
        ],
      ),
    );
  }

  Widget _buildFilteredMemoriesList() {
    final filteredMemories = _getFilteredMemories();
    
    if (filteredMemories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_library,
              size: 50,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              'Нет воспоминаний',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                fontFamily: 'Montserrat',
                color: Colors.grey.shade600,
            ),
            ),
          ],
        ),
      );
    }
    
    return ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (int i = 0; i < filteredMemories.length; i++)
          Padding(
            padding: EdgeInsets.only(right: i == filteredMemories.length - 1 ? 0 : 16),
            child: _buildMemoryPhotoCard(filteredMemories[i], i),
          ),
        
        Container(
          width: 120,
          height: 405,
          margin: const EdgeInsets.only(left: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Перейдите во вкладку "Воспоминания" через нижнюю навигацию'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white,
                      Colors.grey.shade50,
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFE080BA).withOpacity(0.1),
                      ),
                      child: Center(
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFE080BA),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Посмотреть все',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Montserrat',
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMemoryPhotoCard(Map<String, dynamic> memory, int index) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MemoryDetailScreen(
              memory: memory,
              imagePath: memoryImages[index],
              index: index,
            ),
          ),
        );
      },
      child: Container(
        width: 270,
        height: 405,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
              spreadRadius: -2,
            ),
          ],
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                memoryImages[index],
                width: 270,
                height: 405,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 270,
                    height: 405,
                    color: Colors.grey.shade200,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.photo,
                            size: 50,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'img${index + 1}.jpg',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontFamily: 'Montserrat',
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            
            Positioned(
              bottom: 16,
              left: (270 - 224) / 2,
              child: Container(
                width: 224,
                height: 75,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0x661D1D1D),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      memory['title']!,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Montserrat',
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: 4),
                    
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            memory['location']!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontFamily: 'Montserrat',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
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

  Widget _buildTimePart(int value, String unit) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w500,
            fontFamily: 'Montserrat',
            color: const Color(0xFFE080BA),
          ),
        ),
        const SizedBox(width: 2),
        Text(
          unit,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            fontFamily: 'Montserrat',
            color: const Color(0xFFE080BA),
          ),
        ),
      ],
    );
  }

  Widget _buildMemoryTab(String text, int index) {
    bool isSelected = _selectedMemoryTab == index;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedMemoryTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: isSelected ? Colors.transparent : const Color(0xFFE2E8F0),
            width: 1.5,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ] : null,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF718096),
            fontWeight: FontWeight.w600,
            fontSize: 14,
            fontFamily: 'Montserrat',
          ),
        ),
      ),
    );
  }
}

class WheelPainter extends CustomPainter {
  final List<String> names;
  
  WheelPainter(this.names);
  
  @override
  void paint(Canvas canvas, Size size) {
    final double centerX = size.width / 2;
    final double centerY = size.height / 2;
    final double radius = size.width / 2;
    final int segmentCount = names.length;
    final double segmentAngle = 2 * pi / segmentCount;
    
    final outerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    canvas.drawCircle(Offset(centerX, centerY), radius, outerPaint);
    
    for (int i = 0; i < segmentCount; i++) {
      final double startAngle = i * segmentAngle;
      final double endAngle = (i + 1) * segmentAngle;
      
      final List<Color> segmentColors = [
        const Color(0xFFFF8FB4),
        const Color(0xFFE080BA),
        const Color(0xFFD46FAF),
        const Color(0xFFFF6B9D),
        const Color(0xFFFF8FB4),
        const Color(0xFFE080BA),
      ];
      
      final paint = Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 0.8,
          colors: [
            segmentColors[i % segmentColors.length],
            segmentColors[i % segmentColors.length].withOpacity(0.7),
          ],
        ).createShader(Rect.fromCircle(center: Offset(centerX, centerY), radius: radius))
        ..style = PaintingStyle.fill;
      
      final path = Path()
        ..moveTo(centerX, centerY)
        ..arcTo(
          Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
          startAngle,
          segmentAngle,
          false,
        )
        ..close();
      
      canvas.drawPath(path, paint);
      
      final linePaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      
      final lineX = centerX + radius * cos(startAngle);
      final lineY = centerY + radius * sin(startAngle);
      
      canvas.drawLine(
        Offset(centerX, centerY),
        Offset(lineX, lineY),
        linePaint,
      );
      
      final shadowPaint = Paint()
        ..color = Colors.black.withOpacity(0.1)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      
      final shadowPath = Path()
        ..moveTo(centerX, centerY)
        ..arcTo(
          Rect.fromCircle(center: Offset(centerX, centerY), radius: radius - 1),
          startAngle,
          segmentAngle,
          false,
        )
        ..close();
      
      canvas.drawPath(shadowPath, shadowPaint);
      
      final textAngle = startAngle + segmentAngle / 2;
      final textX = centerX + (radius * 0.7) * cos(textAngle);
      final textY = centerY + (radius * 0.7) * sin(textAngle);
      
      final textPainter = TextPainter(
        text: TextSpan(
          text: names[i],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
            fontFamily: 'Montserrat',
            shadows: [
              Shadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(1, 1),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      
      canvas.save();
      canvas.translate(textX, textY);
      canvas.rotate(textAngle + pi / 2);
      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );
      canvas.restore();
    }
    
    final innerBorderPaint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    
    canvas.drawCircle(Offset(centerX, centerY), radius * 0.85, innerBorderPaint);
    
    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    for (int i = 0; i < segmentCount * 2; i++) {
      final double dotAngle = (i * pi) / segmentCount;
      final double dotRadius = radius * 0.92;
      final double dotX = centerX + dotRadius * cos(dotAngle);
      final double dotY = centerY + dotRadius * sin(dotAngle);
      
      canvas.drawCircle(Offset(dotX, dotY), 2, dotPaint);
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}