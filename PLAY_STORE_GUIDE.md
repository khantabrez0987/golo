# Google Play Store Publishing Guide

## Step 1: Create a Release Keystore

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

**Important:** Save the password and alias - you'll need them!

## Step 2: Configure Signing in build.gradle.kts

Create `android/key.properties`:
```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=YOUR_KEYSTORE_PATH
```

Update `android/app/build.gradle.kts` to use the keystore for release builds.

## Step 3: Build App Bundle (AAB)

```bash
flutter build appbundle --release
```

This creates: `build/app/outputs/bundle/release/app-release.aab`

**Note:** Google Play requires AAB format, not APK for new apps.

## Step 4: Prepare Store Listing

### Required Assets:
- **App Icon:** 512x512px PNG (no transparency)
- **Feature Graphic:** 1024x500px PNG
- **Screenshots:** At least 2 screenshots (phone: 16:9 or 9:16)
- **App Description:** Up to 4000 characters
- **Short Description:** Up to 80 characters

### Required Information:
- **App Name:** Viral Content Generator (or your choice)
- **Category:** Productivity / Social
- **Content Rating:** Complete questionnaire
- **Privacy Policy URL:** Required (see below)
- **Target Audience:** Age rating

## Step 5: Privacy Policy

**You MUST have a privacy policy** because your app:
- Accesses social media APIs
- May collect user data
- Uses third-party services

Create a privacy policy covering:
- What data you collect
- How you use it
- Third-party services (OpenAI, Twitter, etc.)
- User rights

You can host it on:
- GitHub Pages (free)
- Your website
- Privacy policy generators

## Step 6: Prepare for Review

### Important Considerations:

1. **API Keys:**
   - Don't hardcode API keys in the app
   - Use environment variables or secure storage
   - Consider using a backend server for sensitive keys

2. **Permissions:**
   - Only request necessary permissions
   - Explain why each permission is needed

3. **Content:**
   - Ensure generated content complies with platform policies
   - Add content moderation if needed

4. **Social Media Integration:**
   - Users must authenticate themselves
   - Don't store user credentials
   - Follow each platform's API terms

## Step 7: Upload to Play Console

1. Go to https://play.google.com/console
2. Create a new app
3. Fill in store listing details
4. Upload the AAB file
5. Complete content rating questionnaire
6. Set up pricing (free or paid)
7. Submit for review

## Step 8: Review Process

- Initial review: 1-3 days typically
- May require additional information
- Respond to any feedback promptly

## Important Notes:

⚠️ **API Keys Security:**
- Your current setup uses `.env` file which won't be included in the APK
- Consider using a backend API to protect keys
- Or use Flutter's secure storage for user-provided keys

⚠️ **Terms of Service:**
- Each social media platform has API terms
- Ensure compliance with Twitter/X, Instagram, TikTok policies
- Some platforms require app review before public use

⚠️ **Content Generation:**
- AI-generated content should be clearly labeled
- Ensure compliance with platform content policies
- Add disclaimers about AI-generated content

## Estimated Timeline:

- Preparation: 1-2 days
- Review: 1-7 days
- **Total: 2-9 days** (first time)

## Cost Breakdown:

- Google Play Developer Account: $25 (one-time)
- App hosting: Free
- API costs: Varies (OpenAI, etc.)

## Alternative: Internal Testing

Before public release, use:
- **Internal Testing:** Test with up to 100 users
- **Closed Testing:** Test with specific user groups
- **Open Testing:** Public beta testing

This helps catch issues before full release!

