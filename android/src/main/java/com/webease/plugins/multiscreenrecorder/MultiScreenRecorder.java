package com.webease.plugins.multiscreenrecorder;

import com.getcapacitor.Logger;

public class MultiScreenRecorder {

    public String echo(String value) {
        Logger.info("Echo", value);
        return value;
    }

    public void startRecording() {
        Logger.debug("MultiScreenRecorder", "startRecording called");
    }

    public void stopRecording() {
        Logger.debug("MultiScreenRecorder", "stopRecording called");
    }

    public void onResult() {
        Logger.debug("MultiScreenRecorder", "onResult called");
    }

    public String getStatus() {
        Logger.debug("MultiScreenRecorder", "getStatus called");
        return "idle";
    }
}
