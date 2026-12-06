package com.gursoft.shiftora;

import android.content.*;
import org.json.*;
import java.util.*;
import java.time.*;

public final class Store {
 public final android.content.SharedPreferences prefs;
 public final ArrayList<Shift> shifts=new ArrayList<>();
 public final TreeMap<String,String> days=new TreeMap<>();
 public static class Shift {
  public String id,name; public int start,end,color,alarm,offset; public boolean enabled;
  Shift(String id,String name,int start,int end,int color,boolean enabled,int alarm,int offset){this.id=id;this.name=name;this.start=start;this.end=end;this.color=color;this.enabled=enabled;this.alarm=alarm;this.offset=offset;}
 }
 public Store(Context context){
  Context c=context.createDeviceProtectedStorageContext();
  prefs=c.getSharedPreferences("shiftora",Context.MODE_PRIVATE);
  try {
   JSONArray a=new JSONArray(prefs.getString("shifts","[]"));
   for(int i=0;i<a.length();i++){JSONObject o=a.getJSONObject(i); shifts.add(new Shift(o.getString("id"),o.getString("name"),o.getInt("start"),o.getInt("end"),o.getInt("color"),o.getBoolean("enabled"),o.getInt("alarm"),o.optInt("offset",0)));}
   JSONObject d=new JSONObject(prefs.getString("days","{}")); Iterator<String> it=d.keys();while(it.hasNext()){String k=it.next();days.put(k,d.getString(k));}
  }catch(JSONException e){throw new IllegalStateException("Stored shift data could not be read",e);}
  if(!prefs.contains("shifts")){
   shifts.add(new Shift("day","08–16",480,960,0xFF349FEC,true,390,0));
   shifts.add(new Shift("evening","16–00",960,0,0xFF9562CD,true,870,0));
   shifts.add(new Shift("night","00–08",0,480,0xFF5270AD,true,1350,-1));
   shifts.add(new Shift("free","FREE",0,0,0xFF18A67C,false,480,0));
   shifts.add(new Shift("leave",L.t(context,"Yıllık izin","Annual leave"),0,0,0xFFFFB66B,false,480,0)); save();
  }
 }
 public Shift get(String id){for(Shift s:shifts)if(s.id.equals(id))return s; return null;}
 public Shift on(LocalDate date){return get(days.get(date.toString()));}
 public void save(){
  JSONArray a=new JSONArray();JSONObject d=new JSONObject();
  try{for(Shift s:shifts){JSONObject o=new JSONObject();o.put("id",s.id);o.put("name",s.name);o.put("start",s.start);o.put("end",s.end);o.put("color",s.color);o.put("enabled",s.enabled);o.put("alarm",s.alarm);o.put("offset",s.offset);a.put(o);}for(Map.Entry<String,String> e:days.entrySet())d.put(e.getKey(),e.getValue());}
  catch(JSONException e){throw new IllegalStateException(e);}
  if(!prefs.edit().putString("shifts",a.toString()).putString("days",d.toString()).commit())throw new IllegalStateException("Could not save shifts");
 }
 public static android.content.SharedPreferences preferences(Context c){return c.createDeviceProtectedStorageContext().getSharedPreferences("shiftora",Context.MODE_PRIVATE);}
}
