import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/config/app_config.dart';
import 'data/repositories/admin_units_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/community_repository.dart';
import 'data/repositories/my_support_repository.dart';
import 'data/repositories/session_repository.dart';
import 'data/repositories/support_network_repository.dart';
import 'data/repositories/volunteer_profile_repository.dart';
import 'data/services/api_client.dart';
import 'data/services/external_launcher_service.dart';
import 'data/services/local_cache_service.dart';
import 'data/services/location_service.dart';
import 'data/services/osrm_routing_service.dart';
import 'ui/core/router/app_router.dart';
import 'ui/core/router/app_routes.dart';
import 'ui/core/safety/privacy_shield_wrapper.dart';
import 'ui/core/safety/safety_controller.dart';
import 'ui/core/theme/app_theme.dart';

/// Widget raiz da aplicação Elas por Elas com injeção de dependências,
/// roteamento declarativo (`go_router`) e camada de privacidade (`PrivacyShieldWrapper`).
class ElasPorElasApp extends StatefulWidget {
  const ElasPorElasApp({
    super.key,
    required this.sessionRepository,
    required this.cacheService,
    this.apiClient,
    this.launcherService = const ExternalLauncherService(),
    this.routingService,
    this.locationService = const GeolocatorLocationService(),
    this.initialLocation,
  });

  final SessionRepository sessionRepository;
  final LocalCacheService cacheService;
  final ApiClient? apiClient;
  final ExternalLauncherService launcherService;
  final OsrmRoutingService? routingService;
  final LocationService locationService;
  final String? initialLocation;

  @override
  State<ElasPorElasApp> createState() => _ElasPorElasAppState();
}

class _ElasPorElasAppState extends State<ElasPorElasApp> {
  late final ApiClient _apiClient;
  late final bool _ownsApiClient;
  late final OsrmRoutingService _routingService;
  late final bool _ownsRoutingService;
  late final AuthRepository _authRepository;
  late final MySupportRepository _mySupportRepository;
  late final VolunteerProfileRepository _volunteerProfileRepository;
  late final SupportNetworkRepository _supportNetworkRepository;
  late final AdminUnitsRepository _adminUnitsRepository;
  late final CommunityRepository _communityRepository;
  late final SafetyController _safetyController;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _ownsApiClient = widget.apiClient == null;
    _apiClient = widget.apiClient ??
        ApiClient(
          baseUrl: AppConfig.apiBaseUrl,
          tokenProvider: () => widget.sessionRepository.token,
          shouldRefreshToken: () =>
              widget.sessionRepository.session?.isNearExpiry() ?? false,
          onUnauthorized: () => widget.sessionRepository.clearSession(
            notice: 'Sua sessão expirou. Entre novamente.',
          ),
        );

    _ownsRoutingService = widget.routingService == null;
    _routingService = widget.routingService ?? OsrmRoutingService();

    _authRepository = AuthRepository(
      apiClient: _apiClient,
      sessionRepository: widget.sessionRepository,
    );
    if (_ownsApiClient) {
      _apiClient.onRefreshToken = () async {
        final refreshed = await _authRepository.refreshSession();
        return refreshed != null;
      };
    }

    _mySupportRepository = MySupportRepository(
      apiClient: _apiClient,
      sessionRepository: widget.sessionRepository,
    );

    _volunteerProfileRepository = VolunteerProfileRepository(
      apiClient: _apiClient,
    );

    _supportNetworkRepository = SupportNetworkRepository(
      apiClient: _apiClient,
      cacheService: widget.cacheService,
    );

    _adminUnitsRepository = AdminUnitsRepository(
      apiClient: _apiClient,
      supportNetworkRepository: _supportNetworkRepository,
    );

    _communityRepository = CommunityRepository(apiClient: _apiClient);

    _safetyController = SafetyController(
      sessionRepository: widget.sessionRepository,
      cacheService: widget.cacheService,
      onQuickExitMemoryCleanup: () {
        _supportNetworkRepository.clearInMemoryCache();
        _mySupportRepository.clear();
        _communityRepository.clearSensitiveState();
      },
    );

    _router = AppRouter.create(
      sessionRepository: widget.sessionRepository,
      safetyController: _safetyController,
      initialLocation: widget.initialLocation ??
          (widget.cacheService.onboardingCompleted
              ? AppRoutes.inicio
              : AppRoutes.onboarding),
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _mySupportRepository.dispose();
    _safetyController.dispose();
    if (_ownsRoutingService) {
      _routingService.dispose();
    }
    if (_ownsApiClient) {
      _apiClient.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<SessionRepository>.value(
          value: widget.sessionRepository,
        ),
        ChangeNotifierProvider<MySupportRepository>.value(
          value: _mySupportRepository,
        ),
        ChangeNotifierProvider<SafetyController>.value(
          value: _safetyController,
        ),
        Provider<ApiClient>.value(value: _apiClient),
        Provider<AuthRepository>.value(value: _authRepository),
        Provider<VolunteerProfileRepository>.value(
          value: _volunteerProfileRepository,
        ),
        Provider<LocalCacheService>.value(value: widget.cacheService),
        Provider<SupportNetworkRepository>.value(
          value: _supportNetworkRepository,
        ),
        Provider<AdminUnitsRepository>.value(value: _adminUnitsRepository),
        Provider<CommunityRepository>.value(value: _communityRepository),
        Provider<ExternalLauncherService>.value(value: widget.launcherService),
        Provider<OsrmRoutingService>.value(value: _routingService),
        Provider<LocationService>.value(value: widget.locationService),
      ],
      child: Builder(
        builder: (BuildContext context) {
          final bool shieldEnabled =
              context.watch<SafetyController>().privacyShieldEnabled;

          return MaterialApp.router(
            title: 'Elas por Elas',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            routerConfig: _router,
            builder: (BuildContext context, Widget? child) {
              return PrivacyShieldWrapper(
                enabled: shieldEnabled,
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
        },
      ),
    );
  }
}
