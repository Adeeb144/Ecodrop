# EcoDrop Backend API

A Node.js/Express backend API for the EcoDrop smart e-waste recycling platform with eco-credits
reward system.

## 🚀 Features

- **User Authentication** - JWT-based auth with refresh tokens
- **E-waste Transaction Processing** - Handle device recycling transactions
- **Credit System** - Manage eco-credits and rewards
- **Achievement System** - Track user progress and unlock achievements
- **Rewards Marketplace** - Redeem credits for various rewards
- **Device Management** - Support for various e-waste device types
- **User Tiers** - Bronze, Silver, Gold, Platinum tier system
- **Admin Dashboard** - Administrative functions and statistics
- **Rate Limiting** - API protection and security
- **Comprehensive Logging** - Request/error tracking

## 🛠 Tech Stack

- **Runtime**: Node.js 18+
- **Framework**: Express.js
- **Database**: MongoDB with Mongoose ODM
- **Authentication**: JWT (JSON Web Tokens)
- **Validation**: Express-validator
- **Security**: Helmet, CORS, Rate Limiting
- **Logging**: Custom logger utility
- **File Upload**: Multer
- **Environment**: dotenv

## 📋 Prerequisites

- Node.js 18.0 or higher
- npm 8.0 or higher
- MongoDB 5.0 or higher

## 🔧 Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd ecodrop-smart-e-waste/backend
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Set up environment variables**
   ```bash
   cp .env.example .env
   ```

   Edit `.env` with your configuration:
   ```env
   NODE_ENV=development
   PORT=3000
   MONGODB_URI=mongodb://localhost:27017/ecodrop
   JWT_SECRET=your-super-secret-jwt-key-here
   JWT_REFRESH_SECRET=your-refresh-token-secret-here
   ```

4. **Start MongoDB**
   ```bash
   # Using MongoDB service
   sudo systemctl start mongod
   
   # Or using Docker
   docker run -d -p 27017:27017 --name mongodb mongo:5.0
   ```

5. **Run the application**
   ```bash
   # Development mode
   npm run dev
   
   # Production mode
   npm start
   ```

## 🗃 Database Setup

The application will automatically connect to MongoDB. For production deployment:

1. **Database Migration** (if needed)
   ```bash
   npm run migrate
   ```

2. **Seed Data** (optional)
   ```bash
   npm run seed
   ```

## 📚 API Documentation

### Base URL

```
http://localhost:3000/api/v1
```

### Authentication Endpoints

| Method | Endpoint | Description | Access |
|--------|----------|-------------|---------|
| POST | `/auth/register` | Register new user | Public |
| POST | `/auth/login` | User login | Public |
| POST | `/auth/logout` | User logout | Private |
| POST | `/auth/refresh` | Refresh access token | Public |
| GET | `/auth/me` | Get current user | Private |
| POST | `/auth/change-password` | Change password | Private |

### User Endpoints

| Method | Endpoint | Description | Access |
|--------|----------|-------------|---------|
| GET | `/users/profile` | Get user profile | Private |
| PUT | `/users/profile` | Update user profile | Private |
| GET | `/users/leaderboard` | Get user leaderboard | Public |
| GET | `/users/stats` | Get user statistics | Admin |
| DELETE | `/users/account` | Deactivate account | Private |

### Transaction Endpoints

| Method | Endpoint | Description | Access |
|--------|----------|-------------|---------|
| POST | `/transactions` | Create new transaction | Private |
| GET | `/transactions` | Get user transactions | Private |
| GET | `/transactions/:id` | Get specific transaction | Private |
| GET | `/transactions/stats` | Get transaction stats | Private |

### Device Endpoints

| Method | Endpoint | Description | Access |
|--------|----------|-------------|---------|
| GET | `/devices` | Get all device types | Public |
| GET | `/devices/:id` | Get device details | Public |
| GET | `/devices/categories` | Get device categories | Public |
| POST | `/devices/estimate` | Get credit estimate | Public |

### Achievement Endpoints

| Method | Endpoint | Description | Access |
|--------|----------|-------------|---------|
| GET | `/achievements` | Get all achievements | Private |
| GET | `/achievements/unlocked` | Get unlocked achievements | Private |
| POST | `/achievements/update-progress` | Update user progress | Private |
| GET | `/achievements/leaderboard` | Get achievements leaderboard | Public |

### Reward Endpoints

| Method | Endpoint | Description | Access |
|--------|----------|-------------|---------|
| GET | `/rewards` | Get all rewards | Private |
| GET | `/rewards/:id` | Get reward details | Private |
| POST | `/rewards/:id/redeem` | Redeem a reward | Private |
| GET | `/rewards/redemptions` | Get redemption history | Private |
| GET | `/rewards/categories` | Get reward categories | Public |

## 🔐 Authentication

The API uses JWT (JSON Web Tokens) for authentication. Include the token in the Authorization
header:

```http
Authorization: Bearer <your-jwt-token>
```

### Token Lifecycle

- **Access Token**: Valid for 7 days (configurable)
- **Refresh Token**: Valid for 30 days (configurable)
- **Auto-refresh**: Use refresh token to get new access token

## 🛡 Security Features

- **Rate Limiting**: 100 requests per 15 minutes per IP
- **CORS Protection**: Configurable allowed origins
- **Helmet**: Security headers
- **Input Validation**: Request validation using express-validator
- **Password Hashing**: bcrypt with configurable rounds
- **JWT Security**: Separate secrets for access and refresh tokens

## 📊 Logging

The application includes comprehensive logging:

- **Console Output**: Colored logs for development
- **File Logging**: Production logs saved to `logs/ecodrop.log`
- **Log Levels**: error, warn, info, debug
- **Log Categories**: HTTP requests, API access, auth events, DB operations

## 🚦 Health Check

Check if the API is running:

```http
GET /health
```

Response:

```json
{
  "status": "OK",
  "timestamp": "2024-01-01T00:00:00.000Z",
  "uptime": 123.456,
  "environment": "development",
  "version": "1.0.0"
}
```

## 🧪 Testing

```bash
# Run tests
npm test

# Run tests with coverage
npm run test:coverage
```

## 🚀 Deployment

### Environment Setup

1. Set `NODE_ENV=production`
2. Configure production MongoDB URI
3. Set secure JWT secrets
4. Configure CORS origins
5. Set up proper logging

### Process Management

```bash
# Using PM2
npm install -g pm2
pm2 start src/server.js --name ecodrop-api

# Using Docker
docker build -t ecodrop-backend .
docker run -p 3000:3000 ecodrop-backend
```

## 📈 Monitoring

- **Health Endpoint**: `/health` for monitoring tools
- **Logs**: Structured logging for analysis
- **Performance**: Request timing and response codes
- **Errors**: Comprehensive error tracking

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙋‍♂️ Support

For support and questions:

- Create an issue on GitHub
- Check the documentation
- Review the API endpoints

---

**EcoDrop Backend API** - Powering sustainable e-waste recycling through technology 🌱