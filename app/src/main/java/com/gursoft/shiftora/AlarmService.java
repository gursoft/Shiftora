package com.gursoft.shiftora;
import android.app.*;
import android.content.*;
import android.content.pm.ServiceInfo;
import android.media.*;
import android.net.Uri;
import android.os.*;
public class AlarmService extends Service {
 public static final String CHANNEL="shiftora_alarm_v1";
 private MediaPlayer player; private Vibrator vibrator; private PowerManager.WakeLock wake;
 private final Handler handler=new Handler(Looper.getMainLooper()); private String title="Shiftora";
 public static void channel(Context c){
  NotificationChannel ch=new NotificationChannel(CHANNEL,L.t(c,"Vardiya alarmları","Shift alarms"),NotificationManager.IMPORTANCE_HIGH);
  ch.setSound(null,null);ch.enableVibration(false);ch.setLockscreenVisibility(Notification.VISIBILITY_PUBLIC);
  c.getSystemService(NotificationManager.class).createNotificationChannel(ch);
 }
 private PendingIntent action(String a,int id){return PendingIntent.getService(this,id,new Intent(this,AlarmService.class).setAction(a),PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);}
 @Override public int onStartCommand(Intent i,int flags,int startId){
  String action=i==null?"STOP":i.getAction();
  if("SNOOZE".equals(action)){
   Store.preferences(this).edit().putLong("snoozeAt",System.currentTimeMillis()+300000L).putString("snoozeTitle",title).commit();
   Alarms.schedule(this);stopSelf();return START_NOT_STICKY;
  }
  if(!"RING".equals(action)){stopSelf();return START_NOT_STICKY;}
  cleanup(); title=i.getStringExtra("title");if(title==null)title="Shiftora";
  Store.preferences(this).edit().putBoolean("ringing",true).putString("ringTitle",title).commit();
  channel(this);
  Intent screen=new Intent(this,AlarmActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK|Intent.FLAG_ACTIVITY_CLEAR_TOP);
  PendingIntent ui=PendingIntent.getActivity(this,7,screen,PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);
  Notification.Builder b=new Notification.Builder(this,CHANNEL).setSmallIcon(R.drawable.ic_alarm).setContentTitle(title)
   .setContentText(L.t(this,"Vardiya alarmı · Durdur veya 5 dk ertele","Shift alarm · Dismiss or snooze 5 min"))
   .setCategory(Notification.CATEGORY_ALARM).setVisibility(Notification.VISIBILITY_PUBLIC).setOngoing(true)
   .setContentIntent(ui).setFullScreenIntent(ui,true)
   .addAction(new Notification.Action.Builder(null,L.t(this,"Durdur","Dismiss"),action("STOP",8)).build())
   .addAction(new Notification.Action.Builder(null,L.t(this,"5 dk ertele","Snooze 5 min"),action("SNOOZE",9)).build());
  if(Build.VERSION.SDK_INT>=29)startForeground(100,b.build(),ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK);else startForeground(100,b.build());
  wake=getSystemService(PowerManager.class).newWakeLock(PowerManager.PARTIAL_WAKE_LOCK,"Shiftora:alarm");wake.acquire(11*60*1000L);
  AudioAttributes attrs=new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build();
  try{player=new MediaPlayer();player.setAudioAttributes(attrs);Uri sound=RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM);player.setDataSource(this,sound);player.setLooping(true);player.prepare();player.start();}
  catch(Exception e){if(player!=null)player.release();player=MediaPlayer.create(this,R.raw.alarm_fallback,attrs,0);if(player!=null){player.setLooping(true);player.start();}}
  vibrator=(Vibrator)getSystemService(VIBRATOR_SERVICE);if(vibrator!=null)vibrator.vibrate(VibrationEffect.createWaveform(new long[]{0,600,400,600,1200},0),attrs);
  handler.postDelayed(this::stopSelf,10*60*1000L);
  return START_NOT_STICKY;
 }
 private void cleanup(){handler.removeCallbacksAndMessages(null);if(player!=null){player.release();player=null;}if(vibrator!=null)vibrator.cancel();if(wake!=null&&wake.isHeld())wake.release();}
 @Override public void onDestroy(){cleanup();Store.preferences(this).edit().putBoolean("ringing",false).commit();stopForeground(true);super.onDestroy();}
 @Override public IBinder onBind(Intent i){return null;}
}
