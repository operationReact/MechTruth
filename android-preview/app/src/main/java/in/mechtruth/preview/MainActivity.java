package in.mechtruth.preview;
import android.app.Activity;
import android.os.Bundle;
import android.net.Uri;
import android.webkit.*;
import android.graphics.Color;
import android.content.pm.ApplicationInfo;
import android.widget.TextView;
import java.io.*;
import java.util.*;
import java.util.zip.*;
public class MainActivity extends Activity {
 private WebView web;
 private ZipFile site;
 private static final String HOST="appassets.androidplatform.net";
 @Override public void onCreate(Bundle state){
  super.onCreate(state);
  getWindow().setStatusBarColor(Color.rgb(0,75,71));
  getWindow().setNavigationBarColor(Color.rgb(0,75,71));
  try {
   File bundle=new File(getCacheDir(),"site.bundle");
   try(InputStream in=getAssets().open("site.bundle"); OutputStream out=new FileOutputStream(bundle)){
    byte[] buf=new byte[32768]; int n; while((n=in.read(buf))!=-1)out.write(buf,0,n);
   }
   site=new ZipFile(bundle);
   if(site.getEntry("app/index.html")==null || !site.stream().anyMatch(e->e.getName().startsWith("_next/")&&e.getName().endsWith(".css")))throw new IOException("Missing UI assets");
  }catch(IOException ex){failure("Preview package is incomplete. Please install a verified build.");return;}
  WebView.setWebContentsDebuggingEnabled((getApplicationInfo().flags&ApplicationInfo.FLAG_DEBUGGABLE)!=0);
  web=new WebView(this);
  web.setBackgroundColor(Color.rgb(247,248,245));
  setContentView(web);
  WebSettings s=web.getSettings();
  s.setJavaScriptEnabled(true);s.setDomStorageEnabled(true);
  s.setAllowFileAccess(false);s.setAllowContentAccess(false);
  s.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
  s.setJavaScriptCanOpenWindowsAutomatically(false);s.setSupportMultipleWindows(false);
  s.setGeolocationEnabled(false);s.setMediaPlaybackRequiresUserGesture(true);
  web.setWebChromeClient(new WebChromeClient(){
   @Override public void onPermissionRequest(PermissionRequest request){request.deny();}
   @Override public boolean onShowFileChooser(WebView w, android.webkit.ValueCallback<Uri[]> callback, FileChooserParams p){callback.onReceiveValue(null);return true;}
  });
  web.setWebViewClient(new WebViewClient(){
   @Override public boolean shouldOverrideUrlLoading(WebView w,WebResourceRequest r){return !local(r.getUrl());}
   @Override public WebResourceResponse shouldInterceptRequest(WebView w,WebResourceRequest r){
    Uri u=r.getUrl();if(!local(u)||!"GET".equals(r.getMethod()))return response(403,"Forbidden");
    String path=u.getPath();if(path==null||path.contains("..")||path.contains("\\")||path.indexOf('\0')>=0)return response(403,"Forbidden");
    String p=path.startsWith("/")?path.substring(1):path;
    if(p.isEmpty()||p.endsWith("/"))p+="index.html";
    InputStream in=open(p);
    if(in==null && !p.contains(".")){p+="/index.html";in=open(p);}
    if(in==null)return response(404,"Not found");
    String mime=mime(p);Map<String,String> h=new HashMap<>();h.put("Cache-Control","no-store");h.put("X-Content-Type-Options","nosniff");
    return new WebResourceResponse(mime,mime.startsWith("text/")||mime.contains("javascript")||mime.contains("json")?"UTF-8":null,200,"OK",h,in);
   }
   @Override public void onPageFinished(WebView w,String url){
    if(!local(Uri.parse(url)))return;
    w.evaluateJavascript("(function(){var h=document.querySelector('.topbar');return !h || getComputedStyle(h).display==='flex'})()",value->{if("false".equals(value))failure("Preview styling failed to load. This package cannot be used for UI review.");});
   }
  });
  if(state==null||web.restoreState(state)==null)web.loadUrl("https://"+HOST+"/welcome/");
 }
 private void failure(String message){TextView t=new TextView(this);t.setPadding(32,48,32,32);t.setTextSize(18);t.setTextColor(Color.rgb(16,42,41));t.setText(message);setContentView(t);}
 private boolean local(Uri u){return "https".equals(u.getScheme())&&HOST.equals(u.getHost())&&(u.getPort()==-1||u.getPort()==443);}
 private InputStream open(String p){try{ZipEntry entry=site.getEntry(p);return entry==null||entry.isDirectory()?null:site.getInputStream(entry);}catch(IOException e){return null;}}
 private WebResourceResponse response(int code,String msg){return new WebResourceResponse("text/plain","UTF-8",code,msg,Collections.emptyMap(),new ByteArrayInputStream(msg.getBytes(java.nio.charset.StandardCharsets.UTF_8)));}
 private String mime(String p){if(p.endsWith(".html"))return "text/html";if(p.endsWith(".js")||p.endsWith(".mjs"))return "application/javascript";if(p.endsWith(".css"))return "text/css";if(p.endsWith(".txt"))return "text/plain";if(p.endsWith(".json")||p.endsWith(".map"))return "application/json";if(p.endsWith(".webp"))return "image/webp";if(p.endsWith(".png"))return "image/png";if(p.endsWith(".jpg")||p.endsWith(".jpeg"))return "image/jpeg";if(p.endsWith(".svg"))return "image/svg+xml";if(p.endsWith(".ico"))return "image/x-icon";if(p.endsWith(".woff2"))return "font/woff2";return "application/octet-stream";}
 @Override protected void onSaveInstanceState(Bundle out){if(web!=null)web.saveState(out);super.onSaveInstanceState(out);}
 @Override public void onBackPressed(){if(web!=null&&web.canGoBack())web.goBack();else super.onBackPressed();}
 @Override protected void onDestroy(){if(web!=null)web.destroy();if(site!=null)try{site.close();}catch(IOException ignored){}super.onDestroy();}
}
