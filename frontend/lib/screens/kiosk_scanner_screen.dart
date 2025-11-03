import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/app_theme.dart';
import '../services/credit_service.dart';
import '../services/user_session.dart';
import '../models/device_model.dart';

class KioskScannerScreen extends StatefulWidget {
  const KioskScannerScreen({super.key});

  @override
  State<KioskScannerScreen> createState() => _KioskScannerScreenState();
}

class _KioskScannerScreenState extends State<KioskScannerScreen> {
  bool _isScanning = false;
  bool _isProcessing = false;
  bool _showResult = false;
  String _currentStep = 'ready';
  Map<String, dynamic>? _scannedDevice;
  String _kioskId = 'KIOSK_001';
  String _userId = '';

  // E-waste Credit Values Table
  final Map<String, Map<String, dynamic>> _deviceCatalog = {
    'smartphone': {
      'name': 'Smartphone',
      'credits': 80,
      'co2_saved': 4.2,
      'icon': Icons.smartphone,
      'description': 'Mobile phones, feature phones',
      'processing_time': 3,
    },
    'laptop': {
      'name': 'Laptop',
      'credits': 150,
      'co2_saved': 8.5,
      'icon': Icons.laptop,
      'description': 'Laptops, notebooks, netbooks',
      'processing_time': 4,
    },
    'tablet': {
      'name': 'Tablet',
      'credits': 100,
      'co2_saved': 5.8,
      'icon': Icons.tablet,
      'description': 'iPads, Android tablets',
      'processing_time': 3,
    },
    'charger': {
      'name': 'Charger/Cable',
      'credits': 25,
      'co2_saved': 1.2,
      'icon': Icons.cable,
      'description': 'Phone chargers, USB cables',
      'processing_time': 2,
    },
    'battery': {
      'name': 'Battery',
      'credits': 40,
      'co2_saved': 2.3,
      'icon': Icons.battery_full,
      'description': 'Lithium-ion, AA, AAA batteries',
      'processing_time': 2,
    },
    'headphones': {
      'name': 'Headphones',
      'credits': 35,
      'co2_saved': 1.8,
      'icon': Icons.headphones,
      'description': 'Wired/wireless headphones, earbuds',
      'processing_time': 2,
    },
    'monitor': {
      'name': 'Monitor/TV',
      'credits': 120,
      'co2_saved': 7.2,
      'icon': Icons.monitor,
      'description': 'Computer monitors, small TVs',
      'processing_time': 5,
    },
    'keyboard_mouse': {
      'name': 'Keyboard/Mouse',
      'credits': 20,
      'co2_saved': 1.0,
      'icon': Icons.keyboard,
      'description': 'Computer peripherals',
      'processing_time': 2,
    },
  };

  @override
  void initState() {
    super.initState();
    // Get user ID from session
    _userId = UserSession.userId ?? 'GUEST_USER';
  }

