package com.example.grad_test

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.content.SharedPreferences
import android.graphics.PixelFormat
import android.graphics.Color
import android.view.Gravity
import android.view.WindowManager
import android.view.accessibility.AccessibilityEvent
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import android.util.Log
import org.json.JSONArray

class MyAccessibilityService : AccessibilityService() {

    private var overlayShown = false
    private var overlayLayout: LinearLayout? = null

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null || event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return

        val pkgName = event.packageName?.toString() ?: return
        val blockedApps = getBlockedApps()
        
        Log.d("MyAccessibilityService", "App opened: $pkgName, Blocked apps: $blockedApps")

        if (blockedApps.contains(pkgName)) {
            Log.d("MyAccessibilityService", "Blocking app: $pkgName")
            // Immediately go back to home and show overlay
            performGlobalAction(GLOBAL_ACTION_HOME)
            // Small delay to ensure home screen is shown before overlay
            android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                showBlockOverlay()
            }, 300)
        } else {
            removeOverlay()
        }
    }

    private fun showBlockOverlay() {
        if (overlayShown) return
        
        try {
            overlayShown = true
            val wm = getSystemService(Context.WINDOW_SERVICE) as WindowManager

            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
                PixelFormat.TRANSLUCENT
            )
            params.gravity = Gravity.CENTER

            val layout = LinearLayout(this)
            layout.orientation = LinearLayout.VERTICAL
            layout.setBackgroundColor(Color.argb(255, 0, 0, 0)) // Fully opaque to block the app
            layout.setPadding(100, 300, 100, 300)
            layout.gravity = Gravity.CENTER
            layout.isClickable = true // Make it intercept touches
            layout.isFocusable = true // Make it receive focus

            val text = TextView(this)
            text.text = "🚫 This app is blocked."
            text.setTextColor(Color.WHITE)
            text.textSize = 22f

            val btn = Button(this)
            btn.text = "Go Back"
            btn.setOnClickListener {
                removeOverlay()
                performGlobalAction(GLOBAL_ACTION_HOME)
            }

            layout.addView(text)
            layout.addView(btn)

            wm.addView(layout, params)
            overlayLayout = layout
            Log.d("MyAccessibilityService", "Overlay shown successfully")
        } catch (e: Exception) {
            Log.e("MyAccessibilityService", "Error showing overlay: ${e.message}", e)
            overlayShown = false
        }
    }

    private fun removeOverlay() {
        if (!overlayShown) return
        overlayShown = false
        val wm = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        overlayLayout?.let {
            wm.removeView(it)
            overlayLayout = null
        }
    }

    private fun getBlockedApps(): List<String> {
        val prefs: SharedPreferences = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val blockedJson = prefs.getString("flutter.blocked_apps", "[]")
        val arr = JSONArray(blockedJson)
        val list = mutableListOf<String>()
        for (i in 0 until arr.length()) list.add(arr.getString(i))
        return list
    }

    override fun onInterrupt() {}

    override fun onDestroy() {
        super.onDestroy()
        removeOverlay()
    }
}
