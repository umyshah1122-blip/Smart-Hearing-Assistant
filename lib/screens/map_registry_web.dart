import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

void registerMapWeb(String url) {
  // Register map-iframe view factory for HtmlElementView usage
  ui_web.platformViewRegistry.registerViewFactory(
    'map-iframe',
    (int viewId) => html.IFrameElement()
      ..src = url
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%',
  );
}
