# ChatRoom Documentation Generator
$outputPath = (Resolve-Path ".\docs").Path + "\documentation.docx"

$word = New-Object -ComObject Word.Application
$word.Visible = $false
$doc  = $word.Documents.Add()
$doc.PageSetup.TopMargin    = $word.InchesToPoints(1)
$doc.PageSetup.BottomMargin = $word.InchesToPoints(1)
$doc.PageSetup.LeftMargin   = $word.InchesToPoints(1.2)
$doc.PageSetup.RightMargin  = $word.InchesToPoints(1.2)

$cDark    = 1908773   # #1e293b
$cWhite   = 16777215
$cLightBg = 15921906  # #f3f4f6
$cAmber   = 16756802  # amber border

function Add-Para($text, $bold = $false, $size = 0, $spaceBefore = 0, $spaceAfter = 6) {
    $sel = $word.Selection
    $sel.Style = $doc.Styles("Normal")
    if ($bold)       { $sel.Font.Bold = $true }
    if ($size -gt 0) { $sel.Font.Size = $size }
    $sel.ParagraphFormat.SpaceBefore = $spaceBefore
    $sel.ParagraphFormat.SpaceAfter  = $spaceAfter
    $sel.TypeText($text)
    $sel.TypeParagraph()
    $sel.Font.Bold = $false
    $sel.Font.Size = 11
}

function Add-Heading($text, $level = 1) {
    $sel = $word.Selection
    $sel.Style = $doc.Styles("Heading $level")
    $sel.ParagraphFormat.SpaceBefore = if ($level -eq 1) { 20 } else { 12 }
    $sel.ParagraphFormat.SpaceAfter  = 6
    $sel.TypeText($text)
    $sel.TypeParagraph()
}

function Add-Code($text) {
    $sel = $word.Selection
    $sel.Style = $doc.Styles("Normal")
    $sel.Font.Name  = "Consolas"
    $sel.Font.Size  = 9
    $sel.Shading.BackgroundPatternColor = $cLightBg
    $sel.ParagraphFormat.SpaceBefore = 2
    $sel.ParagraphFormat.SpaceAfter  = 2
    $sel.ParagraphFormat.LeftIndent  = $word.InchesToPoints(0.2)
    $sel.ParagraphFormat.RightIndent = $word.InchesToPoints(0.2)
    foreach ($line in $text -split "`n") {
        $sel.TypeText($line)
        $sel.TypeParagraph()
    }
    $sel.ParagraphFormat.LeftIndent  = 0
    $sel.ParagraphFormat.RightIndent = 0
    $sel.Font.Name  = "Calibri"
    $sel.Font.Size  = 11
    $sel.Shading.BackgroundPatternColor = $cWhite
    $sel.ParagraphFormat.SpaceBefore = 0
    $sel.ParagraphFormat.SpaceAfter  = 6
}

function Add-Table($headers, $rows) {
    $sel   = $word.Selection
    $range = $sel.Range
    $tbl   = $doc.Tables.Add($range, ($rows.Count + 1), $headers.Count)
    $tbl.Style = "Table Grid"
    $tbl.Borders.Enable = $true
    for ($c = 0; $c -lt $headers.Count; $c++) {
        $cell = $tbl.Cell(1, $c + 1)
        $cell.Range.Text = $headers[$c]
        $cell.Range.Bold = $true
        $cell.Range.Font.Color = $cWhite
        $cell.Shading.BackgroundPatternColor = $cDark
    }
    for ($r = 0; $r -lt $rows.Count; $r++) {
        $bg = if (($r % 2) -eq 0) { $cWhite } else { $cLightBg }
        for ($c = 0; $c -lt $rows[$r].Count; $c++) {
            $cell = $tbl.Cell($r + 2, $c + 1)
            $cell.Range.Text = $rows[$r][$c]
            $cell.Shading.BackgroundPatternColor = $bg
        }
    }
    $tbl.Rows.AllowBreakAcrossPages = $false
    $word.Selection.SetRange($tbl.Range.End, $tbl.Range.End)
    $word.Selection.TypeParagraph()
}

