# EcoDrop Frontend (Flutter)

A beautiful Flutter mobile application for the EcoDrop smart e-waste recycling platform. This app
gamifies the recycling process through an eco-credits reward system, encouraging sustainable
practices by rewarding users for recycling electronic devices.

## 🌟 Features

### 🔐 Authentication System

- **Email-based login** with form validation
- **Auto-registration** for new users
- **Demo accounts** with different tier levels
- **Session persistence** across app restarts
- **Secure logout** with data cleanup

### ♻️ Recycling Features

- **Device Categories**: 6 different e-waste types with realistic credit values
- **Kiosk Simulation**: 3-second scanning process with progress indicators
- **Credit Calculation**: Tier-based multipliers for enhanced rewards
- **Transaction Processing**: Multi-stage backend simulation (Pending → Verified → Credited)
- **Receipt Generation**: 8-character alphanumeric codes for transparency

### 🏆 Gamification System

- **Achievement System**: 8 unlockable achievements with progress tracking
- **User Tiers**: Bronze → Silver → Gold → Platinum progression
- **Bonus Credits**: Reward multipliers based on user tier
- **Progress Visualization**: Real-time environmental impact tracking
- **Celebration Animations**: Confetti and notifications for achievements

### 🎁 Rewards Marketplace

- **8 Reward Categories**: From eco-friendly products to charitable donations
- **Credit Balance Validation**: Prevent over-spending
- **Redemption Confirmation**: Clear purchase flow
- **Success Notifications**: Feedback for completed redemptions

### 🎨 Modern UI/UX

- **Material Design 3**: Modern, clean interface
- **Dark/Light Theme**: Automatic and manual theme switching
- **Smooth Animations**: Using flutter_animate package
- **Responsive Design**: Works on all screen sizes
- **Eco-friendly Color Scheme**: Mint green primary with tier-specific accents

## 📱 Demo Accounts

Test different user experiences with these pre-configured accounts:

| **Tier** | **Email** | **Name** | **Credits** | **Multiplier** |
|----------|-----------|----------|-------------|----------------|
| 🥈 Silver | `ecowarrior@ecodrop.com` | Eco Warrior | 250 | 1.1x |
| 🥇 Gold | `greenchampion@ecodrop.com` | Green Champion | 500 | 1.25x |
| 💎 Platinum | `planetsaver@ecodrop.com` | Planet Saver | 1000 | 1.5x |
| 👨‍💼 Admin | `admin@ecodrop.com` | EcoDrop Admin | 2000 | 1.5x |

*Simply tap any demo account email in the login screen for quick access.*

## 🛠 Tech Stack

- **Framework**: Flutter 3.10+
- **Language**: Dart 3.0+
- **State Management**: StatefulWidget with proper lifecycle management
- **Local Storage**: SharedPreferences for data persistence
- **Animations**: flutter_animate for smooth transitions
- **Typography**: Google Fonts (Inter) instead of local font files for consistent rendering across
  all platforms
- **Icons**: Lucide Icons + Material Icons
- **UI Framework**: Material Design 3

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  shared_preferences: ^2.2.2    # Local data storage
  google_fonts: ^6.1.0         # Inter typography
  flutter_animate: ^4.3.0      # Smooth animations
  confetti: ^0.7.0             # Celebration effects
  lucide_icons: ^0.294.0       # Additional icons
  cupertino_icons: ^1.0.2      # iOS-style icons

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0        # Dart linting rules
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.10.0 or higher
- Dart SDK 3.0.0 or higher
- Android Studio / VS Code
- Android emulator or physical device

### Installation

1. **Navigate to the frontend directory**
   ```bash
   cd frontend
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   # Development mode
   flutter run
   
   # Release mode
   flutter run --release
   
   # Specific device
   flutter run -d <device-id>
   ```

4. **Build for production**
   ```bash
   # Android APK
   flutter build apk --release
   
   # Android App Bundle
   flutter build appbundle --release
   
   # iOS (requires macOS)
   flutter build ios --release
   
   # Web
   flutter build web
   ```

## 🏗 Project Structure

