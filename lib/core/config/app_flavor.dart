enum AppFlavor { dev, staging, prod }

AppFlavor appFlavorFromString(String value) {
  switch (value.toLowerCase()) {
    case 'staging':
      return AppFlavor.staging;
    case 'prod':
    case 'production':
      return AppFlavor.prod;
    case 'dev':
    default:
      return AppFlavor.dev;
  }
}
