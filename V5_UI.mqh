// 界面层：控件构建、面板绘制、对象清理与标题栏拖动平移
#ifndef __V5_UI_MQH__
#define __V5_UI_MQH__
#include "V5_Defines.mqh"
// UI底层:所有坐标尺寸传基准值,内部乘缩放系数
// 建按钮
void BuildButton_建按钮(string btnKey_控件键, string btnText_按钮文字, int baseX_基准X, int baseY_基准Y, int baseW_基准宽, int baseH_基准高, color textColor_文字色, color bgFill_底色, string tooltip_悬停提示)
  {
   string objName_对象名 = objPrefix_对象名前缀 + btnKey_控件键; //对象名
   if(ObjectFind(0, objName_对象名) < 0)
      ObjectCreate(0, objName_对象名, OBJ_BUTTON, 0, 0, 0); //不存在则创建
   ObjectSetInteger(0, objName_对象名, OBJPROP_CORNER, CORNER_LEFT_UPPER); //左上锚点
   ObjectSetInteger(0, objName_对象名, OBJPROP_XDISTANCE, panelX_当前面板X + uiPx_获取缩放像素(baseX_基准X)); //X
   ObjectSetInteger(0, objName_对象名, OBJPROP_YDISTANCE, panelY_当前面板Y + uiPx_获取缩放像素(baseY_基准Y)); //Y
   ObjectSetInteger(0, objName_对象名, OBJPROP_XSIZE, uiPx_获取缩放像素(baseW_基准宽)); //宽
   ObjectSetInteger(0, objName_对象名, OBJPROP_YSIZE, uiPx_获取缩放像素(baseH_基准高)); //高
   ObjectSetInteger(0, objName_对象名, OBJPROP_FONTSIZE, uiFont_获取缩放字号(baseFontSize_基准字号)); //字号取基准磅值
   ObjectSetString(0, objName_对象名, OBJPROP_FONT, "Microsoft YaHei UI"); //中文字体
   ObjectSetInteger(0, objName_对象名, OBJPROP_COLOR, textColor_文字色); //文字色
   ObjectSetInteger(0, objName_对象名, OBJPROP_BGCOLOR, bgFill_底色); //底色
   ObjectSetInteger(0, objName_对象名, OBJPROP_BORDER_COLOR, btnTextColor_按钮文字色); //边框色
   ObjectSetString(0, objName_对象名, OBJPROP_TEXT, btnText_按钮文字); //按钮文字
   ObjectSetString(0, objName_对象名, OBJPROP_TOOLTIP, tooltip_悬停提示); //悬停提示
   ObjectSetInteger(0, objName_对象名, OBJPROP_STATE, false); //复位按下
   ObjectSetInteger(0, objName_对象名, OBJPROP_SELECTABLE, false); //禁选中
   ObjectSetInteger(0, objName_对象名, OBJPROP_HIDDEN, true); //列表隐藏
  }
