package com.example.doorman

import android.content.Context
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

/** Implemented in Dart (jnigen interface implementation) by the headless pipeline isolate. */
interface NotificationSink {
    fun onPosted(sbn: StatusBarNotification)
}

/** Static state shared between the listener service and Dart. Read from Dart via jnigen. */
class DoormanBridge {
    companion object {
        /** Application context, set by MainActivity / the service before any Dart code runs. */
        @JvmStatic
        @Volatile
        var context: Context? = null

        /** True while the system has the listener bound. */
        @JvmStatic
        @Volatile
        var connected: Boolean = false

        /** The bound listener, so Dart can call cancelNotification on it. Null when unbound. */
        @JvmStatic
        @Volatile
        var service: NotificationListenerService? = null

        private var sink: NotificationSink? = null
        private val pending = ArrayDeque<StatusBarNotification>()

        /** Called by the headless Dart entrypoint once it is ready. Flushes events that arrived while it booted. */
        @JvmStatic
        @Synchronized
        fun setSink(s: NotificationSink?) {
            sink = s
            if (s != null) while (pending.isNotEmpty()) s.onPosted(pending.removeFirst())
        }

        @JvmStatic
        @Synchronized
        fun post(sbn: StatusBarNotification) {
            val s = sink
            if (s != null) {
                s.onPosted(sbn)
            } else {
                if (pending.size >= 100) pending.removeFirst()
                pending.addLast(sbn)
            }
        }
    }
}