function Add-VideoBox($label) {
    $sel = $word.Selection
    $sel.Style = $doc.Styles("Normal")
    $sel.Font.Bold  = $true
    $sel.Font.Size  = 12
    $sel.ParagraphFormat.Alignment   = 1
    $sel.ParagraphFormat.SpaceBefore = 16
    $sel.ParagraphFormat.SpaceAfter  = 16
    $sel.Shading.BackgroundPatternColor = 16775155
    $brd = $sel.Borders(1); $brd.LineStyle = 1; $brd.LineWidth = 24; $brd.Color = $cAmber
    $brd = $sel.Borders(2); $brd.LineStyle = 1; $brd.LineWidth = 24; $brd.Color = $cAmber
    $brd = $sel.Borders(3); $brd.LineStyle = 1; $brd.LineWidth = 24; $brd.Color = $cAmber
    $brd = $sel.Borders(4); $brd.LineStyle = 1; $brd.LineWidth = 24; $brd.Color = $cAmber
    $sel.TypeText($label)
    $sel.TypeParagraph()
    for ($i = 1; $i -le 4; $i++) { $sel.Borders($i).LineStyle = 0 }
    $sel.ParagraphFormat.Alignment   = 0
    $sel.ParagraphFormat.SpaceBefore = 0
    $sel.ParagraphFormat.SpaceAfter  = 6
    $sel.Font.Bold = $false
    $sel.Font.Size = 11
    $sel.Shading.BackgroundPatternColor = $cWhite
}

# ================================================================
# COVER PAGE
# ================================================================
$sel = $word.Selection
$sel.ParagraphFormat.Alignment   = 1
$sel.ParagraphFormat.SpaceBefore = 80
$sel.Font.Name  = "Calibri"
$sel.Font.Bold  = $true
$sel.Font.Size  = 32
$sel.Font.Color = $cDark
$sel.TypeText("ChatRoom Application")
$sel.TypeParagraph()

$sel.Font.Bold  = $false
$sel.Font.Size  = 13
$sel.Font.Color = 6710886
$sel.ParagraphFormat.SpaceBefore = 10
$sel.TypeText("Real-time Chat with WebSocket Presence Channels")
$sel.TypeParagraph()

$sel.ParagraphFormat.SpaceBefore = 30
$sel.Font.Size  = 11
$sel.TypeText("Laravel 13  |  Vue 3  |  Laravel Reverb  |  JWT Auth  |  Docker  |  GitHub Actions")
$sel.TypeParagraph()

$sel.ParagraphFormat.SpaceBefore = 60
$sel.Font.Size  = 10
$sel.TypeText("Author  : Juan Cesar Andrianto")
$sel.TypeParagraph()
$sel.TypeText("Date    : June 2026")
$sel.TypeParagraph()
$sel.TypeText("Version : 1.0.0")
$sel.TypeParagraph()

$sel.ParagraphFormat.Alignment   = 0
$sel.ParagraphFormat.SpaceBefore = 0
$sel.Font.Color = $cDark
$sel.InsertBreak(7)

# ================================================================
# 1. PROJECT OVERVIEW
# ================================================================
Add-Heading "1. Project Overview and Architecture" 1
Add-Para "ChatRoom is a real-time multi-room chat application that allows users to register, log in, create or join rooms, and exchange messages delivered instantly to all participants without page refresh. Presence channels track who is currently online in each room."

Add-Heading "1.1 Technology Stack" 2
Add-Table @("Layer","Technology","Purpose") @(
    @("Frontend","Vue 3 + Vue Router + Pinia","SPA and state management"),
    @("Frontend Build","Vite 8","HMR in dev, optimised bundle in production"),
    @("Backend","Laravel 13 (PHP 8.3)","REST API, business logic, event broadcasting"),
    @("Authentication","JWT (php-open-source-saver/jwt-auth)","Stateless token stored in localStorage"),
    @("WebSocket Server","Laravel Reverb","First-party WebSocket server for real-time events"),
    @("Database","SQLite (dev) / MySQL (prod)","Persistent storage for users, rooms, messages"),
    @("Containerisation","Docker multi-stage","Reproducible production environment"),
    @("CI/CD","GitHub Actions","Automated testing and deployment")
)

