package com.gursoft.shiftora;
import java.time.*;
public class AlarmRulesTest {
 static int n;
 static void eq(Object a,Object b){ n++; if(!a.equals(b)) throw new AssertionError(a+" != "+b); }
 public static void main(String[] x){
  ZoneId tr=ZoneId.of("Europe/Istanbul"); LocalDate d=LocalDate.of(2026,10,20);
  long now=d.atStartOfDay(tr).toInstant().toEpochMilli();
  eq(AlarmRules.trigger(d,390,0,false,tr,now),-1L);
  eq(AlarmRules.trigger(d,390,0,true,tr,now),d.atTime(6,30).atZone(tr).toInstant().toEpochMilli());
  eq(AlarmRules.trigger(d,390,0,true,tr,now+7*3600000L),-1L);
  eq(AlarmRules.trigger(LocalDate.of(2027,1,1),1410,-1,true,tr,0),LocalDate.of(2026,12,31).atTime(23,30).atZone(tr).toInstant().toEpochMilli());
  eq(AlarmRules.trigger(d,0,-1,true,tr,0),d.minusDays(1).atStartOfDay(tr).toInstant().toEpochMilli());
  ZoneId berlin=ZoneId.of("Europe/Berlin");
  eq(AlarmRules.trigger(LocalDate.of(2026,3,29),150,0,true,berlin,0),ZonedDateTime.of(2026,3,29,3,30,0,0,berlin).toInstant().toEpochMilli());
  eq(AlarmRules.language("auto","tr"),"tr"); eq(AlarmRules.language("auto","de"),"en");
  eq(AlarmRules.language("en","tr"),"en");eq(AlarmRules.language("tr","en"),"tr");
  String occurrence=AlarmRules.occurrence(d,"day",360,0);
  eq(occurrence,AlarmRules.occurrence(d,"day",360,0));
  eq(occurrence.equals(AlarmRules.occurrence(d,"day",420,0)),false);
  eq(occurrence.equals(AlarmRules.occurrence(d.plusDays(1),"day",360,0)),false);
  System.out.println("PASS: "+n+" assertions");
 }
}
