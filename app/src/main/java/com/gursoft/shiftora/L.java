package com.gursoft.shiftora;
import android.content.*;
import android.content.res.Resources;
import java.util.*;
public final class L {
 public static Locale locale(Context c){return Locale.forLanguageTag(AlarmRules.language(Store.preferences(c).getString("language","auto"),Resources.getSystem().getConfiguration().getLocales().get(0).getLanguage()));}
 public static String t(Context c,String tr,String en){return locale(c).getLanguage().equals("tr")?tr:en;}
 public static String time(int m){return String.format(Locale.ROOT,"%02d:%02d",m/60,m%60);}
}
