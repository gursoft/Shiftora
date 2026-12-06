package com.gursoft.shiftora;
import android.app.*;import android.os.*;import android.content.*;import android.view.*;import android.widget.*;
public class AlarmActivity extends Activity {
 @Override protected void attachBaseContext(Context base){android.content.res.Configuration config=new android.content.res.Configuration(base.getResources().getConfiguration());config.setLocale(L.locale(base));super.attachBaseContext(base.createConfigurationContext(config));}
 private final Handler h=new Handler(Looper.getMainLooper());
 private final Runnable check=new Runnable(){public void run(){if(!Store.preferences(AlarmActivity.this).getBoolean("ringing",false))finish();else h.postDelayed(this,500);}};
 @Override public void onCreate(Bundle b){super.onCreate(b);
  if(Build.VERSION.SDK_INT>=27){setShowWhenLocked(true);setTurnScreenOn(true);}else getWindow().addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED|WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON);
  getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
  LinearLayout outer=Ui.column(this);outer.setBackgroundColor(Ui.BG);Ui.safeInsets(outer);
  LinearLayout body=Ui.column(this);Ui.pad(body,32);body.setGravity(Gravity.CENTER);outer.addView(body,new LinearLayout.LayoutParams(-1,-1));
  ImageView logo=new ImageView(this);logo.setImageResource(R.drawable.ic_logo);body.addView(logo,new LinearLayout.LayoutParams(Ui.dp(this,84),Ui.dp(this,84)));
  Ui.gap(body,32);body.addView(Ui.text(this,"Shiftora",28,Ui.PURPLE,true));Ui.gap(body,16);
  TextClock clock=new TextClock(this);clock.setFormat24Hour("HH:mm");clock.setFormat12Hour("HH:mm");clock.setTextSize(64);clock.setTextColor(Ui.INK);body.addView(clock);
  TextView title=Ui.text(this,Store.preferences(this).getString("ringTitle","Shiftora"),24,Ui.PURPLE,true);title.setGravity(Gravity.CENTER);body.addView(title);Ui.gap(body,40);
  body.addView(Ui.button(this,L.t(this,"Alarmı durdur","Dismiss alarm"),()->command("STOP")),new LinearLayout.LayoutParams(-1,Ui.dp(this,64)));
  body.addView(Ui.button(this,L.t(this,"5 dakika ertele","Snooze 5 minutes"),()->command("SNOOZE")),new LinearLayout.LayoutParams(-1,Ui.dp(this,64)));
  setContentView(outer);
 }
 void command(String s){startService(new Intent(this,AlarmService.class).setAction(s));finish();}
 @Override protected void onResume(){super.onResume();h.post(check);}
 @Override protected void onPause(){h.removeCallbacks(check);super.onPause();}
}