Add-Heading "1.2 Architecture Flow" 2
Add-Para "The frontend (Vue 3 SPA) communicates with the backend via two channels:"
Add-Para "  1. HTTP / REST API - for sending messages, loading rooms, and authentication."
Add-Para "  2. WebSocket (Reverb) - for receiving real-time events and tracking online presence."
Add-Para "When a user sends a message, the Laravel API saves it and fires a MessageSent broadcast event. Reverb distributes this event to all clients subscribed to presence-chat.{roomId}."

Add-Heading "1.3 Repository Structure" 2
Add-Code @'
chatroom/
  app/
    Events/MessageSent.php          Broadcast event (PresenceChannel)
    Http/Controllers/Api/           REST controllers (Auth, Room, Message)
    Models/                         Eloquent models (User, Room, Message)
    Repositories/                   Repository pattern
  resources/js/
    api/                            Axios API wrappers
    pages/                          Vue pages (Login, Register, Rooms, Chat)
    stores/auth.ts                  Pinia auth store (JWT)
    echo.ts                         Laravel Echo + Reverb + JWT authorizer
    router/index.ts                 Vue Router
  routes/
    api.php                         REST routes + broadcasting auth
    channels.php                    Presence channel authorisation
    web.php                         SPA catch-all
  docker/                           Nginx, Supervisor, entrypoint configs
  .github/workflows/                CI (ci.yml) and CD (cd.yml) pipelines
  Dockerfile                        Multi-stage production build
'@

# ================================================================
# 2. INSTALLATION
# ================================================================
Add-Heading "2. Installation and Setup Guide" 1

Add-Heading "2.1 Prerequisites" 2
Add-Table @("Software","Minimum Version","Notes") @(
    @("PHP","8.3","Extensions: pdo_sqlite, mbstring, bcmath, zip, pcntl"),
    @("Composer","2.x","PHP dependency manager"),
    @("Node.js","22 LTS","For Vite build and npm"),
    @("SQLite","3.x","Default development database"),
    @("Git","any","")
)

Add-Heading "2.2 Local Setup" 2
Add-Para "Step 1 - Clone and install dependencies:"
Add-Code @'
git clone https://github.com/<username>/chatroom.git
cd chatroom
composer install
npm install
'@

Add-Para "Step 2 - Configure environment:"
Add-Code @'
cp .env.example .env
php artisan key:generate
'@

Add-Para "Step 3 - Run database migrations:"
Add-Code "php artisan migrate"

Add-Para "Step 4 - Start all services (API server + Vite + queue worker):"
Add-Code "composer run dev"

Add-Para "Step 5 - Start Reverb WebSocket server in a separate terminal:"
Add-Code "php artisan reverb:start"

Add-Para "The application is now accessible at http://localhost:8000."

# ================================================================
# 3. ENVIRONMENT CONFIGURATION
# ================================================================
Add-Heading "3. Environment Configuration" 1
Add-Para "All configuration is done via the .env file (copied from .env.example). Never commit this file to version control."

Add-Heading "3.1 Application Variables" 2
Add-Table @("Variable","Example Value","Description") @(
    @("APP_KEY","base64:abc123...","Encryption key - generated by php artisan key:generate"),
    @("APP_ENV","production","local or production"),
    @("APP_DEBUG","false","Must be false in production"),
    @("APP_URL","https://chat.example.com","Full public URL of the application")
)

Add-Heading "3.2 Database Variables" 2
Add-Table @("Variable","Example","Description") @(
    @("DB_CONNECTION","sqlite","sqlite (dev) or mysql (prod)"),
    @("DB_DATABASE","database/database.sqlite","SQLite file path or MySQL database name"),
    @("DB_HOST","127.0.0.1","MySQL host - only required for MySQL"),
    @("DB_PORT","3306","MySQL port"),
    @("DB_USERNAME","root","MySQL username"),
    @("DB_PASSWORD","secret","MySQL password")
)

