{{flutter_js}}
{{flutter_build_config}}
_flutter.loader.load({
  config: {
    canvasKitBaseUrl: new URL('canvaskit/', document.baseURI).href,
    canvasKitVariant: 'full',
    fontFallbackBaseUrl: new URL('font-fallback/', document.baseURI).href,
  },
});
