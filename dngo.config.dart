import 'package:dngo_config/dngo.dart';

DngoConfig get dngoConfig => DngoConfig(
  app: AppConfig(
    name: 'Aura Calc',
    bundleId: BundleId(
      ios: 'com.dartnative.auracalc',
      android: 'com.dartnative.auracalc',
    ),
    version: AppVersion(
      name: '1.0.0',
      buildNumber: 1,
    ),
    icon: AppIcon(
      source: 'assets/icon.png',
    ),
    splash: SplashConfig(
      image: 'assets/splash.png',
      backgroundColor: ColorValue('#CE5410'),
      backgroundDark: ColorValue('#CE5410'),
    ),
  ),
  platforms: PlatformsConfig(
    ios: IosConfig(
      minimumDeploymentTarget: IosVersion(16, 1),
      supportedOrientations: {
        IosOrientation.portrait,
      },
    ),
    android: AndroidConfig(),
  ),
);
