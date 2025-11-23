# GenderChat Backend API

Node.js + Express + MongoDB Atlas + Socket.IO

## Setup

1. Install dependencies:
```bash
   npm install
```

2. Create `.env` file:
```env
   PORT=3000
   MONGODB_URI=your_mongodb_atlas_uri
   JWT_SECRET=your_secret_key
   NODE_ENV=development
```

3. Run development server:
```bash
   npm run dev
```

## API Endpoints

### Auth
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login user
- `GET /api/auth/me` - Get current user (requires auth)

### Messages
- `GET /api/messages/:roomId` - Get messages for room (requires auth)
- `POST /api/messages` - Send message (requires auth)

## Socket.IO Events

### Client → Server
- `join-room` - Join a chat room
- `leave-room` - Leave a chat room
- `send-message` - Send a message

### Server → Client
- `new-message` - Receive new message
- `error` - Error notification

## Deployment

### Render.com
1. Connect GitHub repo
2. Set environment variables
3. Deploy!

### Railway
1. Connect repo
2. Add MongoDB Atlas URI
3. Deploy!