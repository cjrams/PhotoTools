/// A camera body (mirrorless, DSLR, compact, medium format, phone) or astro camera with its sensor geometry (approximate
/// manufacturer specifications).
class CameraSpec {
  const CameraSpec(
    this.brand,
    this.model,
    this.widthMm,
    this.heightMm,
    this.pixelsX,
    this.pixelsY,
  );

  final String brand;
  final String model;
  final double widthMm;
  final double heightMm;
  final int pixelsX;
  final int pixelsY;

  String get name => '$brand $model';

  /// Pixel pitch in micrometres.
  double get pixelPitchUm => widthMm / pixelsX * 1000;

  double get megapixels => pixelsX * pixelsY / 1e6;

  /// Crop factor relative to a 36 mm wide sensor.
  double get cropFactor => 36 / widthMm;
}

const cameraCatalog = <CameraSpec>[
  CameraSpec('Sony', 'A7 IV', 35.9, 23.9, 7008, 4672),
  CameraSpec('Sony', 'A7R V', 35.7, 23.8, 9504, 6336),
  CameraSpec('Sony', 'A7S III', 35.6, 23.8, 4240, 2832),
  CameraSpec('Sony', 'A6700', 23.5, 15.6, 6192, 4128),
  CameraSpec('Canon', 'EOS R5', 36.0, 24.0, 8192, 5464),
  CameraSpec('Canon', 'EOS 6D', 35.8, 23.9, 5472, 3648),
  CameraSpec('Canon', 'EOS R7', 22.3, 14.8, 6960, 4640),
  CameraSpec('Canon', 'EOS 90D', 22.3, 14.8, 6960, 4640),
  CameraSpec('Nikon', 'Z6 II', 35.9, 23.9, 6048, 4024),
  CameraSpec('Nikon', 'Z50', 23.5, 15.7, 5568, 3712),
  CameraSpec('Fujifilm', 'X-T5', 23.5, 15.6, 7728, 5152),
  CameraSpec('OM System', 'OM-1', 17.4, 13.0, 5184, 3888),
  CameraSpec('Panasonic', 'G9 II', 17.3, 13.0, 5776, 4336),
  CameraSpec('Sony', 'A7C II', 35.9, 23.9, 7008, 4672),
  CameraSpec('Sony', 'A6400', 23.5, 15.6, 6000, 4000),
  CameraSpec('Sony', 'ZV-E10', 23.5, 15.6, 6000, 4000),
  CameraSpec('Sony', 'RX100 VII', 13.2, 8.8, 5472, 3648),
  CameraSpec('Canon', 'EOS R6 II', 35.9, 23.9, 6000, 4000),
  CameraSpec('Canon', 'EOS R8', 35.9, 23.9, 6000, 4000),
  CameraSpec('Canon', 'EOS 5D Mark IV', 36.0, 24.0, 6720, 4480),
  CameraSpec('Canon', 'EOS 850D', 22.3, 14.9, 6000, 4000),
  CameraSpec('Canon', 'PowerShot G7 X III', 13.2, 8.8, 5472, 3648),
  CameraSpec('Nikon', 'Z8', 35.9, 23.9, 8256, 5504),
  CameraSpec('Nikon', 'Z f', 35.9, 23.9, 6048, 4024),
  CameraSpec('Nikon', 'D850', 35.9, 23.9, 8256, 5504),
  CameraSpec('Nikon', 'D7500', 23.5, 15.7, 5568, 3712),
  CameraSpec('Nikon', 'D3500', 23.5, 15.6, 6000, 4000),
  CameraSpec('Fujifilm', 'X-T30 II', 23.5, 15.6, 6240, 4160),
  CameraSpec('Fujifilm', 'X100VI', 23.5, 15.7, 7728, 5152),
  CameraSpec('Fujifilm', 'GFX100 II', 43.8, 32.9, 11648, 8736),
  CameraSpec('Fujifilm', 'GFX50S II', 43.8, 32.9, 8256, 6192),
  CameraSpec('Leica', 'Q3', 36.0, 24.0, 9520, 6336),
  CameraSpec('Leica', 'M11', 36.0, 24.0, 9528, 6328),
  CameraSpec('Panasonic', 'S5 II', 35.6, 23.8, 6000, 4000),
  CameraSpec('Panasonic', 'GH6', 17.3, 13.0, 5776, 4336),
  CameraSpec('OM System', 'OM-5', 17.4, 13.0, 5184, 3888),
  CameraSpec('Pentax', 'K-3 III', 23.5, 15.6, 6192, 4128),
  CameraSpec('Hasselblad', 'X2D 100C', 43.8, 32.9, 11656, 8742),
  CameraSpec('GoPro', 'HERO12 (1/1.9")', 6.7, 5.0, 5568, 4176),
  CameraSpec('Apple', 'iPhone 15 Pro main', 9.8, 7.3, 8064, 6048),
  CameraSpec('Samsung', 'Galaxy S24 Ultra main', 9.8, 7.3, 12000, 9000),
  CameraSpec('Google', 'Pixel 8 Pro main', 9.8, 7.3, 8160, 6120),
  CameraSpec('ZWO', 'ASI2600MC', 23.5, 15.7, 6248, 4176),
  CameraSpec('ZWO', 'ASI294MC', 19.1, 13.0, 4144, 2822),
  CameraSpec('ZWO', 'ASI533MC', 11.3, 11.3, 3008, 3008),
  CameraSpec('ZWO', 'ASI120MM', 4.8, 3.6, 1280, 960),
];

List<CameraSpec> searchCameras(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return cameraCatalog;
  return [
    for (final c in cameraCatalog)
      if (c.name.toLowerCase().contains(q)) c,
  ];
}
