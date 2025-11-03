# EcoDrop - Smart E-waste Recycling Platform

EcoDrop is a comprehensive smart e-waste recycling platform that gamifies the recycling process
through an eco-credits reward system. The platform encourages sustainable practices by rewarding
users for recycling electronic devices and provides a marketplace for redeeming earned credits.

## Features

### Frontend (Flutter)

- **User Authentication** - Secure login/registration system
- **Device Scanning** - Easy device identification and recycling
- **Eco-Credits System** - Earn credits for recycling activities
- **Achievement System** - Unlock achievements and track progress
- **Rewards Marketplace** - Redeem credits for various rewards
- **User Tiers** - Bronze, Silver, Gold, Platinum progression
- **Dark/Light Theme** - Modern UI with theme switching
- **Real-time Updates** - Live credit and achievement updates
- **About Section** - Developer credits and information

### Backend (Node.js/Express)

- **RESTful API** - Comprehensive API for all frontend operations
- **JWT Authentication** - Secure token-based authentication
- **MongoDB Integration** - Robust data storage and management
- **Rate Limiting** - API protection and security
- **Comprehensive Logging** - Request/error tracking
- **Admin Dashboard** - Administrative functions and statistics
- **Real-time Processing** - Transaction processing and credit calculation

## Project Structure

```
ecodrop-smart-e-waste/
├── frontend/                 # Flutter mobile application
│   ├── lib/
│   │   ├── main.dart        # App entry point
│   │   ├── models/          # Data models
│   │   ├── screens/         # UI screens
│   │   ├── services/        # Business logic services
│   │   └── utils/           # Utilities and themes
│   ├── pubspec.yaml         # Flutter dependencies
│   └── README.md            # Frontend documentation
│
├── backend/                 # Node.js/Express API server
│   ├── src/
│   │   ├── server.js        # Server entry point
│   │   ├── models/          # Database models
│   │   ├── routes/          # API routes
│   │   ├── middleware/      # Custom middleware
│   │   └── utils/           # Utilities and helpers
│   ├── package.json         # Node.js dependencies
│   └── README.md            # Backend documentation
│
├── android/                 # Android-specific Flutter files
├── ios/                     # iOS-specific Flutter files
├── web/                     # Web-specific Flutter files
└── README.md               # This file
```

## Getting Started

### Prerequisites

- **Frontend**: Flutter SDK 3.10+, Dart 3.0+
- **Backend**: Node.js 18+, npm 8+, MongoDB 5.0+

### Frontend Setup (Flutter)

1. **Navigate to frontend directory**
   ```bash
   cd frontend
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Backend Setup (Node.js)

1. **Navigate to backend directory**
   ```bash
   cd backend
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Set up environment variables**
   ```bash
   cp .env.example .env
   # Edit .env with your configuration
   ```

4. **Start the server**
   ```bash
   # Development mode
   npm run dev
   
   # Production mode
   npm start
   ```

## Configuration

### Frontend Configuration

- **Theme Settings**: Configure in `frontend/lib/utils/app_theme.dart`
- **API Endpoints**: Configure base URL for backend communication
- **Dependencies**: Managed in `frontend/pubspec.yaml`

### Backend Configuration

- **Environment Variables**: Configure in `backend/.env`
- **Database**: MongoDB connection string
- **JWT Secrets**: Authentication token configuration
- **Rate Limiting**: API protection settings

## Demo Accounts

The app includes demo accounts for testing different user tiers:

- **Silver Tier**: `ecowarrior@ecodrop.com` (250 credits)
- **Gold Tier**: `greenchampion@ecodrop.com` (500 credits)
- **Platinum Tier**: `planetsaver@ecodrop.com` (1000 credits)
- **Admin**: `admin@ecodrop.com` (2000 credits)

## Core Features

### User Tiers & Benefits

- **Bronze** (0+ items): 1.0x credit multiplier
- **Silver** (5+ items): 1.1x credit multiplier
- **Gold** (15+ items): 1.25x credit multiplier
- **Platinum** (30+ items): 1.5x credit multiplier

### Supported E-waste Devices

- Mobile Phones & Tablets (100 credits)
- Laptop Parts & Components (80 credits)
- Batteries (60 credits)
- Chargers & Cables (40 credits)
- Headphones & Audio (30 credits)
- Other Electronics (20 credits)

### Achievement System

- **First Steps**: Recycle your first device
- **Eco Warrior**: Recycle 5 devices
- **Planet Saver**: Recycle 10 devices
- **Credit Collector**: Earn 100 EcoCredits
- **Green Champion**: Earn 500 EcoCredits
- **Streak Master**: Recycle for 7 consecutive days
- **Earth Guardian**: Save 2kg of e-waste
- **Recycling Legend**: Recycle 25 devices

## API Endpoints

### Authentication

- `POST /api/v1/auth/register` - User registration
- `POST /api/v1/auth/login` - User login
- `GET /api/v1/auth/me` - Get current user

### Transactions

- `POST /api/v1/transactions` - Create recycling transaction
- `GET /api/v1/transactions` - Get user transactions
- `GET /api/v1/transactions/stats` - Get transaction statistics

### Achievements

- `GET /api/v1/achievements` - Get all achievements
- `POST /api/v1/achievements/update-progress` - Update progress

### Rewards

- `GET /api/v1/rewards` - Get available rewards
- `POST /api/v1/rewards/:id/redeem` - Redeem reward

## Testing

### Frontend Testing

```bash
cd frontend
flutter test
```

### Backend Testing

```bash
cd backend
npm test
```

## Deployment

### Frontend Deployment
```bash
cd frontend

# Build for Android
flutter build apk --release

# Build for iOS
flutter build ios --release

# Build for Web
flutter build web
```

### Backend Deployment
```bash
cd backend

# Using PM2
npm install -g pm2
pm2 start src/server.js --name ecodrop-api

# Using Docker
docker build -t ecodrop-backend .
docker run -p 3000:3000 ecodrop-backend
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For support and questions:

- Create an issue on GitHub
- Check the documentation in respective folders
- Review the API documentation

## Environmental Impact

EcoDrop helps reduce electronic waste by:

- **Proper Recycling**: Ensuring devices are processed correctly
- **Material Recovery**: Extracting valuable materials for reuse
- **Carbon Footprint Reduction**: Preventing improper disposal
- **Education**: Raising awareness about e-waste impact
- **Incentivization**: Rewarding sustainable behavior

---