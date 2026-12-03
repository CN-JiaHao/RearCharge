/* Rear Charge, derived from MRSS by AntiOblivionis, GPL-3.0. */
package com.tgwgroup.MiRearScreenSwitcher;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.util.Log;
import androidx.core.content.ContextCompat;

/**
 * Starts the battery-monitoring foreground service after boot or an in-place update.
 * The user can disable this in the app; HyperOS / MIUI users may also need to allow
 * "Autostart" for this app in system settings.
 */
public final class BootReceiver extends BroadcastReceiver {
    public static final String PREFERENCES = "mrss_settings";
    public static final String KEY_BOOT_AUTOSTART = "boot_autostart_enabled";
    private static final String TAG = "RearChargeBoot";

    @Override
    public void onReceive(Context context, Intent intent) {
        String action = intent == null ? null : intent.getAction();
        if (!Intent.ACTION_BOOT_COMPLETED.equals(action)
                && !Intent.ACTION_MY_PACKAGE_REPLACED.equals(action)
                && !"android.intent.action.QUICKBOOT_POWERON".equals(action)) {
            return;
        }
        SharedPreferences prefs = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE);
        if (!prefs.getBoolean(KEY_BOOT_AUTOSTART, true)) return;
        try {
            ContextCompat.startForegroundService(context, new Intent(context, ChargingService.class));
            Log.i(TAG, "Boot autostart requested for ChargingService");
        } catch (RuntimeException error) {
            Log.w(TAG, "Boot autostart was rejected by the system", error);
        }
    }
}
