package com.pocketworkshop.analytics;

import android.os.Bundle;
import com.google.firebase.FirebaseApp;
import com.google.firebase.analytics.FirebaseAnalytics;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;
import org.json.JSONObject;
import java.util.Iterator;

public final class WorkshopAnalytics extends GodotPlugin {
    private FirebaseAnalytics analytics;
    private boolean enabled;
    public WorkshopAnalytics(Godot godot) { super(godot); }
    @Override public String getPluginName() { return "WorkshopAnalytics"; }
    @UsedByGodot public void setEnabled(boolean value) {
        enabled = value;
        if (getActivity() == null) return;
        getActivity().runOnUiThread(() -> {
            if (analytics == null && value && FirebaseApp.initializeApp(getActivity()) != null)
                analytics = FirebaseAnalytics.getInstance(getActivity());
            if (analytics != null) {
                analytics.setAnalyticsCollectionEnabled(value);
                if (!value) analytics.resetAnalyticsData();
            }
        });
    }
    @UsedByGodot public void logEvent(String name, String json) {
        if (!enabled || getActivity() == null) return;
        getActivity().runOnUiThread(() -> {
            if (!enabled || analytics == null) return;
            try {
                Bundle params = new Bundle();
                JSONObject obj = new JSONObject(json);
                Iterator<String> keys = obj.keys();
                while (keys.hasNext()) {
                    String key = keys.next(); Object v = obj.get(key);
                    if (v instanceof Number) params.putDouble(key, ((Number)v).doubleValue());
                    else params.putString(key, String.valueOf(v));
                }
                analytics.logEvent(name, params);
            } catch (org.json.JSONException ignored) { }
        });
    }
}
