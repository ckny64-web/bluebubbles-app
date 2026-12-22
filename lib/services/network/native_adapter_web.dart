import 'package:dio/browser.dart';
import 'package:dio/dio.dart';

/// Web stand-in for native_dio_adapter's `NativeAdapter`, which needs dart:ffi.
// ignore: non_constant_identifier_names
HttpClientAdapter NativeAdapter() => BrowserHttpClientAdapter();
