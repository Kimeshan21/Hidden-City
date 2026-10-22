# Hidden City - Urban Exploration App

A cross-platform Flutter application for discovering hidden gems and exploring cities in a gamified, adventurous way.

## Overview

Hidden City is an urban exploration application that encourages users to discover hidden locations, earn points, collect badges, and view their city from a new perspective. The app features a less corporate, more adventurous design aesthetic suitable for exploration and discovery.

## Features

### 🔐 Authentication
- Email/Username and password login
- Google Sign-In integration ready
- Password recovery flow
- Remember me functionality

### 🏠 Home Dashboard
- Welcome screen with user statistics
- Nearby hidden locations discovery
- Category browsing (Historical, Cultural, Nature, Architecture, Art, Food)
- Recent discoveries timeline
- Quick stats overview (Discoveries, Badges, Level)

### 🗺️ Explore Map
- Interactive Google Maps integration
- Location markers for hidden spots
- Search functionality
- Category filtering
- Current location tracking
- Distance-based discovery

### 📍 Location Discovery
- Detailed location information
- Historical context and descriptions
- Category-based organization
- Points and rewards system
- Distance tracking
- Navigation integration
- Wishlist functionality
- Photo galleries

### 🏆 User Profile
- User statistics and progress
- Level progression system
- Achievement badges
- Recent activity feed
- Settings and preferences
- Account management

### 📚 Discoveries Collection
- Discovered locations gallery
- Wishlist management
- Discovery timeline
- Filtering and sorting

## Tech Stack

### Framework
- **Flutter** - Cross-platform UI framework
- **Dart** - Programming language

### Dependencies
```yaml
- google_maps_flutter: ^2.5.0        # Map integration
- geolocator: ^10.1.0                # Location services
- permission_handler: ^11.0.1        # Permission management
- provider: ^6.1.1                   # State management
- shared_preferences: ^2.2.2         # Local storage
- http: ^1.1.2                       # API calls
- intl: ^0.19.0                      # Internationalization
- flutter_svg: ^2.0.9                # SVG support
- cached_network_image: ^3.3.0       # Image caching
- image_picker: ^1.0.5               # Camera/Gallery
- url_launcher: ^6.2.2               # External links
```

## Project Structure

```
lib/
├── main.dart                        # App entry point
├── models/
│   ├── user_model.dart             # User data model
│   └── location_model.dart         # Location data model
├── screens/
│   ├── login_screen.dart           # Authentication
│   ├── home_screen.dart            # Main dashboard
│   ├── explore_map_screen.dart     # Map exploration
│   ├── discoveries_screen.dart     # User discoveries
│   ├── profile_screen.dart         # User profile
│   └── location_detail_screen.dart # Location details
├── widgets/
│   ├── city_pin_logo.dart          # Custom logo
│   └── discovery_card.dart         # Location cards
└── theme/
    └── app_theme.dart              # App-wide theming
```

## Platform Support

✅ **Android** - Fully supported
✅ **iOS** - Fully supported  
✅ **Web** - Supported with Google Maps for Web
✅ **Windows** - Flutter desktop support
✅ **macOS** - Flutter desktop support
✅ **Linux** - Flutter desktop support

## Design System

### Color Palette
- **Primary Green**: `#2E7A45` - Main brand color
- **Dark Green**: `#1F5C34` - Headers and emphasis
- **Accent Orange**: `#E67E22` - CTAs and highlights
- **Light Cream**: `#F4F7F0` - Backgrounds
- **Sky Blue**: `#8EC4E5` - Accents
- **Earth Brown**: `#8B6F47` - Historical category
- **Muted Gray**: `#6B7A70` - Secondary text

### Typography
- Primary font: Roboto
- Headings: Bold, 20-28px
- Body: Regular, 14-16px
- Captions: 12-13px

### UI Philosophy
- **Less Corporate**: Rounded corners, vibrant colors, playful icons
- **Adventure-Focused**: Exploration metaphors, discovery language
- **Gamification**: Points, badges, levels, progress bars
- **Visual Hierarchy**: Clear categories with color coding
- **Accessibility**: High contrast, clear labels, large touch targets

