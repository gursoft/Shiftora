package com.gursoft.shiftora;
import android.content.*;
public class AlarmReceiver extends BroadcastReceiver {
 @Override public void onReceive(Context c,Intent i){
  if(!Alarms.FIRE.equals(i.getAction())){Alarms.schedule(c);return;}
  long at=i.getLongExtra("at",0),now=System.currentTimeMillis();
  android.content.SharedPreferences p=Store.preferences(c);
  if(at<=0||p.getLong("scheduledAt",0)!=at)return;
  String key=i.getStringExtra("key");
  android.content.SharedPreferences.Editor edit=p.edit().remove("scheduledAt");
  if("snooze".equals(key))edit.remove("snoozeAt");else edit.putString("firedToken_"+key,i.getStringExtra("token"));
  edit.commit();
  Alarms.schedule(c);
  if(now-at>15*60*1000L||now<at-1000)return;
  c.startForegroundService(new Intent(c,AlarmService.class).setAction("RING").putExtra("title",i.getStringExtra("title")));
 }
}
