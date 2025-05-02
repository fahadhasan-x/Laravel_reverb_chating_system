# Laravel Reverb Chat Application

A real-time chat application built with Laravel 11, Vue 3, Inertia.js, and Laravel Reverb for WebSocket communication.

## Features

- **Real-time Messaging**: Instant message delivery using Laravel Reverb WebSockets
- **User Authentication**: Complete authentication system with Laravel Breeze
- **Online/Offline Status**: See when users are online with presence channels
- **Read Receipts**: Know when your messages have been read
- **Typing Indicators**: See when someone is typing a message
- **Message Pagination**: Efficient loading of conversation history
- **Responsive UI**: Clean, modern interface with Tailwind CSS

## Tech Stack

- **Backend**: Laravel 11
- **Frontend**: Vue 3 + Inertia.js
- **WebSocket Server**: Laravel Reverb
- **CSS**: Tailwind CSS
- **Build Tool**: Vite
- **Database**: SQLite (default) / MySQL / PostgreSQL

## Requirements

- PHP >= 8.2
- Composer
- Node.js >= 18
- NPM or Yarn

## Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/fahadhasan-x/Laravel_reverb_chating_system.git
   cd Laravel_reverb_chating_system
   ```

2. **Install PHP dependencies**
   ```bash
   composer install
   ```

3. **Install NPM dependencies**
   ```bash
   npm install
   ```

4. **Environment setup**
   ```bash
   cp .env.example .env
   php artisan key:generate
   ```

5. **Configure database**
   
   Update `.env` with your database credentials or use SQLite:
   ```env
   DB_CONNECTION=sqlite
   ```

6. **Run migrations**
   ```bash
   php artisan migrate
   ```

7. **Configure Reverb**
   
   Update `.env` with Reverb settings:
   ```env
   BROADCAST_CONNECTION=reverb

   REVERB_APP_ID=your_app_id
   REVERB_APP_KEY=your_app_key
   REVERB_APP_SECRET=your_app_secret
   REVERB_HOST=localhost
   REVERB_PORT=8080
   REVERB_SCHEME=http

   VITE_REVERB_APP_KEY="${REVERB_APP_KEY}"
   VITE_REVERB_HOST="${REVERB_HOST}"
   VITE_REVERB_PORT="${REVERB_PORT}"
   VITE_REVERB_SCHEME="${REVERB_SCHEME}"
   ```

## Running the Application

You need to run three processes in separate terminals:

1. **Laravel Development Server**
   ```bash
   php artisan serve
   ```

2. **Vite Development Server**
   ```bash
   npm run dev
   ```

3. **Reverb WebSocket Server**
   ```bash
   php artisan reverb:start
   ```

The application will be available at `http://localhost:8000`

## Usage

1. Register two or more user accounts
2. Login with one account
3. Navigate to the Chat page
4. Select a contact to start messaging
5. Login with another account in a different browser to test real-time features

## Project Structure

```
app/
├── Events/
│   └── MessageSent.php          # Broadcast event for messages
├── Http/Controllers/
│   └── ChatController.php       # Chat functionality
├── Models/
│   ├── Message.php              # Message model
│   └── User.php                 # User model with relationships
resources/js/
├── Pages/Chat/
│   └── Index.vue                # Main chat component
├── echo.js                      # Laravel Echo configuration
└── bootstrap.js                 # Application bootstrap
routes/
├── channels.php                 # Broadcast channel authorization
└── web.php                      # Web routes
database/migrations/
└── *_create_messages_table.php  # Messages table migration
tests/Feature/
└── ChatTest.php                 # Chat feature tests
```

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/chat` | Chat page |
| GET | `/chat/messages/{receiver}` | Get conversation messages |
| POST | `/chat/messages` | Send a message |
| PATCH | `/chat/messages/{message}/read` | Mark message as read |
| PATCH | `/chat/messages/read/{sender}` | Mark conversation as read |
| GET | `/chat/unread` | Get unread message counts |

## Testing

Run the test suite:
```bash
php artisan test
```

Run specific chat tests:
```bash
php artisan test --filter=ChatTest
```

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is open-sourced software licensed under the [MIT license](https://opensource.org/licenses/MIT).

## Author

**Fahad Hasan**
- GitHub: [@fahadhasan-x](https://github.com/fahadhasan-x)
- Email: fahad.hasan.42931@gmail.com
