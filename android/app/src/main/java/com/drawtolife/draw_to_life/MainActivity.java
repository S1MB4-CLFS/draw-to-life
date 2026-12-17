package com.drawtolife.draw_to_life;


import android.content.Intent;
import android.net.Uri;
import android.util.Base64;
import android.widget.Toast;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.Executors;
import java.util.concurrent.ExecutorService;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public final class MainActivity extends FlutterActivity {
    private static final int CREATE = 72;
    private MethodChannel.Result fileChoice;
    private byte[] pending;
    private final ExecutorService files = Executors.newSingleThreadExecutor();

    @Override public void configureFlutterEngine(FlutterEngine engine) {
        super.configureFlutterEngine(engine);
        MethodChannel bridge = new MethodChannel(engine.getDartExecutor().getBinaryMessenger(), "draw-to-life/navigation");
        bridge.setMethodCallHandler((call, result) -> {
                if (call.method.equals("folder")) {
                    result.success(getFilesDir().getAbsolutePath()); return;
                }
                if (call.method.equals("export")) {
                    String kind = call.argument("kind"), data = call.argument("data");
                    exportFile(kind,data);
                    result.success(null); return;
                }
                if (call.method.equals("import")) {
                    if (fileChoice != null) {result.success(null);return;}
                    fileChoice=result;
                    boolean readBackup="json".equals(call.arguments);
                    Intent intent=new Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                        .setType(readBackup ? "*/*" : "image/png");
                    try {startActivityForResult(intent,73);}
                    catch (Exception e) {fileChoice=null;result.error("file","Picker unavailable",null);}
                    return;
                }
                result.notImplemented();
            });
    }

    private void notifyUser(String text) {
        runOnUiThread(() -> Toast.makeText(getApplicationContext(), text, Toast.LENGTH_SHORT).show());
    }
    private void exportFile(String kind, String text) {
            if (text == null || text.length() > 25 * 1024 * 1024 ||
                !("png".equals(kind) || "json".equals(kind))) return;
            boolean png = "png".equals(kind);
            final byte[] data;
            try { data = png ? Base64.decode(text, Base64.DEFAULT) : text.getBytes(StandardCharsets.UTF_8); }
            catch (IllegalArgumentException e) {notifyUser("Could not read picture.");return;}
            runOnUiThread(() -> {
                if (pending != null || isDestroyed()) return;
                pending = data;
                Intent i = new Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                    .setType(png ? "image/png" : "application/json")
                    .putExtra(Intent.EXTRA_TITLE, "Draw-to-Life-"+System.currentTimeMillis()+"."+kind);
                try { startActivityForResult(i, CREATE); }
                catch (RuntimeException e) { pending=null; notifyUser("Could not open the save dialog."); }
            });
        }

    @Override protected void onActivityResult(int request, int result, Intent intent) {
        if (request == 73) {
            final MethodChannel.Result answer = fileChoice;
            fileChoice=null;
            if (answer == null) return;
            Uri picked = result==RESULT_OK && intent!=null ? intent.getData() : null;
            if (picked == null || !"content".equals(picked.getScheme())) {answer.success(null);return;}
            files.execute(() -> {
                try (InputStream in=getContentResolver().openInputStream(picked);
                     ByteArrayOutputStream out=new ByteArrayOutputStream()) {
                    byte[] buffer=new byte[32768];
                    int n;
                    while ((n=in.read(buffer))!=-1) {
                        if (out.size()+n > 24*1024*1024) throw new IOException();
                        out.write(buffer,0,n);
                    }
                    answer.success(out.toByteArray());
                } catch(Exception e) {answer.error("file","Open a file under 24 MB",null);}
            });
            return;
        }
        if (request != CREATE) {super.onActivityResult(request, result, intent);return;}
        Uri uri = result==RESULT_OK && intent!=null ? intent.getData() : null;
        {
            final byte[] data = pending;
            pending=null;
            if (uri == null) return;
            if (data == null) {notifyUser("Please export again.");return;}
            files.execute(() -> {
                try {
                    try (OutputStream out = getContentResolver().openOutputStream(uri,"wt")) {
                        if (out == null) throw new IOException();
                        out.write(data);
                    }
                    notifyUser("File saved.");
                } catch (Exception e) {notifyUser("Could not save. Try another folder.");}
            });
        }
    }
    @Override protected void onDestroy() {

        files.shutdown();
        super.onDestroy();
    }
}