// 建输入框
void BuildEdit_建输入框(string btnKey_控件键, string btnText_按钮文字, int baseX_基准X, int baseY_基准Y, int baseW_基准宽)
  {
   string objName_对象名 = objPrefix_对象名前缀 + btnKey_控件键; //对象名
   if(ObjectFind(0, objName_对象名) < 0)
      ObjectCreate(0, objName_对象名, OBJ_EDIT, 0, 0, 0); //不存在则创建
   ObjectSetInteger(0, objName_对象名, OBJPROP_CORNER, CORNER_LEFT_UPPER); //左上锚点
   ObjectSetInteger(0, objName_对象名, OBJPROP_XDISTANCE, panelX_当前面板X + uiPx_获取缩放像素(baseX_基准X)); //X
   ObjectSetInteger(0, objName_对象名, OBJPROP_YDISTANCE, panelY_当前面板Y + uiPx_获取缩放像素(baseY_基准Y)); //Y
   ObjectSetInteger(0, objName_对象名, OBJPROP_XSIZE, uiPx_获取缩放像素(baseW_基准宽)); //宽
   ObjectSetInteger(0, objName_对象名, OBJPROP_YSIZE, uiPx_获取缩放像素(11)); //高基准11(再收一档0.85)
   ObjectSetInteger(0, objName_对象名, OBJPROP_FONTSIZE, uiFont_获取缩放字号(baseFontSize_基准字号)); //字号取基准磅值
   ObjectSetString(0, objName_对象名, OBJPROP_FONT, "Microsoft YaHei UI"); //中文字体
   ObjectSetInteger(0, objName_对象名, OBJPROP_COLOR, clrBlack); //黑字
   ObjectSetInteger(0, objName_对象名, OBJPROP_BGCOLOR, editBgColor_编辑背景色); //底色
   ObjectSetInteger(0, objName_对象名, OBJPROP_BORDER_COLOR, btnTextColor_按钮文字色); //边框
   ObjectSetString(0, objName_对象名, OBJPROP_TEXT, btnText_按钮文字); //初值
   ObjectSetInteger(0, objName_对象名, OBJPROP_ALIGN, ALIGN_CENTER); //居中
   ObjectSetInteger(0, objName_对象名, OBJPROP_READONLY, false); //可编辑
   ObjectSetInteger(0, objName_对象名, OBJPROP_SELECTABLE, false); //禁选中
   ObjectSetInteger(0, objName_对象名, OBJPROP_HIDDEN, true); //列表隐藏
  }
// 建标签
void BuildLabel_建标签(string btnKey_控件键, string btnText_按钮文字, int baseX_基准X, int baseY_基准Y, color textColor_文字色)
  {
   string objName_对象名 = objPrefix_对象名前缀 + btnKey_控件键; //对象名
   if(ObjectFind(0, objName_对象名) < 0)
      ObjectCreate(0, objName_对象名, OBJ_LABEL, 0, 0, 0); //不存在则创建
   ObjectSetInteger(0, objName_对象名, OBJPROP_CORNER, CORNER_LEFT_UPPER); //左上锚点
   ObjectSetInteger(0, objName_对象名, OBJPROP_XDISTANCE, panelX_当前面板X + uiPx_获取缩放像素(baseX_基准X)); //X
   ObjectSetInteger(0, objName_对象名, OBJPROP_YDISTANCE, panelY_当前面板Y + uiPx_获取缩放像素(baseY_基准Y)); //Y
   ObjectSetInteger(0, objName_对象名, OBJPROP_FONTSIZE, uiFont_获取缩放字号(baseFontSize_基准字号)); //字号取基准磅值
   ObjectSetString(0, objName_对象名, OBJPROP_FONT, "Microsoft YaHei UI"); //中文字体
   ObjectSetInteger(0, objName_对象名, OBJPROP_COLOR, textColor_文字色); //颜色
   ObjectSetString(0, objName_对象名, OBJPROP_TEXT, btnText_按钮文字); //文字
   ObjectSetInteger(0, objName_对象名, OBJPROP_SELECTABLE, false); //禁选中
   ObjectSetInteger(0, objName_对象名, OBJPROP_HIDDEN, true); //列表隐藏
  }
