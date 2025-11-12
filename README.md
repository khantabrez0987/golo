# Viral Content Generator 🚀

A Flutter mobile app that generates viral memes, reels, and tweet ideas based on trending topics and your niche. Automatically post or schedule your AI-generated content to Twitter/X, Instagram, and TikTok.

## Features ✨

### 🤖 AI-Powered Content Generation
- **Real AI Integration**: Supports OpenAI GPT-4 and Anthropic Claude APIs
- **Intelligent Content Creation**: Generates viral content ideas for tweets, reels, and memes
- **Niche-Based Content**: Tailored content for 10+ niches (Fitness, Crypto, Tech, Business, Entertainment, Lifestyle, Food, Travel, Fashion, Gaming)
- **Multiple Content Types**: Generate tweets, reels, or meme ideas
- **Batch Generation**: Generate multiple variations at once
- **Fallback System**: Automatically falls back to template-based generation if AI APIs are unavailable

### 📈 Real-Time Trending Topics
- **Twitter/X Trending**: Fetches real-time trending topics from Twitter API
- **Google Trends Integration**: Pulls trending searches from Google Trends
- **Niche Filtering**: Automatically filters trending topics by your selected niche
- **Multi-Source Aggregation**: Combines trending data from multiple sources

### 🔐 OAuth Authentication
- **Twitter/X OAuth 2.0**: Full OAuth integration for direct API posting
- **Instagram Graph API**: Connect Instagram account for automated posting
- **TikTok API**: Authenticate with TikTok for Developers API
- **Secure Token Storage**: Tokens stored securely using SharedPreferences
- **Auto Token Refresh**: Automatic token refresh when expired

### 📱 Advanced Social Media Integration
- **Direct API Posting**: Post directly via platform APIs when authenticated
- **Smart Fallback**: Falls back to URL schemes if API posting fails
- **Multi-Platform Posting**: Post to multiple platforms simultaneously
- **Background Job Scheduling**: Automatic posting via background workers
- **Scheduled Posts**: Schedule posts for future dates and times

### 🎨 User Experience
- **Beautiful Modern UI**: Material Design 3 with smooth animations
- **Intuitive Navigation**: Easy-to-use bottom navigation
- **Content History**: View and manage your generated content
- **Scheduled Posts Management**: Track and manage all your scheduled posts

## Screenshots

The app includes:
- **Home Screen**: Overview of recent content and quick actions
- **Content Generator**: Create new viral content with niche and type selection
- **Scheduled Posts**: Manage all your scheduled content
- **Settings**: Configure your niche and social media connections

## Getting Started

### Prerequisites
- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Android Studio / Xcode (for mobile development)
- VS Code or Android Studio (recommended IDEs)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd golo
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── content.dart         # Data models (Content, ScheduledPost, etc.)
├── services/
│   ├── content_generator_service.dart    # AI content generation
│   ├── trending_topics_service.dart      # Trending topics integration
│   ├── social_media_service.dart         # Social media posting
│   └── storage_service.dart              # Local data persistence
├── providers/
│   └── content_provider.dart            # State management
└── screens/
    ├── home_screen.dart                  # Home/dashboard
    ├── content_generator_screen.dart     # Content generation UI
    ├── scheduled_posts_screen.dart       # Scheduled posts management
    └── settings_screen.dart             # App settings
