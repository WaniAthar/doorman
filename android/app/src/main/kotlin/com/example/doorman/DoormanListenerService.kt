package com.example.doorman

import android.content.ComponentName
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor

/** Thin: forwards events to the headless Dart pipeline. All decisions happen in Dart. */
class DoormanListenerService : NotificationListenerService() {
    override fun onListenerConnected() {
        DoormanBridge.context = applicationContext
        DoormanBridge.connected = true
        DoormanBridge.service = this
        startEngine()
    }

    override fun onListenerDisconnected() {
        DoormanBridge.connected = false
        DoormanBridge.service = null
        requestRebind(ComponentName(this, DoormanListenerService::class.java))
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) = DoormanBridge.post(sbn)

    override fun onDestroy() {
        DoormanBridge.connected = false
        DoormanBridge.service = null
        DoormanBridge.setSink(null)
        engine?.destroy()
        engine = null
        super.onDestroy()
    }

    private fun startEngine() {
        if (engine != null) return
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(applicationContext)
        loader.ensureInitializationComplete(applicationContext, null)
        engine = FlutterEngine(applicationContext).apply {
            dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "listenerMain"),
            )
        }
    }

    companion object {
        private var engine: FlutterEngine? = null
    }
}