// 建矩形底
void BuildRect_建矩形底(string btnKey_控件键, int baseX_基准X, int baseY_基准Y, int baseW_基准宽, int baseH_基准高, color bgFill_底色)
  {
   string objName_对象名 = objPrefix_对象名前缀 + btnKey_控件键; //对象名
   if(ObjectFind(0, objName_对象名) < 0)
      ObjectCreate(0, objName_对象名, OBJ_RECTANGLE_LABEL, 0, 0, 0); //不存在则创建
   ObjectSetInteger(0, objName_对象名, OBJPROP_CORNER, CORNER_LEFT_UPPER); //左上锚点
   ObjectSetInteger(0, objName_对象名, OBJPROP_XDISTANCE, panelX_当前面板X + uiPx_获取缩放像素(baseX_基准X)); //X
   ObjectSetInteger(0, objName_对象名, OBJPROP_YDISTANCE, panelY_当前面板Y + uiPx_获取缩放像素(baseY_基准Y)); //Y
   ObjectSetInteger(0, objName_对象名, OBJPROP_XSIZE, uiPx_获取缩放像素(baseW_基准宽)); //宽
   ObjectSetInteger(0, objName_对象名, OBJPROP_YSIZE, uiPx_获取缩放像素(baseH_基准高)); //高
   ObjectSetInteger(0, objName_对象名, OBJPROP_BGCOLOR, bgFill_底色); //底色
   ObjectSetInteger(0, objName_对象名, OBJPROP_BORDER_TYPE, BORDER_FLAT); //平面边框
   ObjectSetInteger(0, objName_对象名, OBJPROP_COLOR, btnTextColor_按钮文字色); //边框色
   ObjectSetInteger(0, objName_对象名, OBJPROP_BACK, false); //前景层
   ObjectSetInteger(0, objName_对象名, OBJPROP_SELECTABLE, false); //禁选中
   ObjectSetInteger(0, objName_对象名, OBJPROP_HIDDEN, true); //列表隐藏
  }
// 删除本EA全部对象
void DeleteAllObjects_删除全部对象()
  {
   int objCount_对象总数 = ObjectsTotal(0, -1, -1); //对象总数
   for(int idxI_循环序号 = objCount_对象总数 - 1; idxI_循环序号 >= 0; idxI_循环序号--) //倒序
     {
      string objName_对象名 = ObjectName(0, idxI_循环序号, -1, -1); //对象名
      if(StringFind(objName_对象名, objPrefix_对象名前缀) == 0)
         ObjectDelete(0, objName_对象名); //前缀命中即删
     }
  }
