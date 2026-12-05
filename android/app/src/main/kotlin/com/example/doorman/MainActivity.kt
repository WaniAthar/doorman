package com.example.doorman

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        DoormanBridge.context = applicationContext
        super.onCreate(savedInstanceState)
    }
}