```
frontend/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── models/                   # Data models
│   │   ├── achievement_model.dart
│   │   ├── device_model.dart
│   │   └── user_model.dart
│   ├── screens/                  # UI screens
│   │   ├── splash_screen.dart
│   │   ├── login_screen.dart
│   │   ├── main_navigation.dart
│   │   ├── home_screen.dart
│   │   ├── rewards_screen.dart
│   │   ├── achievements_screen.dart
│   │   └── profile_screen.dart
│   ├── services/                 # Business logic
│   │   ├── credit_service.dart
│   │   ├── achievement_service.dart
│   │   ├── theme_service.dart
│   │   ├── transaction_service.dart
│   │   └── auto_refresh_service.dart
│   └── utils/                    # Utilities
│       └── app_theme.dart        # Theme configuration
├── android/                      # Android platform files
├── ios/                         # iOS platform files
├── web/                         # Web platform files
├── test/                        # Test files
├── pubspec.yaml                 # Dependencies
└── README.md                    # This file
```

## 💰 Credit System

### Device Types & Base Credits

- **Mobile Phone**: 100 credits
- **Laptop Part**: 80 credits
- **Battery**: 60 credits
- **Charger**: 40 credits
- **Headphones**: 30 credits
- **Other**: 20 credits

### User Tier Multipliers

- **Bronze Recycler**: 1.0x (no bonus)
- **Silver Eco-Warrior**: 1.1x (+10% bonus)
- **Gold Planet Saver**: 1.25x (+25% bonus)
- **Platinum Earth Guardian**: 1.5x (+50% bonus)

### Tier Progression

- **Bronze**: 0+ items recycled
- **Silver**: 5+ items recycled
- **Gold**: 15+ items recycled
- **Platinum**: 30+ items recycled

## 🏆 Achievement System

1. **First Steps** (10 credits) - Recycle your first device
2. **Eco Warrior** (25 credits) - Recycle 5 devices
3. **Planet Saver** (50 credits) - Recycle 10 devices
4. **Credit Collector** (20 credits) - Earn 100 EcoCredits
5. **Green Champion** (100 credits) - Earn 500 EcoCredits
6. **Streak Master** (75 credits) - Recycle for 7 consecutive days
7. **Earth Guardian** (40 credits) - Save 2kg of e-waste
8. **Recycling Legend** (150 credits) - Recycle 25 devices

## 🎁 Rewards Store

1. **5% Off Refurbished Charger** (10 credits)
2. **Free Phone Case** (25 credits)
3. **10% Off Refurbished Headphones** (30 credits)
4. **Plant a Tree** (15 credits)
5. **Eco-Friendly Power Bank** (50 credits)
6. **Refurbished Bluetooth Speaker** (75 credits)
7. **E-Waste Donation Certificate** (20 credits)
8. **15% Off Refurbished Laptop** (100 credits)

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test file
flutter test test/widget_test.dart

# Run tests in verbose mode
flutter test --verbose
```

## 🔧 Configuration

### Theme Customization

Edit `lib/utils/app_theme.dart` to customize:

- Color schemes for light/dark modes
- Typography settings
- Component themes
- User tier-specific colors

### Environment Configuration

The app uses local storage (SharedPreferences) for:

- User authentication state
- Credit balances
- Transaction history
- Achievement progress
- Theme preferences

## 📱 Platform Support

- ✅ **Android** (API 21+)
- ✅ **iOS** (iOS 11+)
- ✅ **Web** (Chrome, Firefox, Safari)
- ✅ **macOS** (macOS 10.14+)
- ✅ **Windows** (Windows 10+)
- ✅ **Linux** (Ubuntu 18.04+)

## 🚀 Deployment

### Android

```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release

# Install on connected device
flutter install
```

### iOS

```bash
# Build iOS app (requires macOS and Xcode)
flutter build ios --release

# Build for iOS Simulator
flutter build ios --debug --simulator
```

### Web

```bash
# Build for web
flutter build web

# Serve locally
flutter run -d chrome
```

## 🐛 Debugging

### Common Issues

1. **Dependencies not found**
   ```bash
   flutter clean
   flutter pub get
   ```

2. **Build failures**
   ```bash
   flutter doctor
   flutter clean
   flutter pub get
   flutter run
   ```

3. **Performance issues**
   ```bash
   # Run in profile mode
   flutter run --profile
   
   # Use performance overlay
   flutter run --debug --dart-define=SHOW_PERFORMANCE_OVERLAY=true
   ```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style

- Follow [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use `flutter format` before committing
- Run `flutter analyze` to check for issues
- Write tests for new features

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](../LICENSE) file for details.

## 🙋‍♂️ Support

For issues and questions:

- Create an issue on GitHub
- Check the Flutter documentation
- Review the [main project README](../README.md)

---

**EcoDrop Frontend** - Beautiful, gamified e-waste recycling experience 🌱📱