// 读输入框
string ReadEdit_读输入框(string btnKey_控件键) { return(ObjectGetString(0, objPrefix_对象名前缀 + btnKey_控件键, OBJPROP_TEXT)); } //取文本
// 写输入框
void WriteEdit_写输入框(string btnKey_控件键, string btnText_按钮文字) { ObjectSetString(0, objPrefix_对象名前缀 + btnKey_控件键, OBJPROP_TEXT, btnText_按钮文字); ChartRedraw(); } //写并刷
// 画面板:16行布局,基准240×500,基准字号10
void BuildPanel_画面板()
  {
   UpdateScale_更新缩放(); //重算缩放
   Print(totalScale_总缩放比例);
   DeleteAllObjects_删除全部对象(); //清旧件
   BuildRect_建矩形底(keyPre_键名前缀 + "bg", 0, 0, panelWidth_基准宽, minimized_已最小化 ? 12 : panelHeight_基准高, bgColor_面板背景色); //底色(折叠只留标题条)
   BuildButton_建按钮(keyPre_键名前缀 + "panel_min", (minimized_已最小化) ? "+" : "-", 3, 3, 12, 11, clrWhite, C'55,62,72', "最小化/展开"); //折叠钮在标题行内
   BuildButton_建按钮(keyPre_键名前缀 + "font_plus", "+", 17, 3, 12, 6, clrWhite, C'55,62,72', "增大字号(最高24)"); //标题栏字号加钮(上半格)
   BuildButton_建按钮(keyPre_键名前缀 + "font_minus", "-", 17, 8, 12, 6, clrWhite, C'55,62,72', "减小字号(最低3)"); //标题栏字号减钮(下半格)
   BuildLabel_建标签(keyPre_键名前缀 + "title", titleText_面板标题, 32, 3, titleColor_标题颜色); //标题文字
   if(minimized_已最小化)
     {
      ChartRedraw(); //折叠态到此为止
      return;
     }
   BuildButton_建按钮(keyPre_键名前缀 + "account_close", "清仓", 3, 17, 30, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "平账户全部市价单"); //r1
   BuildButton_建按钮(keyPre_键名前缀 + "account_pending", "清挂单", 34, 17, 30, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "删账户全部挂单"); //r1
   BuildButton_建按钮(keyPre_键名前缀 + "account_clear_sl", "清止损", 65, 17, 30, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "清账户全部止损"); //r1
   BuildButton_建按钮(keyPre_键名前缀 + "account_clear_tp", "清止盈", 95, 17, 30, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "清账户全部止盈"); //r1
   BuildLabel_建标签(keyPre_键名前缀 + "label_auto_amount", "盈利金额>", 3, 31, btnTextColor_按钮文字色); //r2标签
   BuildEdit_建输入框(keyPre_键名前缀 + "auto_amount", DoubleToString(rtAutoAmount_运行期自动阈值, 0), 43, 31, 30); //r2阈值
   BuildLabel_建标签(keyPre_键名前缀 + "label_close", "平仓", 76, 31, btnTextColor_按钮文字色); //r2标签
   BuildButton_建按钮(keyPre_键名前缀 + "auto_toggle", rtAutoEnabled_运行期自动开关 ? "已开" : "启动", 94, 31, 32, 12, rtAutoEnabled_运行期自动开关 ? clrRed : btnTextColor_按钮文字色, btnBgColor_按钮背景色, "盈利超阈值自动全平一次"); //r2开关
   BuildButton_建按钮(keyPre_键名前缀 + "lot_minus_1", "-", 3, 45, 13, 11, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "减1手"); //r3
   BuildButton_建按钮(keyPre_键名前缀 + "lot_minus_01", "-", 17, 45, 13, 11, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "减0.1手"); //r3
   BuildButton_建按钮(keyPre_键名前缀 + "lot_minus_001", "-", 31, 45, 13, 11, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "减0.01手"); //r3
   BuildEdit_建输入框(keyPre_键名前缀 + "lot_input", DoubleToString(rtLots_运行期手数, 2), 47, 45, 37); //r3手数框
   BuildButton_建按钮(keyPre_键名前缀 + "lot_plus_001", "+", 86, 45, 12, 11, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "加0.01手"); //r3
   BuildButton_建按钮(keyPre_键名前缀 + "lot_plus_01", "+", 99, 45, 12, 11, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "加0.1手"); //r3
   BuildButton_建按钮(keyPre_键名前缀 + "lot_plus_1", "+", 114, 45, 12, 11, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "加1手"); //r3
   for(int idxI_循环序号 = 0; idxI_循环序号 < 5; idxI_循环序号++) //r4五个预设手数
      BuildButton_建按钮(keyPre_键名前缀 + "preset_lot_" + IntegerToString(idxI_循环序号), DoubleToString(lotTable_手数快捷键表[idxI_循环序号], 2), 3 + idxI_循环序号 * 26, 59, 23, 11, btnTextColor_按钮文字色, C'55,62,72', "设为下单手数"); //r4
   BuildButton_建按钮(keyPre_键名前缀 + "open_sell", "空", 3, 73, 30, 35, clrWhite, sellColor_空单颜色, "按手数开空"); //r5开空
   BuildLabel_建标签(keyPre_键名前缀 + "label_version", "复刻 V5.11", 51, 84, btnTextColor_按钮文字色); //r5版本
   BuildButton_建按钮(keyPre_键名前缀 + "close_all", "平仓全部", 37, 80, 56, 20, clrWhite, C'105,105,105', "平本品种全部买卖单"); //r5
   BuildButton_建按钮(keyPre_键名前缀 + "open_buy", "多", 98, 73, 30, 35, clrWhite, buyColor_多单颜色, "按手数开多"); //r5开多
   BuildButton_建按钮(keyPre_键名前缀 + "reverse", "反手", 3, 111, 41, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "平本品种后反向开双倍"); //r6
   BuildButton_建按钮(keyPre_键名前缀 + "unlock", "解锁", 45, 111, 41, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "平锁单及等量反向单"); //r6
   BuildButton_建按钮(keyPre_键名前缀 + "lock", "锁", 88, 111, 41, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "反向等量锁仓并清SLTP"); //r6
   BuildLabel_建标签(keyPre_键名前缀 + "label_sl", "止损", 3, 126, btnTextColor_按钮文字色); //r7
   BuildButton_建按钮(keyPre_键名前缀 + "sl_minus", "-", 19, 125, 12, 11, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "止损-10点"); //r7
   BuildEdit_建输入框(keyPre_键名前缀 + "sl_points", IntegerToString(rtSlPoints_运行期止损点), 32, 125, 19); //r7止损框
   BuildButton_建按钮(keyPre_键名前缀 + "sl_plus", "+", 54, 125, 12, 11, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "止损+10点"); //r7
   BuildLabel_建标签(keyPre_键名前缀 + "label_tp", "止盈", 70, 126, btnTextColor_按钮文字色); //r7
   BuildButton_建按钮(keyPre_键名前缀 + "tp_minus", "-", 84, 125, 12, 11, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "止盈-10点"); //r7
   BuildEdit_建输入框(keyPre_键名前缀 + "tp_points", IntegerToString(rtTpPoints_运行期止盈点), 98, 125, 18); //r7止盈框
   BuildButton_建按钮(keyPre_键名前缀 + "tp_plus", "+", 116, 125, 12, 11, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "止盈+10点"); //r7
   BuildLabel_建标签(keyPre_键名前缀 + "label_magic", "Magic", 3, 140, btnTextColor_按钮文字色); //r8
   BuildEdit_建输入框(keyPre_键名前缀 + "magic_input", IntegerToString(rtMagic_运行期魔术号), 27, 139, 27); //r8Magic框
   BuildLabel_建标签(keyPre_键名前缀 + "label_comment", "备", 57, 140, btnTextColor_按钮文字色); //r8
   BuildEdit_建输入框(keyPre_键名前缀 + "comment_input", rtComment_运行期备注, 68, 139, 60); //r8备注框
   BuildButton_建按钮(keyPre_键名前缀 + "close_sell", "平空", 3, 153, 30, 12, clrWhite, sellColor_空单颜色, "平本品种空单"); //r9
   BuildButton_建按钮(keyPre_键名前缀 + "close_loss", "平亏损", 34, 153, 30, 12, clrWhite, sellColor_空单颜色, "平本品种亏损单"); //r9
   BuildButton_建按钮(keyPre_键名前缀 + "close_profit", "平盈利", 65, 153, 30, 12, clrWhite, buyColor_多单颜色, "平本品种盈利单"); //r9
   BuildButton_建按钮(keyPre_键名前缀 + "close_buy", "平多", 95, 153, 30, 12, clrWhite, buyColor_多单颜色, "平本品种多单"); //r9
   BuildButton_建按钮(keyPre_键名前缀 + "close_half", "平1/2", 3, 167, 30, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "平本品种总手数一半"); //r10
   BuildButton_建按钮(keyPre_键名前缀 + "close_third", "平1/3", 34, 167, 30, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "平本品种1/3手数"); //r10
   BuildButton_建按钮(keyPre_键名前缀 + "close_quarter", "平1/4", 65, 167, 30, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "平本品种1/4手数"); //r10
   BuildButton_建按钮(keyPre_键名前缀 + "close_two_third", "平2/3", 95, 167, 30, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "平本品种2/3手数"); //r10
   BuildButton_建按钮(keyPre_键名前缀 + "sell_stop", "sell_stop", 3, 181, 38, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "现价下方挂卖停"); //r11
   BuildEdit_建输入框(keyPre_键名前缀 + "sell_stop_dist", IntegerToString(rtPendingDist_运行期挂单距离), 43, 181, 22); //r11距离
   BuildEdit_建输入框(keyPre_键名前缀 + "buy_stop_dist", IntegerToString(rtPendingDist_运行期挂单距离), 66, 181, 22); //r11距离
   BuildButton_建按钮(keyPre_键名前缀 + "buy_stop", "buy_stop", 89, 181, 38, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "现价上方挂买停"); //r11
   BuildButton_建按钮(keyPre_键名前缀 + "sell_limit", "sell_limit", 3, 196, 38, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "现价上方挂卖限"); //r12
   BuildEdit_建输入框(keyPre_键名前缀 + "sell_limit_dist", IntegerToString(rtPendingDist_运行期挂单距离), 43, 196, 22); //r12距离
   BuildEdit_建输入框(keyPre_键名前缀 + "buy_limit_dist", IntegerToString(rtPendingDist_运行期挂单距离), 66, 196, 22); //r12距离
   BuildButton_建按钮(keyPre_键名前缀 + "buy_limit", "buy_limit", 89, 196, 38, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "现价下方挂买限"); //r12
   BuildButton_建按钮(keyPre_键名前缀 + "delete_pending", "删除挂单", 3, 210, 41, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "删本品种全部挂单"); //r13
   BuildButton_建按钮(keyPre_键名前缀 + "delete_sl", "删除止损", 45, 210, 41, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "清本品种全部止损"); //r13
   BuildButton_建按钮(keyPre_键名前缀 + "delete_tp", "删除止盈", 88, 210, 41, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "清本品种全部止盈"); //r13
   BuildLabel_建标签(keyPre_键名前缀 + "label_mouse", "鼠标", 3, 224, btnTextColor_按钮文字色); //r14
   BuildButton_建按钮(keyPre_键名前缀 + "mouse_sl_buy", "多止损", 22, 224, 25, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "激活后点图设多单SL"); //r14
   BuildButton_建按钮(keyPre_键名前缀 + "mouse_tp_buy", "多止盈", 49, 224, 25, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "激活后点图设多单TP"); //r14
   BuildButton_建按钮(keyPre_键名前缀 + "mouse_sl_sell", "空止损", 76, 224, 25, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "激活后点图设空单SL"); //r14
   BuildButton_建按钮(keyPre_键名前缀 + "mouse_tp_sell", "空止盈", 104, 224, 25, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "激活后点图设空单TP"); //r14
   BuildButton_建按钮(keyPre_键名前缀 + "breakeven", "保本止损", 3, 238, 41, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "按均价±附加点设SL"); //r15
   BuildLabel_建标签(keyPre_键名前缀 + "label_addon", "附加盈利点数=", 45, 239, btnTextColor_按钮文字色); //r15
   BuildEdit_建输入框(keyPre_键名前缀 + "breakeven_addon", IntegerToString(rtBreakevenAdd_运行期保本附加), 100, 238, 27); //r15附加框
   BuildButton_建按钮(keyPre_键名前缀 + "history_path", "显示历史路径", 3, 252, 54, 12, btnTextColor_按钮文字色, btnBgColor_按钮背景色, "画最近已平单开平连线"); //r16
   BuildButton_建按钮(keyPre_键名前缀 + "summary", "汇", 60, 252, 25, 12, clrWhite, C'55,62,72', "本品种持仓与盈亏汇总"); //r16
   ChartRedraw(); //刷新
  }