Add-Heading "3.3 Reverb (WebSocket) Variables" 2
Add-Table @("Variable","Example","Description") @(
    @("REVERB_APP_ID","chatroom","Application identifier"),
    @("REVERB_APP_KEY","my-app-key","Public key used by the Echo frontend client"),
    @("REVERB_APP_SECRET","my-app-secret","Secret key - keep private"),
    @("REVERB_HOST","0.0.0.0","Bind address of the Reverb server"),
    @("REVERB_PORT","8080","WebSocket port"),
    @("REVERB_SCHEME","http","http or https")
)

Add-Heading "3.4 Frontend (Vite) Variables" 2
Add-Table @("Variable","Description") @(
    @("VITE_REVERB_APP_KEY","Must match REVERB_APP_KEY - injected into Vue bundle at build time"),
    @("VITE_REVERB_HOST","Hostname the browser uses to connect to Reverb"),
    @("VITE_REVERB_PORT","Port the browser connects to (e.g. 8080)"),
    @("VITE_REVERB_SCHEME","http or https")
)

# ================================================================
# 4. DATABASE MIGRATIONS
# ================================================================
Add-Heading "4. Database Migration Instructions" 1

Add-Heading "4.1 Running Migrations" 2
Add-Code @'
# First time setup
php artisan migrate

# Reset and re-run (development only - drops all data)
php artisan migrate:fresh

# Production - never drops tables
php artisan migrate --force

# Rollback last batch
php artisan migrate:rollback
'@

Add-Heading "4.2 Migration Files" 2
Add-Table @("File","Tables Created") @(
    @("0001_01_01_000000_create_users_table.php","users, password_reset_tokens, sessions"),
    @("0001_01_01_000001_create_cache_table.php","cache, cache_locks"),
    @("0001_01_01_000002_create_jobs_table.php","jobs, job_batches, failed_jobs"),
    @("2026_06_17_000001_create_rooms_table.php","rooms"),
    @("2026_06_17_000002_create_messages_table.php","messages")
)

Add-Para "In the test environment (phpunit.xml), DB_DATABASE is set to :memory: (SQLite in-memory). Each test run starts with a clean state automatically."

# ================================================================
# 5. BROADCASTING / WEBSOCKET SETUP
# ================================================================
Add-Heading "5. Broadcasting and WebSocket Setup" 1

Add-Heading "5.1 Overview" 2
Add-Para "The application uses Laravel Reverb as the WebSocket server and Laravel Echo (with pusher-js driver) on the frontend. Messages are broadcast over Presence Channels, which also track who is currently online in each room."

Add-Heading "5.2 Message Flow" 2
Add-Table @("Step","What Happens") @(
    @("1","User sends a message via POST /api/messages"),
    @("2","MessageController::store() saves the message to the database"),
    @("3","broadcast(new MessageSent(`$message)) fires the broadcast event"),
    @("4","Reverb distributes the event to all clients on presence-chat.{roomId}"),
    @("5","Vue frontend's Echo listener appends the new message to the chat list")
)

Add-Heading "5.3 Channel Authorisation" 2
Add-Para "Presence channels require authentication. The frontend sends the JWT token to /api/broadcasting/auth which is protected by the auth:api middleware."
Add-Code @'
// routes/channels.php
Broadcast::channel('chat.{roomId}', function ($user) {
    return ['id' => $user->id, 'name' => $user->name];
});

// routes/api.php
Route::middleware('auth:api')->group(function () {
    Route::post('/broadcasting/auth', function (Request $request) {
        Auth::shouldUse('api');
        return Broadcast::auth($request);
    });
});
'@

