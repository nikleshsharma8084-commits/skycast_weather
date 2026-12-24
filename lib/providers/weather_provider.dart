import 'package:material_ui/material_ui.dart';

import '../core/constants/api_constants.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/unit_converter.dart';
import '../models/location_model.dart';
import '../models/weather_model.dart';
import '../services/geocoding_service.dart';
import '../services/location_service.dart';
import '../services/preferences_service.dart';
import '../services/weather_service.dart';

/// Loading lifecycle for the main weather screen.
enum WeatherStatus { initial, loading, success, error }

/// Central state container for SkyCast Weather using Provider.
///
/// Keeps networking, GPS permissions, caching, and preferences completely
/// decoupled from widgets so screens remain readable and easy to test.
class WeatherProvider extends ChangeNotifier {
  WeatherProvider({
    WeatherService? weatherService,
    GeocodingService? geocodingService,
    LocationService? locationService,
    PreferencesService? preferencesService,
  }) : _weatherService = weatherService ?? WeatherService(),
       _geocodingService = geocodingService ?? GeocodingService(),
       _locationService = locationService ?? const LocationService(),
       _preferencesService = preferencesService ?? PreferencesService();

  final WeatherService _weatherService;
  final GeocodingService _geocodingService;
  final LocationService _locationService;
  final PreferencesService _preferencesService;

  WeatherStatus _status = WeatherStatus.initial;
  WeatherData? _weather;
  WeatherLocation? _selectedLocation;
  String? _errorMessage;
  LocationFailureType? _locationFailureType;
  bool _isRefreshing = false;
  bool _isLocating = false;

  // City search state
  List<WeatherLocation> _searchResults = const [];
  bool _isSearching = false;
  String? _searchError;
  String _lastSearchQuery = '';
  int _searchToken = 0;

  // Saved/recent locations & preferences
  List<WeatherLocation> _recentLocations = const [];
  TemperatureUnit _temperatureUnit = TemperatureUnit.celsius;
  WindSpeedUnit _windUnit = WindSpeedUnit.kmh;
  PressureUnit _pressureUnit = PressureUnit.hpa;
  ThemeMode _themeMode = ThemeMode.light;
  bool _initialized = false;

  WeatherStatus get status => _status;
  WeatherData? get weather => _weather;
  WeatherLocation? get selectedLocation => _selectedLocation;
  String? get errorMessage => _errorMessage;
  LocationFailureType? get locationFailureType => _locationFailureType;
  bool get isRefreshing => _isRefreshing;
  bool get isLocating => _isLocating;

  List<WeatherLocation> get searchResults => _searchResults;
  bool get isSearching => _isSearching;
  String? get searchError => _searchError;
  String get lastSearchQuery => _lastSearchQuery;

  List<WeatherLocation> get recentLocations => _recentLocations;
  TemperatureUnit get temperatureUnit => _temperatureUnit;
  WindSpeedUnit get windUnit => _windUnit;
  PressureUnit get pressureUnit => _pressureUnit;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get hasWeather => _weather != null;

  /// Loads saved preferences and initializes weather data once on app launch.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    final stored = await _preferencesService.loadAll();
    _temperatureUnit = stored.temperatureUnit;
    _windUnit = stored.windUnit;
    _pressureUnit = stored.pressureUnit;
    _themeMode = stored.themeMode;
    _recentLocations = stored.recentLocations;
    final lastLocation = stored.lastLocation;
    notifyListeners();

