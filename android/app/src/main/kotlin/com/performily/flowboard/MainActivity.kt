package com.performily.flowboard

import io.flutter.embedding.android.FlutterFragmentActivity

// local_auth shows the fingerprint / PIN prompt with a Fragment, so the activity must be a
// FlutterFragmentActivity. With the default FlutterActivity the prompt fails and "Mis boletas"
// never unlocks.
class MainActivity : FlutterFragmentActivity()