Add-Heading "5.4 Frontend Echo Configuration" 2
Add-Code @'
// resources/js/echo.ts
const echo = new Echo({
    broadcaster: 'reverb',
    key: import.meta.env.VITE_REVERB_APP_KEY,
    wsHost: import.meta.env.VITE_REVERB_HOST,
    wsPort: Number(import.meta.env.VITE_REVERB_PORT ?? 8080),
    forceTLS: (import.meta.env.VITE_REVERB_SCHEME ?? 'http') === 'https',
    enabledTransports: ['ws', 'wss'],
    authorizer: (channel) => ({
        authorize: (socketId, callback) => {
            axios.post('/api/broadcasting/auth',
                { socket_id: socketId, channel_name: channel.name },
                { headers: { Authorization: `Bearer ${localStorage.getItem('token')}` } }
            ).then(r => callback(null, r.data))
             .catch(e => callback(e, null));
        },
    }),
});
'@

Add-Heading "5.5 Presence Channel and Typing Indicator" 2
Add-Code @'
// Chat.vue
echo.join(`chat.${roomId}`)
    .here((users) => { onlineUsers.value = users; })
    .joining((user) => { onlineUsers.value.push(user); })
    .leaving((user) => {
        onlineUsers.value = onlineUsers.value.filter(u => u.id !== user.id);
        delete typingUsers.value[user.id];
    })
    .listen('.message.sent', (data) => {
        if (data.user?.id === auth.user?.id) return;
        messages.value.push(data);
    })
    .listenForWhisper('typing', (data) => {
        typingUsers.value[data.id] = data.name;
        clearTimeout(typingTimers[data.id]);
        typingTimers[data.id] = setTimeout(() => {
            delete typingUsers.value[data.id];
        }, 3000);
    });

// Send typing whisper (throttled to once per second)
function onTyping() {
    const now = Date.now();
    if (now - lastWhisperAt < 1000) return;
    lastWhisperAt = now;
    presenceChannel?.whisper('typing', { id: auth.user?.id, name: auth.user?.name });
}
'@

Add-Heading "5.6 Production Setup (Docker + Supervisor)" 2
Add-Code @'
[program:reverb]
command=php /var/www/html/artisan reverb:start --host=0.0.0.0 --port=8080
autostart=true
autorestart=true
'@

# ================================================================
# 6. API DOCUMENTATION
# ================================================================
Add-Heading "6. API Documentation" 1
Add-Para "Base URL: http://localhost:8000/api"
Add-Para "Protected endpoints require header:  Authorization: Bearer <jwt_token>"

Add-Heading "6.1 POST /auth/register  (public)" 2
Add-Table @("Field","Type","Validation") @(
    @("name","string","Required, max 255 characters"),
    @("email","string","Required, valid email, unique"),
    @("password","string","Required, min 6 characters"),
    @("password_confirmation","string","Required, must match password")
)
Add-Code @'
// Request body
{
  "name": "Juan",
  "email": "juan@example.com",
  "password": "secret123",
  "password_confirmation": "secret123"
}

// Response 201 Created
{
  "user": { "id": 1, "name": "Juan", "email": "juan@example.com", ... },
  "token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9..."
}
'@

Add-Heading "6.2 POST /auth/login  (public)" 2
Add-Code @'
// Request body
{ "email": "juan@example.com", "password": "secret123" }

// Response 200 OK
{ "user": { ... }, "token": "eyJ0eXAi..." }

// Response 422 - wrong credentials
{ "message": "The given data was invalid.", "errors": { "email": [...] } }
'@

Add-Heading "6.3 POST /auth/logout  (auth required)" 2
Add-Code @'
// Response 200 OK
{ "message": "Logged out successfully" }
'@

Add-Heading "6.4 GET /auth/me  (auth required)" 2
Add-Code @'
// Response 200 OK
{
  "id": 1,
  "name": "Juan",
  "email": "juan@example.com",
  "created_at": "2026-06-17T10:00:00Z",
  "updated_at": "2026-06-17T10:00:00Z"
}
'@

Add-Heading "6.5 GET /rooms  (auth required)" 2
Add-Code @'
// Response 200 OK
[
  {
    "id": 1, "name": "General", "description": "Main chat room",
    "created_by": 1,
    "creator": { "id": 1, "name": "Juan", ... },
    "created_at": "2026-06-17T10:00:00Z"
  }
]
'@