// 拖动:标题栏整条按住,全对象增量平移
// 全部前缀对象平移(dx,dy像素)
void ShiftAll_全部平移(int shiftDx_X位移, int shiftDy_Y位移)
  {
   if(shiftDx_X位移 == 0 && shiftDy_Y位移 == 0)
      return; //无位移
   int objCount_对象总数 = ObjectsTotal(0, -1, -1); //对象总数
   for(int idxI_循环序号 = objCount_对象总数 - 1; idxI_循环序号 >= 0; idxI_循环序号--) //倒序
     {
      string objName_对象名 = ObjectName(0, idxI_循环序号, -1, -1); //对象名
      if(StringFind(objName_对象名, objPrefix_对象名前缀) != 0)
         continue; //非本EA跳过
      ObjectSetInteger(0, objName_对象名, OBJPROP_XDISTANCE, (int)ObjectGetInteger(0, objName_对象名, OBJPROP_XDISTANCE) + shiftDx_X位移); //X平移
      ObjectSetInteger(0, objName_对象名, OBJPROP_YDISTANCE, (int)ObjectGetInteger(0, objName_对象名, OBJPROP_YDISTANCE) + shiftDy_Y位移); //Y平移
     }
   ChartRedraw(); //即时刷
  }
#endif
// 界面层结束
