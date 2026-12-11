// El catálogo común de webs de Balsa (content/web/sites.yaml, script.md §2.10.1), para los tests que
// cargan los guiones de verdad.

import 'dart:io';

import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';

final WebCatalog contentSites = parseWebCatalog(File('assets/content/web/sites.yaml').readAsStringSync());
