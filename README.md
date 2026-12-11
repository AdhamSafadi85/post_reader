# Post Reader – Flutter API Lab

A Flutter app that reads posts from [JSONPlaceholder](https://jsonplaceholder.typicode.com) and creates a new post with a POST request.

## Features

- **GET /posts**: `ApiService.fetchPosts()` with a 10-second timeout and a status-code check
- **FutureBuilder** with 3 states: loading spinner, error with a Retry button, and the post list
- **Pull-to-refresh** with `RefreshIndicator`
- **POST /posts**: `ApiService.createPost()` sends JSON, expects `201`, and shows a SnackBar
- **Challenge: Ask AI**: asks Gemini a question. The API key is passed at run time and is not stored in the code.

## Run

```bash
flutter pub get
flutter run -d chrome
```

With the Ask AI screen:

```bash
flutter run -d chrome --dart-define=AI_API_KEY=your_key_here
```

## AI assistant usage

The AI assistant generated the PostListScreen with a FutureBuilder (loading, error with Retry, and list states), the createPost method with the FAB and SnackBar, and the Ask AI screen using Gemini with the key passed via --dart-define. I had to fix the default widget test that still checked the old counter screen, and when Gemini returned a 503 error under high load I added a retry with fallback models and a friendly error message.

## Screenshots

### 1. Loading spinner
![Loading spinner](screenshots/1_loading_spinner.png)

### 2. Post list
![Post list](screenshots/2_posts_list.png)

### 3. Created post (SnackBar)
![Created post #101](screenshots/3_created_post_snackbar.png)

### 4. Ask AI (challenge)
![Ask AI](screenshots/4_ask_ai.png)

### Bonus: error state with Retry
![Error with Retry](screenshots/bonus_error_retry.png)
