package com.webease.plugins.multiscreenrecorder;

import android.content.ContentResolver;
import android.content.ContentValues;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.os.Environment;
import android.provider.MediaStore;

import com.getcapacitor.Logger;
import com.hbisoft.hbrecorder.HBRecorder;
import com.hbisoft.hbrecorder.HBRecorderListener;

import java.io.File;

public class MultiScreenRecorder implements HBRecorderListener {

    private HBRecorder hbRecorder;
    private Context context;
    private Uri mUri;

    public void init(Context context) {
        this.context = context;
        hbRecorder = new HBRecorder(context, this);
        Logger.debug("MultiScreenRecorder", "HBRecorder initialized");
    }

    public String echo(String value) {
        Logger.info("Echo", value);
        return value;
    }

    public void startRecording(Intent data, int resultCode, String path, boolean audioEnabled) {
        hbRecorder.setNotificationTitle("Screen Recording");
        hbRecorder.setNotificationDescription("Recording in progress");
        hbRecorder.isAudioEnabled(audioEnabled);
        if (path != null && !path.isEmpty()) {
            hbRecorder.setOutputPath(path);
        } else {
            setOutputPath();
        }
        hbRecorder.startScreenRecording(data, resultCode);
    }

    private String generateFileName() {
        return "Recording-" + System.currentTimeMillis();
    }

    private void setOutputPath() {
        String filename = generateFileName();
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ContentResolver resolver = context.getContentResolver();
            ContentValues contentValues = new ContentValues();
            contentValues.put(MediaStore.Video.Media.RELATIVE_PATH, "Movies/Webease");
            contentValues.put(MediaStore.Video.Media.TITLE, filename);
            contentValues.put(MediaStore.MediaColumns.DISPLAY_NAME, filename);
            contentValues.put(MediaStore.MediaColumns.MIME_TYPE, "video/mp4");
            contentValues.put(MediaStore.Video.Media.IS_PENDING, 1);
            mUri = resolver.insert(MediaStore.Video.Media.EXTERNAL_CONTENT_URI, contentValues);
            hbRecorder.setFileName(filename);
            hbRecorder.setOutputUri(mUri);
        } else {
            String path = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_MOVIES) + "/Webease";
            File folder = new File(path);
            if (!folder.exists()) {
                folder.mkdirs();
            }
            hbRecorder.setOutputPath(path);
        }
    }

    public void setOutputPath(String path) {
        hbRecorder.setOutputPath(path);
    }

    public void stopRecording() {
        hbRecorder.stopScreenRecording();
    }

    public boolean isBusyRecording() {
        return hbRecorder.isBusyRecording();
    }

    public String getFilePath() {
        return hbRecorder.getFilePath();
    }

    public String getFileName() {
        return hbRecorder.getFileName();
    }

    @Override
    public void HBRecorderOnStart() {
        Logger.debug("MultiScreenRecorder", "HBRecorderOnStart");
        
    }

    @Override
    public void HBRecorderOnComplete() {
        Logger.debug("MultiScreenRecorder", "HBRecorderOnComplete");
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && mUri != null) {
            ContentValues values = new ContentValues();
            values.put(MediaStore.Video.Media.IS_PENDING, 0);
            context.getContentResolver().update(mUri, values, null, null);
            mUri = null;
        }
    }

    @Override
    public void HBRecorderOnError(int errorCode, String reason) {
        Logger.error("MultiScreenRecorder", "HBRecorderOnError: " + errorCode + " - " + reason, null);
    }

    @Override
    public void HBRecorderOnPause() {
        Logger.debug("MultiScreenRecorder", "HBRecorderOnPause");
    }

    @Override
    public void HBRecorderOnResume() {
        Logger.debug("MultiScreenRecorder", "HBRecorderOnResume");
    }
}