Add-Heading "6.6 POST /rooms  (auth required)" 2
Add-Table @("Field","Type","Validation") @(
    @("name","string","Required, max 100 characters"),
    @("description","string","Optional, max 255 characters")
)
Add-Code @'
// Request body
{ "name": "Tech Talk", "description": "Discussing tech stuff" }

// Response 201 Created
{ "id": 2, "name": "Tech Talk", "description": "Discussing tech stuff",
  "created_by": 1, "creator": { ... } }
'@

Add-Heading "6.7 GET /rooms/{id}/messages  (auth required)" 2
Add-Code @'
// Response 200 OK
[
  {
    "id": 1, "room_id": 1, "user_id": 1,
    "content": "Hello everyone!",
    "user": { "id": 1, "name": "Juan" },
    "created_at": "2026-06-17T10:05:00Z"
  }
]
'@

Add-Heading "6.8 POST /messages  (auth required)" 2
Add-Table @("Field","Type","Validation") @(
    @("room_id","integer","Required, must exist in rooms table"),
    @("content","string","Required, max 2000 characters")
)
Add-Code @'
// Request body
{ "room_id": 1, "content": "Hey there!" }

// Response 201 Created
{ "id": 5, "room_id": 1, "user_id": 1, "content": "Hey there!",
  "user": { ... }, "created_at": "2026-06-17T11:42:00Z" }

// Broadcast event payload sent to presence-chat.1 as .message.sent:
{ "id": 5, "room_id": 1, "content": "Hey there!",
  "created_at": "2026-06-17T11:42:00Z",
  "user": { "id": 1, "name": "Juan" } }
'@

Add-Heading "6.9 Error Responses" 2
Add-Table @("HTTP Code","Meaning") @(
    @("401 Unauthorized","Missing or invalid JWT token"),
    @("403 Forbidden","Channel auth failed or access denied"),
    @("404 Not Found","Resource does not exist"),
    @("422 Unprocessable Entity","Validation failed - response includes errors object"),
    @("500 Internal Server Error","Unexpected server error")
)

# ================================================================
# 7. DATABASE SCHEMA
# ================================================================
Add-Heading "7. Database Schema" 1

Add-Heading "7.1 Table: users" 2
Add-Table @("Column","Type","Constraint") @(
    @("id","BIGINT UNSIGNED","PRIMARY KEY, AUTO INCREMENT"),
    @("name","VARCHAR(255)","NOT NULL"),
    @("email","VARCHAR(255)","NOT NULL, UNIQUE"),
    @("email_verified_at","TIMESTAMP","NULLABLE"),
    @("password","VARCHAR(255)","NOT NULL - bcrypt hashed"),
    @("remember_token","VARCHAR(100)","NULLABLE"),
    @("created_at","TIMESTAMP","NULLABLE"),
    @("updated_at","TIMESTAMP","NULLABLE")
)

Add-Heading "7.2 Table: rooms" 2
Add-Table @("Column","Type","Constraint") @(
    @("id","BIGINT UNSIGNED","PRIMARY KEY, AUTO INCREMENT"),
    @("name","VARCHAR(255)","NOT NULL"),
    @("description","VARCHAR(255)","NULLABLE"),
    @("created_by","BIGINT UNSIGNED","FK to users.id, CASCADE DELETE"),
    @("created_at","TIMESTAMP","NULLABLE"),
    @("updated_at","TIMESTAMP","NULLABLE")
)

Add-Heading "7.3 Table: messages" 2
Add-Table @("Column","Type","Constraint") @(
    @("id","BIGINT UNSIGNED","PRIMARY KEY, AUTO INCREMENT"),
    @("room_id","BIGINT UNSIGNED","FK to rooms.id, CASCADE DELETE"),
    @("user_id","BIGINT UNSIGNED","FK to users.id, CASCADE DELETE"),
    @("content","TEXT","NOT NULL"),
    @("created_at","TIMESTAMP","NULLABLE"),
    @("updated_at","TIMESTAMP","NULLABLE")
)

