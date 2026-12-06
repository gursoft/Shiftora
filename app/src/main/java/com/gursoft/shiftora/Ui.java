package com.gursoft.shiftora;
import android.content.*;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.view.*;
import android.widget.*;
public final class Ui {
 public static final int PURPLE=0xFF6B568D,BG=0xFFF6F4F9,INK=0xFF39333F,MUTED=0xFF8C8597;
 public static int dp(Context c,float n){return (int)(n*c.getResources().getDisplayMetrics().density+.5f);}
 public static GradientDrawable bg(int color,int stroke,int radius){GradientDrawable g=new GradientDrawable();g.setColor(color);g.setCornerRadius(radius);if(stroke!=0)g.setStroke(1,stroke);return g;}
 public static TextView text(Context c,String s,int size,int color,boolean bold){TextView v=new TextView(c);v.setText(s);v.setTextSize(size);v.setTextColor(color);if(bold)v.setTypeface(null,Typeface.BOLD);return v;}
 public static LinearLayout column(Context c){LinearLayout v=new LinearLayout(c);v.setOrientation(LinearLayout.VERTICAL);return v;}
 public static Button button(Context c,String s,Runnable run){Button b=new Button(c);b.setText(s);b.setAllCaps(false);b.setTextColor(PURPLE);b.setTextSize(14);b.setOnClickListener(v->run.run());return b;}
 public static void pad(View v,int n){int p=dp(v.getContext(),n);v.setPadding(p,p,p,p);}
 public static void gap(LinearLayout parent,int n){View v=new View(parent.getContext());parent.addView(v,new LinearLayout.LayoutParams(1,dp(parent.getContext(),n)));}
 public static LinearLayout card(Context c){LinearLayout card=column(c);pad(card,16);card.setBackground(bg(0xFFFEFDFF,0xFFE2DDE8,dp(c,24)));return card;}
 public static void safeInsets(View v){v.setOnApplyWindowInsetsListener((view,in)->{view.setPadding(in.getSystemWindowInsetLeft(),in.getSystemWindowInsetTop(),in.getSystemWindowInsetRight(),in.getSystemWindowInsetBottom());return in;});v.requestApplyInsets();}
}
