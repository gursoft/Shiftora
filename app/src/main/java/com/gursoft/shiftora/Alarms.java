package com.gursoft.shiftora;
import android.app.*;
import android.content.*;
import android.os.*;
import java.time.*;
import java.util.*;
public final class Alarms {
 public static final String FIRE="com.gursoft.shiftora.FIRE";
 public static boolean allowed(Context c){return Build.VERSION.SDK_INT<31||c.getSystemService(AlarmManager.class).canScheduleExactAlarms();}
 public static class Next { public long at; public String key,title,token; Next(long a,String k,String t){at=a;key=k;title=t;} }
 public static Next next(Context c){
  Store s=new Store(c); long now=System.currentTimeMillis();Next best=null;
  for(Map.Entry<String,String> e:s.days.entrySet()){
   Store.Shift shift=s.get(e.getValue());if(shift==null)continue;
   LocalDate d=LocalDate.parse(e.getKey());
   long at=AlarmRules.trigger(d,shift.alarm,shift.offset,shift.enabled,ZoneId.systemDefault(),now);
   if(at>0&&!s.prefs.getString("firedToken_"+e.getKey(),"").equals(AlarmRules.occurrence(d,shift.id,shift.alarm,shift.offset))&&(best==null||at<best.at))best=new Next(at,e.getKey(),shift.name+" · "+L.time(shift.start));
  }
  long snooze=s.prefs.getLong("snoozeAt",0);
  if(snooze>now&&(best==null||snooze<best.at))best=new Next(snooze,"snooze",s.prefs.getString("snoozeTitle","Shiftora"));
  if(best!=null&&!"snooze".equals(best.key)){Store.Shift shift=s.on(LocalDate.parse(best.key));best.token=AlarmRules.occurrence(LocalDate.parse(best.key),shift.id,shift.alarm,shift.offset);}
  return best;
 }
 static PendingIntent pending(Context c,Next n){
  Intent i=new Intent(c,AlarmReceiver.class).setAction(FIRE);
  if(n!=null)i.putExtra("at",n.at).putExtra("key",n.key).putExtra("title",n.title).putExtra("token",n.token);
  return PendingIntent.getBroadcast(c,42,i,PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);
 }
 public static synchronized void schedule(Context c){
  AlarmManager am=c.getSystemService(AlarmManager.class);am.cancel(pending(c,null));
  Store.preferences(c).edit().remove("scheduledAt").remove("scheduleError").commit();
  if(!allowed(c))return;
  Next n=next(c);if(n==null)return;
  PendingIntent show=PendingIntent.getActivity(c,1,new Intent(c,MainActivity.class),PendingIntent.FLAG_UPDATE_CURRENT|PendingIntent.FLAG_IMMUTABLE);
  try{
   am.setAlarmClock(new AlarmManager.AlarmClockInfo(n.at,show),pending(c,n));
   Store.preferences(c).edit().putLong("scheduledAt",n.at).commit();
  }catch(SecurityException|IllegalStateException e){Store.preferences(c).edit().putString("scheduleError",e.getClass().getSimpleName()).commit();}
 }
 public static void changed(Context c){
  Store.preferences(c).edit().remove("snoozeAt").commit();
  c.stopService(new Intent(c,AlarmService.class));schedule(c);
 }
}