Add-Heading "7.4 Relationships" 2
Add-Table @("Relationship","Type","Cascade Behaviour") @(
    @("Room to User (creator)","Many-to-One","Deleting a user deletes their rooms"),
    @("Message to Room","Many-to-One","Deleting a room deletes all its messages"),
    @("Message to User","Many-to-One","Deleting a user deletes their messages")
)

# ================================================================
# 8. REALTIME FEATURE TESTING
# ================================================================
Add-Heading "8. Realtime Feature Testing" 1

Add-Heading "8.1 Demo Video" 2
Add-Para "The following video demonstrates real-time messaging, online presence, and typing indicators:"

Add-VideoBox "[ INSERT REAL-TIME DEMO VIDEO HERE ]"

Add-Para "The demo shows: two users in the same room, instant message delivery, typing indicator ('Juan is typing...'), and the live online user counter in the header."

Add-Heading "8.2 Manual Testing Procedure" 2
Add-Para "Open the application in two separate browser windows and log in with two different accounts."
Add-Table @("#","Action","Expected Result") @(
    @("1","Both users open the same room","Header shows '2 online' with both avatars"),
    @("2","User A sends a message","Appears right (You) for A; appears left for B instantly without refresh"),
    @("3","User A starts typing","User B sees '... Juan is typing...' above the input"),
    @("4","User B closes the tab","Counter drops to '1 online'; avatar disappears"),
    @("5","Send while Reverb is stopped","Message saved (API ok) but not delivered in real time until Reverb restarts")
)

Add-Heading "8.3 Automated Tests" 2
Add-Code @'
# Run all tests (SQLite in-memory, no Reverb needed)
php artisan test

# Verbose output
php artisan test --verbose
'@
Add-Para "Tests use BROADCAST_CONNECTION=null (set in phpunit.xml) so no running Reverb instance is required."

Add-Heading "8.4 CI Pipeline (GitHub Actions)" 2
Add-Table @("Job","Checks Performed") @(
    @("backend","Pint code style -> PHPStan level 7 -> PHPUnit tests"),
    @("frontend","ESLint -> Prettier format -> vue-tsc type check -> Vite build")
)

# ================================================================
# 9. ASSUMPTIONS & FUTURE IMPROVEMENTS
# ================================================================
Add-Heading "9. Assumptions and Future Improvements" 1

Add-Heading "9.1 Assumptions" 2
Add-Table @("Area","Assumption") @(
    @("Authentication","JWT tokens stored in localStorage. Acceptable for internal tools; HttpOnly cookies are safer for public apps."),
    @("Authorisation","All authenticated users can create rooms and message any room. No membership concept - all rooms are public to logged-in users."),
    @("Message History","All messages load at once on mount. Sufficient for a prototype; large rooms need pagination."),
    @("Database","SQLite for development simplicity. Production should use MySQL or PostgreSQL."),
    @("Media","Only plain text messages. No file or image attachments."),
    @("Password Policy","Min 6 chars in dev. Production applies Laravel's strong password rule (12+ chars, mixed case, numbers, symbols).")
)

Add-Heading "9.2 Future Improvements" 2
Add-Table @("Feature","Description","Priority") @(
    @("Message Pagination","Infinite scroll upward for large rooms","High"),
    @("Private Rooms","Password-protected or invite-link rooms","Medium"),
    @("Message Reactions","Emoji reactions via presence whispers","Medium"),
    @("Read Receipts","Track which messages each user has read","Medium"),
    @("File Attachments","Image/file upload via Laravel filesystem (S3)","Medium"),
    @("Push Notifications","Browser push when tab is not focused","Low"),
    @("Full-text Search","Search across message history in a room","Low"),
    @("Admin Panel","Room management and user moderation","Low"),
    @("HttpOnly Cookie Auth","Migrate from localStorage JWT for XSS resistance","Security")
)

# ================================================================
# SAVE
# ================================================================
$doc.SaveAs([ref]$outputPath, [ref]16)
$doc.Close()
$word.Quit()
Write-Host "Done: $outputPath"
