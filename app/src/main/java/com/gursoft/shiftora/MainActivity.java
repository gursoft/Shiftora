package com.gursoft.shiftora;

import android.Manifest;
import android.app.*;
import android.content.*;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.net.Uri;
import android.os.*;
import android.provider.Settings;
import android.view.*;
import android.widget.*;
import java.time.*;
import java.time.format.*;
import java.util.*;

public class MainActivity extends Activity {
 @Override protected void attachBaseContext(Context base){android.content.res.Configuration config=new android.content.res.Configuration(base.getResources().getConfiguration());config.setLocale(L.locale(base));super.attachBaseContext(base.createConfigurationContext(config));}
 private Store store; private YearMonth month=YearMonth.now();private LocalDate selected=LocalDate.now();
 private int tab=1; private LinearLayout content,root;
 private String t(String tr,String en){return L.t(this,tr,en);}
 @Override public void onCreate(Bundle state){super.onCreate(state);if(state!=null){month=YearMonth.parse(state.getString("month",month.toString()));tab=state.getInt("tab",1);selected=LocalDate.parse(state.getString("selected",selected.toString()));}AlarmService.channel(this);}
 @Override protected void onResume(){super.onResume();store=new Store(this);Alarms.schedule(this);render();if(store.prefs.getBoolean("ringing",false))startActivity(new Intent(this,AlarmActivity.class));}
 @Override public void onSaveInstanceState(Bundle b){b.putString("month",month.toString());b.putInt("tab",tab);b.putString("selected",selected.toString());super.onSaveInstanceState(b);}
 private void render(){
  store=new Store(this);root=Ui.column(this);root.setBackgroundColor(Ui.BG);setContentView(root);Ui.safeInsets(root);
  ScrollView scroll=new ScrollView(this);scroll.setFillViewport(true);scroll.setClipToPadding(false);
  content=Ui.column(this);Ui.pad(content,18);scroll.addView(content);root.addView(scroll,new LinearLayout.LayoutParams(-1,0,1));
  LinearLayout brand=new LinearLayout(this);brand.setGravity(Gravity.CENTER_VERTICAL);
  ImageView logo=new ImageView(this);logo.setImageResource(R.drawable.ic_logo);brand.addView(logo,new LinearLayout.LayoutParams(Ui.dp(this,32),Ui.dp(this,32)));
  TextView name=Ui.text(this,"  SHIFTORA",13,Ui.PURPLE,true);name.setLetterSpacing(.15f);brand.addView(name);content.addView(brand);Ui.gap(content,14);
  String[] titles={t("Özet","Overview"),t("Takvim","Calendar"),t("Vardiyalar","Shifts"),t("Ayarlar","Settings")};
  content.addView(Ui.text(this,titles[tab],34,Ui.PURPLE,true));
  content.addView(Ui.text(this,tab==1?t("Aylık vardiya ve izinlerinizi planlayın","Plan your shifts and days off"):tab==2?t("Vardiyanız, renginiz, alarmınız","Your shift, your color, your alarm"):tab==0?t("Bir sonraki vardiyanıza hazır olun","Ready for your next shift"):t("Shiftora’yı kendinize göre ayarlayın","Make Shiftora your own"),14,Ui.MUTED,false));
  Ui.gap(content,20);
  if(tab==1)calendar();else if(tab==2)shifts();else if(tab==3)settings();else overview();
  Ui.gap(content,20);LinearLayout nav=new LinearLayout(this);Ui.pad(nav,6);nav.setGravity(Gravity.CENTER);nav.setBackground(Ui.bg(Ui.PURPLE,0,Ui.dp(this,28)));
  String[] icons={"◷","▦","☷","⚙"};for(int j=0;j<4;j++){final int index=j;TextView item=Ui.text(this,icons[j]+"\n"+titles[j],13,j==tab?Ui.PURPLE:0xFFE7E0F1,true);item.setGravity(Gravity.CENTER);item.setMinHeight(Ui.dp(this,60));if(j==tab)item.setBackground(Ui.bg(0xFFFCFAFF,0,Ui.dp(this,23)));item.setOnClickListener(v->{tab=index;render();});nav.addView(item,new LinearLayout.LayoutParams(0,-2,1));}
  LinearLayout.LayoutParams np=new LinearLayout.LayoutParams(-1,-2);np.setMargins(Ui.dp(this,16),0,Ui.dp(this,16),Ui.dp(this,12));root.addView(nav,np);
 }
 private void addCard(LinearLayout card){content.addView(card,new LinearLayout.LayoutParams(-1,-2));Ui.gap(content,14);}
 private String date(LocalDate d){return d.format(DateTimeFormatter.ofPattern("d MMMM yyyy",L.locale(this)));}
 private void calendar(){
  LinearLayout header=Ui.card(this),row=new LinearLayout(this);row.setGravity(Gravity.CENTER_VERTICAL);
  LinearLayout label=Ui.column(this);label.addView(Ui.text(this,t("Seçili ay","Selected month"),13,Ui.MUTED,false));
  TextView title=Ui.text(this,month.atDay(1).format(DateTimeFormatter.ofPattern("MMMM yyyy",L.locale(this))),23,Ui.PURPLE,true);title.setOnClickListener(v->new DatePickerDialog(this,(p,y,m,d)->{month=YearMonth.of(y,m+1);render();},month.getYear(),month.getMonthValue()-1,1).show());label.addView(title);row.addView(label,new LinearLayout.LayoutParams(0,-2,1));
  Button prev=Ui.button(this,"‹",()->{month=month.minusMonths(1);render();});prev.setContentDescription(t("Önceki ay","Previous month"));row.addView(prev,new LinearLayout.LayoutParams(Ui.dp(this,48),Ui.dp(this,52)));
  Button next=Ui.button(this,"›",()->{month=month.plusMonths(1);render();});next.setContentDescription(t("Sonraki ay","Next month"));row.addView(next,new LinearLayout.LayoutParams(Ui.dp(this,48),Ui.dp(this,52)));
  header.addView(row);addCard(header);
  LinearLayout cal=Ui.card(this);Ui.pad(cal,5);LinearLayout weekdays=new LinearLayout(this);
  for(int i=1;i<=7;i++){String day=java.time.DayOfWeek.of(i).getDisplayName(java.time.format.TextStyle.SHORT,L.locale(this));TextView v=Ui.text(this,day,12,Ui.INK,true);v.setGravity(Gravity.CENTER);weekdays.addView(v,new LinearLayout.LayoutParams(0,Ui.dp(this,36),1));}cal.addView(weekdays);
  int offset=month.atDay(1).getDayOfWeek().getValue()-1;int rows=(offset+month.lengthOfMonth()+6)/7;
  for(int r=0;r<rows;r++){LinearLayout week=new LinearLayout(this);for(int col=0;col<7;col++){
   int day=r*7+col-offset+1;LinearLayout cell=Ui.column(this);Ui.pad(cell,3);LinearLayout.LayoutParams cp=new LinearLayout.LayoutParams(0,Ui.dp(this,82),1);cp.setMargins(Ui.dp(this,1),Ui.dp(this,2),Ui.dp(this,1),Ui.dp(this,2));week.addView(cell,cp);
   if(day<1||day>month.lengthOfMonth())continue;LocalDate d=month.atDay(day);Store.Shift s=store.on(d);int color=s==null?Ui.MUTED:s.color;
   boolean today=d.equals(LocalDate.now());cell.setBackground(Ui.bg(s==null?0xFFF9F7FC:blend(color),today?color:0xFFE9E3EE,Ui.dp(this,12)));
   LinearLayout number=new LinearLayout(this);TextView num=Ui.text(this,String.valueOf(day),16,color,true);number.addView(num,new LinearLayout.LayoutParams(0,-2,1));if(s!=null&&s.enabled)number.addView(Ui.text(this,"•",14,color,true));cell.addView(number);
   View space=new View(this);cell.addView(space,new LinearLayout.LayoutParams(1,0,1));
   if(s!=null){TextView badge=Ui.text(this,s.name,10,contrast(color),true);badge.setSingleLine(true);badge.setEllipsize(android.text.TextUtils.TruncateAt.END);badge.setGravity(Gravity.CENTER);badge.setPadding(1,Ui.dp(this,7),1,Ui.dp(this,7));badge.setBackground(Ui.bg(color,0,Ui.dp(this,8)));cell.addView(badge,new LinearLayout.LayoutParams(-1,-2));}
   cell.setContentDescription(date(d)+" · "+(s==null?t("Vardiya yok","No shift"):s.name));cell.setOnClickListener(v->{selected=d;assign(d);});cell.setFocusable(true);
  }cal.addView(week);}addCard(cal);
  content.addView(Ui.text(this,t("Güne dokunarak vardiya ekleyin veya değiştirin.","Tap a day to add or change its shift."),12,Ui.MUTED,false));Ui.gap(content,14);alarmCard();
  LinearLayout stats=Ui.card(this);stats.addView(Ui.text(this,t("Bu ay","This month"),18,Ui.PURPLE,true));
  for(Store.Shift s:store.shifts){long count=store.days.entrySet().stream().filter(e->e.getKey().startsWith(month.toString())&&e.getValue().equals(s.id)).count();if(count>0){Ui.gap(stats,8);stats.addView(Ui.text(this,"●  "+s.name+"     "+count+" "+t("gün","days"),15,s.color,true));}}addCard(stats);
 }
 private int blend(int c){return Color.rgb((Color.red(c)+9*250)/10,(Color.green(c)+9*248)/10,(Color.blue(c)+9*253)/10);}
 private int contrast(int c){return .2126*Color.red(c)+.7152*Color.green(c)+.0722*Color.blue(c)>165?0xFF342C3C:Color.WHITE;}
 private void assign(LocalDate d){
  String[] names=new String[store.shifts.size()+1];for(int i=0;i<store.shifts.size();i++){Store.Shift s=store.shifts.get(i);names[i]=s.name+"  ·  "+(s.enabled?L.time(s.alarm):t("Alarm kapalı","Alarm off"));}names[names.length-1]=t("Vardiyayı kaldır","Clear shift");
  new AlertDialog.Builder(this).setTitle(date(d)).setItems(names,(dialog,which)->{if(which==store.shifts.size())store.days.remove(d.toString());else store.days.put(d.toString(),store.shifts.get(which).id);saveChanged();}).setNegativeButton(t("Vazgeç","Cancel"),null).show();
 }
 private void saveChanged(){store.save();Alarms.changed(this);render();}
 private void alarmCard(){
  LinearLayout c=Ui.card(this);c.addView(Ui.text(this,t("Sıradaki alarm","Next alarm"),15,Ui.PURPLE,true));Ui.gap(c,8);Alarms.Next next=Alarms.next(this);
  long scheduled=Store.preferences(this).getLong("scheduledAt",0);
  String message;
  if(!Alarms.allowed(this))message=t("Alarm izni gerekli. Ayarlardan etkinleştirin.","Exact alarm permission required. Enable it in Settings.");
  else if(next==null)message=t("Planlanmış alarm yok","No upcoming alarm");
  else if(scheduled!=next.at)message=t("Alarm kurulamadı. Ayarları kontrol edin.","Alarm could not be scheduled. Check settings.");
  else message=Instant.ofEpochMilli(next.at).atZone(ZoneId.systemDefault()).format(DateTimeFormatter.ofPattern("d MMM · HH:mm",L.locale(this)))+"\n"+next.title;
  c.addView(Ui.text(this,message,19,Ui.INK,true));
  if(!getSystemService(NotificationManager.class).areNotificationsEnabled()){Ui.gap(c,8);c.addView(Ui.text(this,t("Bildirim izni kapalı; alarm kontrolleri için açın.","Notifications are off; enable them for alarm controls."),13,0xFFA44541,false));}
  c.setOnClickListener(v->{tab=3;render();});addCard(c);
 }
 private void overview(){
  alarmCard();LinearLayout c=Ui.card(this);c.addView(Ui.text(this,t("Bugün","Today")+" · "+date(LocalDate.now()),18,Ui.PURPLE,true));Ui.gap(c,12);Store.Shift s=store.on(LocalDate.now());c.addView(Ui.text(this,s==null?t("Vardiya seçilmedi","No shift selected"):s.name,28,s==null?Ui.INK:s.color,true));if(s!=null)c.addView(Ui.text(this,L.time(s.start)+" – "+L.time(s.end),18,Ui.MUTED,false));c.addView(Ui.button(this,t("Bugünü düzenle","Edit today"),()->assign(LocalDate.now())));addCard(c);
  LinearLayout upcoming=Ui.card(this);upcoming.addView(Ui.text(this,t("Gelecek 7 gün","Next 7 days"),18,Ui.PURPLE,true));for(int i=1;i<=7;i++){LocalDate d=LocalDate.now().plusDays(i);Store.Shift sh=store.on(d);Ui.gap(upcoming,12);TextView text=Ui.text(this,date(d)+"  ·  "+(sh==null?"—":sh.name),14,sh==null?Ui.MUTED:sh.color,true);text.setOnClickListener(v->assign(d));upcoming.addView(text);}addCard(upcoming);
 }
 private void shifts(){
  content.addView(Ui.button(this,t("＋ Yeni vardiya","＋ New shift"),()->editShift(null)));Ui.gap(content,12);
  for(Store.Shift s:store.shifts){LinearLayout c=Ui.card(this);c.addView(Ui.text(this,"●  "+s.name,22,s.color,true));Ui.gap(c,8);c.addView(Ui.text(this,L.time(s.start)+" – "+L.time(s.end),16,Ui.INK,false));c.addView(Ui.text(this,s.enabled?t("Alarm: ","Alarm: ")+L.time(s.alarm)+(s.offset<0?t(" · Önceki gün"," · Previous day"):""):t("Alarm kapalı","Alarm off"),14,Ui.MUTED,false));c.addView(Ui.button(this,t("Düzenle","Edit"),()->editShift(s)));addCard(c);}
 }
 private void editShift(Store.Shift existing){
  boolean fresh=existing==null;Store.Shift s=fresh?new Store.Shift(UUID.randomUUID().toString(),"",480,960,0xFF349FEC,true,390,0):existing;
  LinearLayout form=Ui.column(this);Ui.pad(form,20);ScrollView scroll=new ScrollView(this);scroll.addView(form);
  EditText name=new EditText(this);name.setSingleLine(true);name.setHint(t("Vardiya adı","Shift name"));name.setText(s.name);name.setFilters(new android.text.InputFilter[]{new android.text.InputFilter.LengthFilter(32)});form.addView(name);
  int[] times={s.start,s.end,s.alarm};timeField(form,t("Başlama saati","Start time"),times,0);timeField(form,t("Bitiş saati","End time"),times,1);
  Ui.gap(form,10);form.addView(Ui.text(this,t("Renk","Color"),15,Ui.PURPLE,true));
  int[] color={s.color};int[] colors={0xFF349FEC,0xFF18A67C,0xFFFFB66B,0xFF9562CD,0xFF5270AD,0xFFE46D82,0xFF7E8B96,0xFFBA762F};
  LinearLayout palette=new LinearLayout(this);TextView colorInfo=Ui.text(this,"",13,Ui.MUTED,false);
  for(int hex:colors){TextView sw=Ui.text(this,"●",29,hex,true);sw.setGravity(Gravity.CENTER);sw.setContentDescription(String.format("#%06X",hex&0xFFFFFF));sw.setOnClickListener(v->{color[0]=hex;colorInfo.setText(t("Seçili renk: ","Selected color: ")+String.format("#%06X",hex&0xFFFFFF));});palette.addView(sw,new LinearLayout.LayoutParams(0,Ui.dp(this,48),1));}form.addView(palette);form.addView(colorInfo);
  CheckBox enabled=new CheckBox(this);enabled.setText(t("Alarm kur","Set alarm"));enabled.setChecked(s.enabled);form.addView(enabled);
  LinearLayout alarmFields=Ui.column(this);timeField(alarmFields,t("Alarm saati","Alarm time"),times,2);
  CheckBox previous=new CheckBox(this);previous.setText(t("Alarm önceki gün çalsın","Ring on the previous day"));previous.setChecked(s.offset<0);alarmFields.addView(previous);form.addView(alarmFields);alarmFields.setVisibility(s.enabled?View.VISIBLE:View.GONE);enabled.setOnCheckedChangeListener((b,on)->alarmFields.setVisibility(on?View.VISIBLE:View.GONE));
  form.addView(Ui.text(this,t("Değişiklikler bu vardiyanın atandığı günlere uygulanır. FREE ve izin için alarmı kapatabilirsiniz.","Changes apply to every date using this shift. Turn off the alarm for FREE days and leave."),12,Ui.MUTED,false));
  AlertDialog.Builder builder=new AlertDialog.Builder(this).setTitle(fresh?t("Yeni vardiya","New shift"):t("Vardiyayı düzenle","Edit shift")).setView(scroll).setPositiveButton(t("Kaydet","Save"),null).setNegativeButton(t("Vazgeç","Cancel"),null);
  if(!fresh)builder.setNeutralButton(t("Sil","Delete"),(d,w)->new AlertDialog.Builder(this).setTitle(t("Vardiya silinsin mi?","Delete shift?" )).setMessage(t("Bu vardiya takvimdeki tüm günlerden de kaldırılır.","This shift will also be removed from all calendar dates.")).setPositiveButton(t("Sil","Delete"),(dd,ww)->{store.shifts.remove(s);store.days.values().removeIf(id->id.equals(s.id));saveChanged();}).setNegativeButton(t("Vazgeç","Cancel"),null).show());
  AlertDialog dialog=builder.create();dialog.setOnShowListener(x->dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener(v->{String value=name.getText().toString().trim();if(value.isEmpty()){name.setError(t("Ad girin","Enter a name"));return;}s.name=value;s.start=times[0];s.end=times[1];s.alarm=times[2];s.offset=previous.isChecked()?-1:0;s.enabled=enabled.isChecked();s.color=color[0];if(fresh)store.shifts.add(s);saveChanged();dialog.dismiss();}));dialog.show();
 }
 private void timeField(LinearLayout parent,String label,int[] values,int index){Button b=Ui.button(this,label+"  "+L.time(values[index]),()->{});b.setOnClickListener(v->new TimePickerDialog(this,(view,h,m)->{values[index]=h*60+m;b.setText(label+"  "+L.time(values[index]));},values[index]/60,values[index]%60,true).show());parent.addView(b,new LinearLayout.LayoutParams(-1,-2));}
 private void settings(){
  LinearLayout lang=Ui.card(this);lang.addView(Ui.text(this,t("Dil","Language"),19,Ui.PURPLE,true));
  String pref=store.prefs.getString("language","auto");lang.addView(Ui.button(this,pref.equals("auto")?t("Telefon dili (Otomatik)","Phone language (Automatic)"):pref.equals("tr")?"Türkçe":"English",()->{
   String[] labels={t("Telefon dili (Otomatik)","Phone language (Automatic)"),"Türkçe","English"};new AlertDialog.Builder(this).setTitle(t("Dil seçimi","Choose language")).setSingleChoiceItems(labels,pref.equals("auto")?0:pref.equals("tr")?1:2,(d,w)->{store.prefs.edit().putString("language",new String[]{"auto","tr","en"}[w]).commit();d.dismiss();recreate();}).setNegativeButton(t("Vazgeç","Cancel"),null).show();}));addCard(lang);
  LinearLayout perms=Ui.card(this);perms.addView(Ui.text(this,t("Alarm izinleri","Alarm permissions"),19,Ui.PURPLE,true));
  perms.addView(Ui.button(this,(Alarms.allowed(this)?"✓ ":"! ")+t("Alarmlar ve hatırlatıcılar","Alarms & reminders"),()->{if(Build.VERSION.SDK_INT>=31)open(new Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,Uri.parse("package:"+getPackageName())));else toast(t("İzin hazır","Permission ready"));}));
  boolean notifications=getSystemService(NotificationManager.class).areNotificationsEnabled();
  perms.addView(Ui.button(this,(notifications?"✓ ":"! ")+t("Bildirimler","Notifications"),()->{if(Build.VERSION.SDK_INT>=33&&checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS)!=PackageManager.PERMISSION_GRANTED)requestPermissions(new String[]{Manifest.permission.POST_NOTIFICATIONS},20);else open(new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE,getPackageName()));}));
  boolean full=Build.VERSION.SDK_INT<34||getSystemService(NotificationManager.class).canUseFullScreenIntent();
  perms.addView(Ui.button(this,(full?"✓ ":"! ")+t("Tam ekran alarm","Full-screen alarm"),()->{if(Build.VERSION.SDK_INT>=34)open(new Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT,Uri.parse("package:"+getPackageName())));else toast(t("Destekleniyor","Supported"));}));
  perms.addView(Ui.text(this,t("İlk kullanımda bu izinleri açın. Tam ekran izni yoksa alarm bildirimi üzerinden durdurabilir veya erteleyebilirsiniz.","Enable these permissions on first use. Without full-screen access, use the alarm notification to dismiss or snooze."),13,Ui.MUTED,false));addCard(perms);
  LinearLayout test=Ui.card(this);test.addView(Ui.text(this,t("Ses ve deneme","Sound & test"),19,Ui.PURPLE,true));test.addView(Ui.button(this,t("Telefon alarm sesi ve ses seviyesi","Phone alarm sound & volume"),()->open(new Intent(Settings.ACTION_SOUND_SETTINGS))));
  test.addView(Ui.button(this,t("10 saniye sonra test alarmı","Test alarm in 10 seconds"),()->{
   if(!Alarms.allowed(this)||!getSystemService(NotificationManager.class).areNotificationsEnabled()){toast(t("Önce alarm ve bildirim izinlerini açın.","Enable alarm and notification permissions first."));return;}
   store.prefs.edit().putLong("snoozeAt",System.currentTimeMillis()+10000).putString("snoozeTitle",t("Shiftora test alarmı","Shiftora test alarm")).commit();Alarms.schedule(this);toast(t("Test alarmı 10 saniye sonra çalacak.","Test alarm scheduled in 10 seconds."));
  }));addCard(test);
  LinearLayout help=Ui.card(this);help.addView(Ui.text(this,t("Nasıl kullanılır?","How to use"),19,Ui.PURPLE,true));Ui.gap(help,10);
  help.addView(Ui.text(this,t("1. Vardiyalar bölümünde saatleri, renkleri ve alarmları düzenleyin.\n2. Takvimde güne dokunup vardiyayı seçin.\n3. FREE ve izin günlerinde Alarm kur seçeneğini kapatın.\n4. Sıradaki alarm kartından kurulumu kontrol edin.\n\nGece yarısı vardiyaları için Önceki gün seçeneğini kullanın. Vardiya düzenlemek çalan/ertelenmiş alarmı durdurur ve planı yeniler.\n\nAlarm 10 dakika sonra otomatik durur. Telefon kapalıyken veya uygulama zorla durdurulduğunda çalamaz. Zorla durdurduktan sonra uygulamayı yeniden açın. Telefonun alarm sesini ve üretici pil kısıtlamalarını kontrol edin.\n\nAlarmlar Shiftora tarafından çalınır; Saat uygulamasının listesine eklenmez.","1. Edit times, colors and alarms in Shifts.\n2. Tap a calendar date and assign a shift.\n3. Disable Set alarm for FREE days and leave.\n4. Check the Next alarm card.\n\nUse Previous day for midnight shifts. Editing the schedule stops a ringing/snoozed alarm and refreshes the plan.\n\nPlayback stops automatically after 10 minutes. Alarms cannot ring while the phone is powered off or the app is force-stopped. Reopen the app after force stop. Check alarm volume and manufacturer battery restrictions.\n\nAlarms ring through Shiftora; they are not added to the Clock app list."),14,Ui.INK,false));addCard(help);
  content.addView(Ui.text(this,"Shiftora 1.0.0 · "+t("Çevrimdışı vardiya planlayıcı","Offline shift planner"),12,Ui.MUTED,false));
 }
 private void open(Intent i){try{startActivity(i);}catch(ActivityNotFoundException e){toast(t("Bu ayar cihazda bulunamadı.","This setting is unavailable on this device."));}}
 private void toast(String message){Toast.makeText(this,message,Toast.LENGTH_LONG).show();}
 @Override public void onRequestPermissionsResult(int req,String[] permissions,int[] results){super.onRequestPermissionsResult(req,permissions,results);render();}
}
