package com.gursoft.shiftora;
import java.time.*;
public final class AlarmRules {
 public static long trigger(LocalDate date,int minutes,int offset,boolean enabled,ZoneId zone,long now){
  if(!enabled)return -1;
  if(minutes<0||minutes>1439||offset< -1||offset>0)throw new IllegalArgumentException("Invalid alarm time");
  long at=date.plusDays(offset).atTime(minutes/60,minutes%60).atZone(zone).toInstant().toEpochMilli();
  return at>now?at:-1;
 }
 public static String occurrence(LocalDate date,String shiftId,int minutes,int offset){return date+"/"+shiftId+"/"+minutes+"/"+offset;}
 public static String language(String setting,String phone){return "tr".equals(setting)||("auto".equals(setting)&&"tr".equals(phone))?"tr":"en";}
}