  void _startKioskSession() {
    setState(() {
      _currentStep = 'user_login';
    });

    // Simulate user authentication
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        _currentStep = 'ready_to_scan';
      });
    });
  }

  void _startScanning() {
    setState(() {
      _isScanning = true;
      _currentStep = 'scanning';
      _showResult = false;
    });

    // Simulate AI/sensor device detection
    Future.delayed(const Duration(seconds: 3), () {
      _simulateDeviceDetection();
    });
  }

  void _simulateDeviceDetection() {
    // Randomly select a device for demo
    final deviceTypes = _deviceCatalog.keys.toList();
    final randomType = deviceTypes[DateTime
        .now()
        .millisecond % deviceTypes.length];
    final deviceInfo = _deviceCatalog[randomType]!;

    setState(() {
      _isScanning = false;
      _currentStep = 'device_detected';
      _scannedDevice = {
        'type': randomType,
        'name': deviceInfo['name'],
        'credits': deviceInfo['credits'],
        'co2_saved': deviceInfo['co2_saved'],
        'icon': deviceInfo['icon'],
        'condition': _generateRandomCondition(),
        'weight': _generateRandomWeight(randomType),
        'processing_time': deviceInfo['processing_time'],
      };
    });

    // Show result after brief delay
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        _showResult = true;
      });
    });
  }

  String _generateRandomCondition() {
    final conditions = ['Excellent', 'Good', 'Fair', 'Poor'];
    return conditions[DateTime
        .now()
        .millisecond % conditions.length];
  }

  double _generateRandomWeight(String deviceType) {
    switch (deviceType) {
      case 'smartphone':
        return 0.15 + (DateTime
            .now()
            .millisecond % 100) / 1000;
      case 'laptop':
        return 2.0 + (DateTime
            .now()
            .millisecond % 500) / 1000;
      case 'tablet':
        return 0.5 + (DateTime
            .now()
            .millisecond % 300) / 1000;
      case 'monitor':
        return 5.0 + (DateTime
            .now()
            .millisecond % 2000) / 1000;
      default:
        return 0.1 + (DateTime
            .now()
            .millisecond % 200) / 1000;
    }
  }

  void _processRecycling() {
    if (_scannedDevice == null) return;

    setState(() {
      _isProcessing = true;
      _currentStep = 'processing';
    });

    // Simulate backend processing and credit distribution
    Future.delayed(Duration(seconds: _scannedDevice!['processing_time']), () {
      _completeTransaction();
    });
  }

  void _completeTransaction() async {
    if (_scannedDevice == null) return;

    // Add credits to user account
    final credits = _scannedDevice!['credits'] as int;
    await CreditService.addCredits(credits);

    // Create transaction record
    final item = RecycledItem(
      deviceName: _scannedDevice!['name'],
      credits: credits,
      wasWorking: _scannedDevice!['condition'] == 'Excellent' ||
          _scannedDevice!['condition'] == 'Good',
      timestamp: DateTime.now(),
      id: 'kiosk_${DateTime
          .now()
          .millisecondsSinceEpoch}',
    );
    await CreditService.addRecycledItem(item);

    setState(() {
      _isProcessing = false;
      _currentStep = 'completed';
    });

    // Show success notification
    if (mounted) {
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          AlertDialog(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AppColors.primaryGreen,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text('Transaction Complete!'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🎉 Congratulations!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreen,
                  ),
                ),
                const SizedBox(height: 12),
                _buildResultRow('Device:', _scannedDevice!['name']),
                _buildResultRow('Credits Earned:',
                    '+${_scannedDevice!['credits']} EcoCredits'),
                _buildResultRow(
                    'CO₂ Saved:', '${_scannedDevice!['co2_saved']} kg'),
                _buildResultRow('Weight:',
                    '${_scannedDevice!['weight'].toStringAsFixed(2)} kg'),
                _buildResultRow('Kiosk ID:', _kioskId),
            _buildResultRow('User ID:', _userId),
            _buildResultRow('Transaction ID:', 'TXN${DateTime
                    .now()
                    .millisecondsSinceEpoch}'),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightMint.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.eco, color: AppColors.primaryGreen),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Your total impact: ${CreditService
                              .getTotalCredits()} EcoCredits earned!',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _resetSession();
                },
                child: const Text('Recycle Another'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context); // Return to main app
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: AppColors.white,
                ),
                child: const Text('Return to App'),
              ),
            ],
          ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppColors.darkGrey),
            ),
          ),
        ],
      ),
    );
  }

  void _resetSession() {
    setState(() {
      _isScanning = false;
      _isProcessing = false;
      _showResult = false;
      _currentStep = 'ready_to_scan';
      _scannedDevice = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EcoDrop Kiosk'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: AppColors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primaryGreen.withOpacity(0.1),
              AppColors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Kiosk Header
                _buildKioskHeader().animate().slideY(delay: 100.ms),

                const SizedBox(height: 24),

                // Main Content
                Expanded(
                  child: _buildMainContent(),
                ),

                // Action Button
                _buildActionButton().animate().slideY(delay: 300.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKioskHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.recycling,
                  color: AppColors.primaryGreen,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Smart Recycling Kiosk',
                      style: Theme
                          .of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Kiosk ID: $_kioskId • Status: ${_getKioskStatus()}',
                      style: Theme
                          .of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(
                        color: AppColors.darkGrey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'ONLINE',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    switch (_currentStep) {
      case 'ready':
        return _buildWelcomeScreen();
      case 'user_login':
        return _buildUserLoginScreen();
      case 'ready_to_scan':
        return _buildReadyToScanScreen();
      case 'scanning':
        return _buildScanningScreen();
      case 'device_detected':
        return _buildDeviceDetectedScreen();
      case 'processing':
        return _buildProcessingScreen();
      case 'completed':
        return _buildCompletedScreen();
      default:
        return _buildWelcomeScreen();
    }
  }

  Widget _buildWelcomeScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.recycling,
          size: 120,
          color: AppColors.primaryGreen.withOpacity(0.7),
        ).animate().scale(delay: 200.ms),
        const SizedBox(height: 24),
        Text(
          'Welcome to EcoDrop',
          style: Theme
              .of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.darkText,
          ),
        ).animate().slideY(delay: 300.ms),
        const SizedBox(height: 12),
        Text(
          'Turn your e-waste into eco-credits!\nStart by logging in with your app.',
          textAlign: TextAlign.center,
          style: Theme
              .of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(
            color: AppColors.darkGrey,
            height: 1.5,
          ),
        ).animate().slideY(delay: 400.ms),
      ],
    );
  }

  Widget _buildUserLoginScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
        ).animate().scale(),
        const SizedBox(height: 24),
        Text(
          'Authenticating User...',
          style: Theme
              .of(context)
              .textTheme
              .titleLarge
              ?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Please wait while we verify your identity',
          style: Theme
              .of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(
            color: AppColors.darkGrey,
          ),
        ),
      ],
    );
  }

  Widget _buildReadyToScanScreen() {
    return Column(
      children: [
        // Device Types Grid
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: _deviceCatalog.length,
            itemBuilder: (context, index) {
              final deviceType = _deviceCatalog.keys.elementAt(index);
              final device = _deviceCatalog[deviceType]!;

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.lightGrey.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      device['icon'],
                      size: 32,
                      color: AppColors.primaryGreen,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      device['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${device['credits']} credits',
                      style: TextStyle(
                        color: AppColors.primaryGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ).animate().scale(delay: (index * 100).ms);
            },
          ),
        ),

        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.lightMint.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: AppColors.primaryGreen,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Place your e-waste in the kiosk slot and tap "Start Scanning"',
                  style: TextStyle(
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScanningScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            color: AppColors.primaryGreen.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.radar,
                size: 80,
                color: AppColors.primaryGreen,
              ).animate(onPlay: (controller) => controller.repeat()).rotate(
                  duration: 2.seconds),
              Positioned.fill(
                child: CircularProgressIndicator(
                  valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primaryGreen),
                  strokeWidth: 3,
                ).animate(onPlay: (controller) => controller.repeat()).rotate(
                    duration: 1.seconds),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Text(
          'Scanning Device...',
          style: Theme
              .of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'AI is analyzing your e-waste\nPlease wait...',
          textAlign: TextAlign.center,
          style: Theme
              .of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(
            color: AppColors.darkGrey,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        LinearProgressIndicator(
          valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.primaryGreen),
          backgroundColor: AppColors.lightGrey.withOpacity(0.3),
        ).animate(onPlay: (controller) => controller.repeat()).shimmer(
            duration: 1.seconds),
      ],
    );
  }

  Widget _buildDeviceDetectedScreen() {
    if (_scannedDevice == null) return const SizedBox();

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Device Icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _scannedDevice!['icon'],
                    size: 60,
                    color: AppColors.primaryGreen,
                  ),
                ).animate().scale(delay: 200.ms),

                const SizedBox(height: 24),

                // Device Info Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.primaryGreen,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Device Detected!',
                            style: Theme
                                .of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow('Device Type:', _scannedDevice!['name']),
                      _buildInfoRow('Condition:', _scannedDevice!['condition']),
                      _buildInfoRow('Weight:',
                          '${_scannedDevice!['weight'].toStringAsFixed(2)} kg'),
                      _buildInfoRow('Estimated Credits:',
                          '${_scannedDevice!['credits']} EcoCredits'),
                      _buildInfoRow('CO₂ Impact:',
                          '${_scannedDevice!['co2_saved']} kg saved'),

                      const SizedBox(height: 16),

                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.lightMint.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.eco,
                              color: AppColors.primaryGreen,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Ready for recycling! Tap "Process Recycling" to earn your credits.',
                                style: TextStyle(
                                  color: AppColors.primaryGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().slideY(delay: 300.ms),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.darkGrey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.primaryGreen.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.autorenew,
            size: 60,
            color: AppColors.primaryGreen,
          ).animate(onPlay: (controller) => controller.repeat()).rotate(
              duration: 2.seconds),
        ),
        const SizedBox(height: 32),
        Text(
          'Processing Transaction...',
          style: Theme
              .of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Verifying device • Calculating credits\nUpdating your account...',
          textAlign: TextAlign.center,
          style: Theme
              .of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(
            color: AppColors.darkGrey,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        LinearProgressIndicator(
          valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.primaryGreen),
          backgroundColor: AppColors.lightGrey.withOpacity(0.3),
        ).animate(onPlay: (controller) => controller.repeat()).shimmer(
            duration: 1.seconds),
      ],
    );
  }

  Widget _buildCompletedScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.primaryGreen.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle,
            size: 80,
            color: AppColors.primaryGreen,
          ),
        ).animate().scale(delay: 200.ms),
        const SizedBox(height: 24),
        Text(
          'Transaction Complete!',
          style: Theme
              .of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.primaryGreen,
          ),
        ).animate().slideY(delay: 300.ms),
        const SizedBox(height: 12),
        Text(
          'Credits have been added to your account.\nThank you for recycling with EcoDrop!',
          textAlign: TextAlign.center,
          style: Theme
              .of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(
            color: AppColors.darkGrey,
            height: 1.5,
          ),
        ).animate().slideY(delay: 400.ms),
      ],
    );
  }

  Widget _buildActionButton() {
    String buttonText;
    VoidCallback? onPressed;
    Color backgroundColor = AppColors.primaryGreen;

    switch (_currentStep) {
      case 'ready':
        buttonText = 'Start Kiosk Session';
        onPressed = _startKioskSession;
        break;
      case 'ready_to_scan':
        buttonText = _isScanning ? 'Scanning...' : 'Start Scanning';
        onPressed = _isScanning ? null : _startScanning;
        break;
      case 'device_detected':
        buttonText = 'Process Recycling';
        onPressed = _processRecycling;
        break;
      case 'processing':
        buttonText = 'Processing...';
        onPressed = null;
        break;
      case 'completed':
        buttonText = 'Recycle Another Device';
        onPressed = _resetSession;
        break;
      default:
        buttonText = 'Loading...';
        onPressed = null;
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isScanning || _isProcessing) ...[
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Text(
              buttonText,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getKioskStatus() {
    switch (_currentStep) {
      case 'ready':
        return 'Ready';
      case 'user_login':
        return 'Authenticating';
      case 'ready_to_scan':
        return 'Waiting for Device';
      case 'scanning':
        return 'Scanning';
      case 'device_detected':
        return 'Device Detected';
      case 'processing':
        return 'Processing';
      case 'completed':
        return 'Transaction Complete';
      default:
        return 'Ready';
    }
  }
}