## Location Categories

Each category has distinct visual styling:

1. **🏛️ Historical** - Brown (`#8B6F47`)
2. **🎭 Cultural** - Orange (`#E67E22`)
3. **🌳 Nature** - Green (`#27AE60`)
4. **🏙️ Architecture** - Blue (`#3498DB`)
5. **🎨 Art** - Purple (`#9B59B6`)
6. **🍽️ Food** - Yellow (`#F39C12`)
7. **❓ Mystery** - Dark Gray (`#34495E`)

## Setup Instructions

### Prerequisites
- Flutter SDK (3.13.2 or higher)
- Android Studio / Xcode (for mobile development)
- Google Maps API key

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd hidden_city
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Configure Google Maps API**

For Android (`android/app/src/main/AndroidManifest.xml`):
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY"/>
```

For iOS (`ios/Runner/AppDelegate.swift`):
```swift
GMSServices.provideAPIKey("YOUR_API_KEY")
```

For Web (`web/index.html`):
```html
<script src="https://maps.googleapis.com/maps/api/js?key=YOUR_API_KEY"></script>
```

4. **Run the app**
```bash
# Debug mode
flutter run

# Release mode (Android)
flutter run --release

# Release mode (iOS)
flutter run --release

# Web
flutter run -d chrome

# Windows
flutter run -d windows

# macOS
flutter run -d macos

# Linux
flutter run -d linux
```

### Build for Production

**Android APK:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

**Web:**
```bash
flutter build web --release
```

**Desktop:**
```bash
flutter build windows --release
flutter build macos --release
flutter build linux --release
```

## Key Features Implementation

### Gamification System
- **Points**: Earned by discovering locations (10-35 points per location)
- **Levels**: Progress through levels based on total points
- **Badges**: Achievements for milestones and specific challenges
- **Streaks**: Daily exploration bonuses

### Discovery Mechanism
- Users must be within 50 meters to discover a location
- GPS validation ensures physical presence
- Rewards points and unlocks location details
- Can add undiscovered locations to wishlist

### Social Features (Ready for Implementation)
- Share discoveries
- Friend system
- Leaderboards
- Community challenges

## Future Enhancements

- [ ] Backend API integration
- [ ] Real-time user location tracking
- [ ] Push notifications for nearby locations
- [ ] Social features (friends, sharing)
- [ ] AR view for location discovery
- [ ] Offline mode with cached maps
- [ ] Multi-language support
- [ ] Dark mode
- [ ] Photo uploads for discoveries
- [ ] User-generated content (submit new locations)

## Development Notes

### State Management
Currently using basic Flutter state management. Consider implementing:
- Provider (already added)
- Riverpod
- Bloc/Cubit

### Backend Integration
Ready for REST API or Firebase integration. Models include JSON serialization methods.

### Testing
Add comprehensive tests:
```bash
flutter test
```

### Code Quality
Run static analysis:
```bash
flutter analyze
```

Format code:
```bash
flutter format .
```

## Contributing

1. Fork the repository
2. Create your feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

[Add your license here]

## Credits

- UI/UX Design inspired by modern exploration apps
- Custom city pin logo
- Material Design 3 components

## Support

For issues and questions, please open an issue in the repository.

---

Built with ❤️ using Flutter


## OpenStreetMap + Supabase map

The Explore map uses OpenStreetMap tiles through `flutter_map` and loads approved Hidden City discoveries from the Supabase `approved_discoveries` view.

### Run with Supabase

Do not commit Supabase credentials. Pass them at build/run time:

```bash
flutter pub get

flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

The application also runs without these values. In that case the map opens without database-backed discovery markers, which keeps UI development possible without exposing credentials.

The Supabase database must have the project's `schema.sql` applied. The map reads only from `approved_discoveries`, so pending and rejected posts are not displayed.

### Architecture

```text
ExploreMapScreen
      |
      v
DiscoveryRepository
      |
      v
SupabaseService / SupabaseClient
      |
      v
approved_discoveries view
      |
      v
PostgreSQL posts + categories + profiles
```

The mobile client uses the public/publishable Supabase key only. Database access remains protected by Supabase Row Level Security.