```

## Configuration

### Environment Setup

1. **Copy the example environment file**
   ```bash
   cp .env.example .env
   ```

2. **Configure your API keys in `.env`**
   ```env
   # AI API Keys (at least one required)
   OPENAI_API_KEY=sk-your-key-here
   ANTHROPIC_API_KEY=sk-ant-your-key-here
   AI_PROVIDER=openai  # or 'anthropic'
   
   # Twitter/X API
   TWITTER_API_KEY=your_api_key
   TWITTER_API_SECRET=your_api_secret
   TWITTER_BEARER_TOKEN=your_bearer_token
   
   # Instagram API
   INSTAGRAM_APP_ID=your_app_id
   INSTAGRAM_APP_SECRET=your_app_secret
   INSTAGRAM_REDIRECT_URI=com.viralcontent://instagram-callback
   
   # TikTok API
   TIKTOK_CLIENT_KEY=your_client_key
   TIKTOK_CLIENT_SECRET=your_client_secret
   TIKTOK_REDIRECT_URI=com.viralcontent://tiktok-callback
   ```

### AI API Setup

#### OpenAI (Recommended)
1. Sign up at [OpenAI Platform](https://platform.openai.com)
2. Create an API key
3. Add to `.env`: `OPENAI_API_KEY=sk-...`
4. Set `AI_PROVIDER=openai`

#### Anthropic Claude
1. Sign up at [Anthropic Console](https://console.anthropic.com)
2. Create an API key
3. Add to `.env`: `ANTHROPIC_API_KEY=sk-ant-...`
4. Set `AI_PROVIDER=anthropic`

### Social Media API Setup

#### Twitter/X API
1. Apply for [Twitter Developer Account](https://developer.twitter.com)
2. Create an app and get:
   - API Key
   - API Secret
   - Bearer Token
3. Add credentials to `.env`
4. Configure OAuth redirect URI: `com.viralcontent://callback`

#### Instagram Graph API
1. Create a [Facebook App](https://developers.facebook.com)
2. Add Instagram Basic Display product
3. Get App ID and App Secret
4. Configure redirect URI in Facebook App settings
5. Add credentials to `.env`

#### TikTok API
1. Apply for [TikTok for Developers](https://developers.tiktok.com)
2. Create an app and get:
   - Client Key
   - Client Secret
3. Configure redirect URI
4. Add credentials to `.env`

### Background Job Scheduling

The app uses WorkManager for background job scheduling. No additional configuration needed, but ensure:

- **Android**: Add necessary permissions in `AndroidManifest.xml`
- **iOS**: Configure background modes in `Info.plist`

## Usage

### Setting Up Your Niche

1. Open the app and navigate to **Settings**
2. Select your niche from the available options
3. Your content will now be tailored to this niche

### Generating Content

1. Go to the **Generate** tab
2. Select content type (Tweet, Reel, or Meme)
3. Choose your niche (if different from default)
4. Tap **Generate Content** or **Generate 3 Variations**
5. Review and customize the generated content

### Posting Content

1. After generating content, tap **Post Now**
2. Select the platforms you want to post to
3. Confirm and the app will open the respective social media apps

### Scheduling Posts

1. Generate or select existing content
2. Tap **Schedule**
3. Choose date and time
4. Select platforms
5. Confirm scheduling

## Dependencies

### Core
- `flutter`: SDK
- `provider`: State management
- `shared_preferences`: Local storage
- `intl`: Date/time formatting

### Networking & APIs
- `http`: HTTP requests
- `dio`: Advanced HTTP client for API calls
- `flutter_dotenv`: Environment variable management

### Authentication
- `oauth2`: OAuth 2.0 implementation
- `flutter_appauth`: App authentication flow
- `crypto`: Cryptographic functions for PKCE

### Background Jobs
- `workmanager`: Background task scheduling

### UI & Utilities
- `url_launcher`: Open external apps
- `image_picker`: Image selection (for memes)
- `path_provider`: File system access
- `flutter_svg`: SVG support

## Production Features ✅

All requested production features have been implemented:

- ✅ **Real AI Integration**: OpenAI GPT-4 and Anthropic Claude support
- ✅ **Real-Time Trending Topics**: Twitter API and Google Trends integration
- ✅ **Full OAuth Implementation**: Twitter/X, Instagram, and TikTok OAuth flows
- ✅ **Background Job Scheduling**: Automatic posting via WorkManager

## Future Enhancements

- [ ] Image generation for memes (DALL-E, Midjourney API)
- [ ] Video templates for reels
- [ ] Analytics dashboard
- [ ] Content performance tracking
- [ ] A/B testing for content variations
- [ ] Team collaboration features
- [ ] Export content to various formats
- [ ] Multi-language support
- [ ] Content calendar view

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is open source and available under the MIT License.

## Support

For issues, questions, or suggestions, please open an issue on the repository.

---

**Built with ❤️ using Flutter**
