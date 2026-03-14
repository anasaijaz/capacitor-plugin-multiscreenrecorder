package com.webease.plugins.multiscreenrecorder;

import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

@CapacitorPlugin(name = "MultiScreenRecorder")
public class MultiScreenRecorderPlugin extends Plugin {

    private MultiScreenRecorder implementation = new MultiScreenRecorder();

    @PluginMethod
    public void echo(PluginCall call) {
        String value = call.getString("value");

        JSObject ret = new JSObject();
        ret.put("value", implementation.echo(value));
        call.resolve(ret);
    }

    @PluginMethod
    public void startRecording(PluginCall call) {
        implementation.startRecording();
        call.resolve();
    }

    @PluginMethod
    public void stopRecording(PluginCall call) {
        implementation.stopRecording();
        JSObject ret = new JSObject();
        ret.put("filePath", "");
        ret.put("duration", 0);
        ret.put("size", 0);
        call.resolve(ret);
    }

    @PluginMethod
    public void onResult(PluginCall call) {
        implementation.onResult();
        call.resolve();
    }

    @PluginMethod
    public void getStatus(PluginCall call) {
        String status = implementation.getStatus();
        JSObject ret = new JSObject();
        ret.put("isRecording", false);
        ret.put("duration", 0);
        call.resolve(ret);
    }
}
