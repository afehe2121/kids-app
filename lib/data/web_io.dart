import 'dart:js_interop';

import 'dart:async';

import 'package:web/helpers.dart' as helpers;
import 'package:web/web.dart' as web;

/// Hands a text file to the browser as a download.
void downloadTextFile(String filename, String content, String mimeType) {
  final blob = web.Blob(
    [content.toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = filename
    ..style.display = 'none';
  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
}

/// Opens a print-ready page in a new tab and asks the browser to print it.
/// Falls back to downloading the same page when the popup is blocked.
void printHtmlPage(String html) {
  final win = web.window.open('', '_blank');
  if (win == null) {
    downloadTextFile('chart.html', html, 'text/html');
    return;
  }
  win.document.open();
  win.document.write(html.toJS);
  win.document.close();
  win.focus();
  win.print();
}

/// Opens the browser file picker and returns the chosen file's text.
Future<String?> pickTextFile() {
  final completer = Completer<String?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = '.json,application/json';

  helpers.EventStreamProviders.changeEvent.forTarget(input).listen((web.Event _) {
    final files = input.files;
    if (files == null || files.length == 0) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }
    final file = files.item(0);
    if (file == null) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }
    file.text().toDart.then(
      (text) {
        if (!completer.isCompleted) completer.complete(text.toDart);
      },
      onError: (Object error) {
        if (!completer.isCompleted) completer.complete(null);
      },
    );
  });

  input.click();
  return completer.future;
}