    if (lastLocation != null) {
      await selectLocation(lastLocation, forceRefresh: true);
    } else {
      await loadCurrentLocationWeather();
    }
  }

  /// Detects the device GPS location, reverse-geocodes its city name, and fetches live weather.
  Future<void> loadCurrentLocationWeather() async {
    _isLocating = true;
    _errorMessage = null;
    _locationFailureType = null;
    if (_weather == null) {
      _status = WeatherStatus.loading;
    } else {
      _isRefreshing = true;
    }
    notifyListeners();

    try {
      final position = await _locationService.getCurrentPosition();
      final resolvedLocation = await _geocodingService.reverseGeocode(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      await _fetchWeatherFor(resolvedLocation, forceRefresh: true);
    } on LocationServiceException catch (e) {
      _locationFailureType = e.type;
      _errorMessage = e.message;
      if (_weather == null) {
        _status = WeatherStatus.error;
      }
    } on WeatherServiceException catch (e) {
      _errorMessage = e.message;
      if (_weather == null) {
        _status = WeatherStatus.error;
      }
    } catch (_) {
      _errorMessage = 'Something went wrong while detecting your location. Please try again.';
      if (_weather == null) {
        _status = WeatherStatus.error;
      }
    } finally {
      _isLocating = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  /// Selects a manually chosen city and fetches its weather (respecting cache freshness).
  Future<void> selectLocation(
    WeatherLocation location, {
    bool forceRefresh = false,
  }) async {
    _locationFailureType = null;
    _errorMessage = null;

    if (!forceRefresh && _isCacheFreshFor(location)) {
      _selectedLocation = location;
      _status = WeatherStatus.success;
      notifyListeners();
      return;
    }

    if (_weather == null || !_isSameAsCurrent(location)) {
      _status = WeatherStatus.loading;
    } else {
      _isRefreshing = true;
    }
    notifyListeners();

    try {
      await _fetchWeatherFor(location, forceRefresh: forceRefresh);
    } on WeatherServiceException catch (e) {
      _errorMessage = e.message;
      if (_weather == null) {
        _status = WeatherStatus.error;
      }
    } catch (_) {
      _errorMessage =
          'Unable to load weather right now. Please check your connection.';
      if (_weather == null) {
        _status = WeatherStatus.error;
      }
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  /// Refreshes the currently selected location, or retries GPS if none is loaded yet.
  Future<void> refresh() async {
    final target = _selectedLocation;
    if (target == null) {
      await loadCurrentLocationWeather();
      return;
    }
    await selectLocation(target, forceRefresh: true);
  }

  /// Searches cities via Open-Meteo Geocoding API while ignoring stale out-of-order responses.
  Future<void> searchCities(String query) async {
    final trimmed = query.trim();
    _lastSearchQuery = trimmed;
    final token = ++_searchToken;

    if (trimmed.length < 2) {
      _searchResults = const [];
      _searchError = null;
      _isSearching = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    _searchError = null;
    notifyListeners();

    try {
      final results = await _geocodingService.searchCities(trimmed);
      if (token != _searchToken) return;
      _searchResults = results;
    } on WeatherServiceException catch (e) {
      if (token != _searchToken) return;
      _searchError = e.message;
      _searchResults = const [];
    } catch (_) {
      if (token != _searchToken) return;
      _searchError = 'City search failed. Please try again.';
      _searchResults = const [];
    } finally {
      if (token == _searchToken) {
        _isSearching = false;
        notifyListeners();
      }
    }
  }

  void clearSearch() {
    _searchToken++;
    _searchResults = const [];
    _searchError = null;
    _lastSearchQuery = '';
    _isSearching = false;
    notifyListeners();
  }

  Future<void> removeRecentLocation(WeatherLocation location) async {
    _recentLocations = _recentLocations
        .where((item) => !item.isSamePlace(location))
        .toList(growable: false);
    notifyListeners();
    await _preferencesService.saveRecentLocations(_recentLocations);
  }

  Future<void> setTemperatureUnit(TemperatureUnit unit) async {
    if (_temperatureUnit == unit) return;
    _temperatureUnit = unit;
    notifyListeners();
    await _preferencesService.saveTemperatureUnit(unit);
  }

  Future<void> setWindUnit(WindSpeedUnit unit) async {
    if (_windUnit == unit) return;
    _windUnit = unit;
    notifyListeners();
    await _preferencesService.saveWindUnit(unit);
  }

  Future<void> setPressureUnit(PressureUnit unit) async {
    if (_pressureUnit == unit) return;
    _pressureUnit = unit;
    notifyListeners();
    await _preferencesService.savePressureUnit(unit);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final normalized = mode == ThemeMode.dark
        ? ThemeMode.dark
        : ThemeMode.light;
    if (_themeMode == normalized) return;
    _themeMode = normalized;
    notifyListeners();
    await _preferencesService.saveThemeMode(normalized);
  }

  /// Toggles explicitly between Light Mode and Dark Mode and persists the choice.
  Future<void> toggleTheme() => setThemeMode(
    _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
  );

  Future<bool> openAppSettings() => _locationService.openAppSettings();

  Future<bool> openLocationSettings() =>
      _locationService.openLocationSettings();

  Future<void> _fetchWeatherFor(
    WeatherLocation location, {
    required bool forceRefresh,
  }) async {
    if (!forceRefresh && _isCacheFreshFor(location)) {
      _selectedLocation = location;
      _status = WeatherStatus.success;
      return;
    }

    final data = await _weatherService.fetchWeather(location);
    _weather = data;
    _selectedLocation = location;
    _status = WeatherStatus.success;
    _errorMessage = null;
    _locationFailureType = null;

    await _preferencesService.saveLastLocation(location);
    if (!location.isCurrentLocation) {
      await _addRecentLocation(location);
    }
  }

  Future<void> _addRecentLocation(WeatherLocation location) async {
    final updated = [
      location.copyWith(isCurrentLocation: false),
      ..._recentLocations.where((item) => !item.isSamePlace(location)),
    ].take(AppConstants.maxRecentLocations).toList(growable: false);
    _recentLocations = updated;
    await _preferencesService.saveRecentLocations(updated);
  }

  bool _isSameAsCurrent(WeatherLocation location) {
    final current = _weather?.location;
    if (current == null) return false;
    return current.isSamePlace(location);
  }

  bool _isCacheFreshFor(WeatherLocation location) {
    final currentWeather = _weather;
    if (currentWeather == null) return false;
    if (!currentWeather.location.isSamePlace(location)) return false;
    return DateTime.now().difference(currentWeather.fetchedAt) <
        ApiConstants.cacheFreshDuration;
  }

  @override
  void dispose() {
    _weatherService.dispose();
    _geocodingService.dispose();
    super.dispose();
  }
}
