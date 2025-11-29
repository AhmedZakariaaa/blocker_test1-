package com.example.grad_test;

import android.accessibilityservice.AccessibilityService;
import android.view.accessibility.AccessibilityEvent;

public class AccessibilityMonitorService extends AccessibilityService {
    @Override
    public void onAccessibilityEvent(AccessibilityEvent event) {
        // This service is used by the flutter_accessibility_service plugin
        // The actual monitoring is handled by the Flutter plugin
    }

    @Override
    public void onInterrupt() {
        // Handle interruption
    }
}
