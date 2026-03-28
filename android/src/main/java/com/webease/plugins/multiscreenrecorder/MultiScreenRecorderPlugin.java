package com.webease.plugins.multiscreenrecorder;

import android.Manifest;
import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.media.projection.MediaProjectionManager;
import android.os.Build;

import androidx.activity.result.ActivityResult;

import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.ActivityCallback;
import com.getcapacitor.annotation.CapacitorPlugin;
import com.getcapacitor.annotation.Permission;
import com.getcapacitor.annotation.PermissionCallback;
import com.getcapacitor.PermissionState;

@CapacitorPlugin(
    name = "MultiScreenRecorder",
    permissions = {
        @Permission(strings = { Manifest.permission.RECORD_AUDIO }, alias = "audio")
    }
)
public class MultiScreenRecorderPlugin extends Plugin {

    private MultiScreenRecorder implementation = new MultiScreenRecorder();

    @Override
    public void load() {
        implementation.init(getContext());
    }

    @PluginMethod
    public void echo(PluginCall call) {
        String value = call.getString("value");

        JSObject ret = new JSObject();
        ret.put("value", implementation.echo(value));
        call.resolve(ret);
    }

    @PluginMethod
    public void startRecording(PluginCall call) {
        if (getPermissionState("audio") != PermissionState.GRANTED) {
            requestPermissionForAlias("audio", call, "handleAudioPermissionResult");
            return;
        }
        launchScreenCapture(call);
    }

    @PermissionCallback
    private void handleAudioPermissionResult(PluginCall call) {
        if (getPermissionState("audio") == PermissionState.GRANTED) {
            launchScreenCapture(call);
        } else {
            call.reject("RECORD_AUDIO permission denied");
        }
    }

    private void launchScreenCapture(PluginCall call) {
        MediaProjectionManager mediaProjectionManager =
                (MediaProjectionManager) getContext().getSystemService(Context.MEDIA_PROJECTION_SERVICE);
        if (mediaProjectionManager == null) {
            call.reject("MediaProjectionManager not available");
            return;
        }
        Intent permissionIntent = mediaProjectionManager.createScreenCaptureIntent();
        startActivityForResult(call, permissionIntent, "handleScreenRecordResult");
    }

    @ActivityCallback
    private void handleScreenRecordResult(PluginCall call, ActivityResult result) {
        if (call == null) {
            return;
        }
        if (result.getResultCode() == Activity.RESULT_OK) {
            String path = call.getString("path", null);
            Boolean audioEnabled = call.getBoolean("audioEnabled", true);
            implementation.startRecording(result.getData(), result.getResultCode(), path, audioEnabled);
            call.resolve();
        } else {
            call.reject("Screen recording permission denied");
        }
    }

    @PluginMethod
    public void stopRecording(PluginCall call) {
        implementation.stopRecording();
        JSObject ret = new JSObject();
        ret.put("filePath", implementation.getFilePath());
        ret.put("duration", 0);
        ret.put("size", 0);
        call.resolve(ret);
    }

    

    @PluginMethod
    public void getStatus(PluginCall call) {
        boolean isRecording = implementation.isBusyRecording();
        JSObject ret = new JSObject();
        ret.put("isRecording", isRecording);
        ret.put("duration", 0);
        call.resolve(ret);
    }

    @PluginMethod
    public void setOutputPath(PluginCall call) {
        String path = call.getString("path");
        if (path == null || path.isEmpty()) {
            call.reject("path is required");
            return;
        }
        implementation.setOutputPath(path);
        call.resolve();
    }
}
