// 控制层：盈亏刷新、自动平仓、历史路径、汇总弹窗、参数持久化与步进操作
#ifndef __V5_CONTROLLER_MQH__
#define __V5_CONTROLLER_MQH__
#include "V5_Defines.mqh"
#include "V5_UI.mqh"
#include "V5_Trade.mqh"
// 刷标题
void RefreshPnlDisplay_刷新盈亏显示()
  {
   if(ObjectFind(0, objPrefix_对象名前缀 + keyPre_键名前缀 + "title") < 0)
      return; //重建间隙跳过
   ObjectSetString(0, objPrefix_对象名前缀 + keyPre_键名前缀 + "title", OBJPROP_TEXT, titleText_面板标题 + " 盈亏:" + DoubleToString(GetSymbolPnl_本品种浮盈亏(), 2)); //更新文字
   ChartRedraw(); //刷
  }
// 自动平仓
void CheckAutoClose_自动平仓检查()
  {
   if(!rtAutoEnabled_运行期自动开关)
      return; //未开跳过
   double threshold_自动阈值 = StringToDouble(ReadEdit_读输入框(keyPre_键名前缀 + "auto_amount")); //阈值
   int orderCount_持仓笔数 = 0; //本品种笔数
   for(int idxI_循环序号 = 0; idxI_循环序号 < OrdersTotal(); idxI_循环序号++)
      if(OrderSelect(idxI_循环序号, SELECT_BY_POS) && OrderType() <= OP_SELL && OrderSymbol() == Symbol())
         orderCount_持仓笔数++; //计数
   if(orderCount_持仓笔数 == 0)
     {
      autoClosed_自动已执行 = false; //空仓复位
      return;
     }
   if(!autoClosed_自动已执行 && GetSymbolPnl_本品种浮盈亏() > threshold_自动阈值)
     {
      CloseSilent_静默平仓(0, false); //达标平一次
      autoClosed_自动已执行 = true;
     }
  }
// 历史路径
void DrawHistoryPath_画历史路径()
  {
   if(historyShown_路径已显示)
     {
      DeletePathObjects_删路径线(); //已显则清
      historyShown_路径已显示 = false;
      return;
     }
   int histIndex_历史序号 = 0; //计数
   for(int idxI_循环序号 = OrdersHistoryTotal() - 1; idxI_循环序号 >= 0 && histIndex_历史序号 < historyPathCount_历史路径笔数; idxI_循环序号--) //倒序历史
     {
      if(!OrderSelect(idxI_循环序号, SELECT_BY_POS, MODE_HISTORY))
         continue; //选单
      if(OrderType() > OP_SELL || OrderSymbol() != Symbol() || OrderCloseTime() == 0)
         continue; //过滤
      string objName_对象名 = objPrefix_对象名前缀 + "path_" + IntegerToString(histIndex_历史序号); //对象名
      ObjectCreate(0, objName_对象名, OBJ_TREND, 0, OrderOpenTime(), OrderOpenPrice(), OrderCloseTime(), OrderClosePrice()); //连线
      ObjectSetInteger(0, objName_对象名, OBJPROP_COLOR, (OrderType() == OP_BUY) ? clrRoyalBlue : clrOrangeRed); //色
      ObjectSetInteger(0, objName_对象名, OBJPROP_RAY, false); //不延伸
      ObjectSetInteger(0, objName_对象名, OBJPROP_SELECTABLE, false); //禁选
      ObjectSetInteger(0, objName_对象名, OBJPROP_HIDDEN, true); //隐藏
      histIndex_历史序号++; //计数
     }
   historyShown_路径已显示 = true; //置标
   ChartRedraw(); //刷
  }
// 删路径线
void DeletePathObjects_删路径线()
  {
   int objCount_对象总数 = ObjectsTotal(0, -1, -1); //总数
   for(int idxI_循环序号 = objCount_对象总数 - 1; idxI_循环序号 >= 0; idxI_循环序号--) //倒序
     {
      string objName_对象名 = ObjectName(0, idxI_循环序号, -1, -1); //名
      if(StringFind(objName_对象名, objPrefix_对象名前缀 + "path_") == 0)
         ObjectDelete(0, objName_对象名); //命中删
     }
   ChartRedraw(); //刷
  }
// 汇总
void ShowSummary_盈亏汇总()
  {
   double buyLots_多单手数 = 0;
   double sellLots_空单手数 = 0;
   double floatingPnl_浮盈亏 = 0;
   int orderCount_持仓笔数 = 0; //统计
   for(int idxI_循环序号 = 0; idxI_循环序号 < OrdersTotal(); idxI_循环序号++) //遍历
     {
      if(!OrderSelect(idxI_循环序号, SELECT_BY_POS))
         continue; //选单
      if(OrderType() > OP_SELL || OrderSymbol() != Symbol())
         continue; //过滤
      orderCount_持仓笔数++; //笔
      floatingPnl_浮盈亏 += OrderProfit() + OrderSwap() + OrderCommission(); //盈亏
      if(OrderType() == OP_BUY)
         buyLots_多单手数 += OrderLots();
      else
         sellLots_空单手数 += OrderLots(); //手数
     }
   MessageBox("品种:" + Symbol() + "\n多:" + DoubleToString(buyLots_多单手数, 2) + "手 空:" + DoubleToString(sellLots_空单手数, 2) + "手\n" + IntegerToString(orderCount_持仓笔数) + "笔 浮动盈亏:" + DoubleToString(floatingPnl_浮盈亏, 2), "盈亏汇总"); //弹窗
  }
// 帮助
void ShowHelp_帮助()
  {
   MessageBox("空/多=按手数市价开仓|挂单四键=距离点挂单\n平空平多平亏损平盈利/平1/2 1/3 1/4 2/3=本品种\n反手=平后反向双倍|锁=等量锁仓|解锁=按Lock配对平\n保本止损=均价±附加点|鼠标四键=点图设价\n账户四键=全账户级|拖动=按住标题栏任意处\n- =折叠|汇=汇总|操作范围受Magic与备注框过滤", "功能说明"); //弹
  }
// 参数持久化(Files\一键下单面板复刻.ini)
// 存
void SaveParams_存参数()
  {
   if(ObjectFind(0, objPrefix_对象名前缀 + keyPre_键名前缀 + "lot_input") < 0)
      return; //界面未建跳过
   int fileHandle_文件句柄 = FileOpen("一键下单面板复刻.ini", FILE_WRITE | FILE_TXT | FILE_ANSI); //打开
   if(fileHandle_文件句柄 < 0)
      return; //失败跳过
   FileWriteString(fileHandle_文件句柄, "lot=" + ReadEdit_读输入框(keyPre_键名前缀 + "lot_input") + "\n"); //手数
   FileWriteString(fileHandle_文件句柄, "sl=" + ReadEdit_读输入框(keyPre_键名前缀 + "sl_points") + "\n"); //止损
   FileWriteString(fileHandle_文件句柄, "tp=" + ReadEdit_读输入框(keyPre_键名前缀 + "tp_points") + "\n"); //止盈
   FileWriteString(fileHandle_文件句柄, "magic=" + ReadEdit_读输入框(keyPre_键名前缀 + "magic_input") + "\n"); //Magic
   FileWriteString(fileHandle_文件句柄, "cmt=" + ReadEdit_读输入框(keyPre_键名前缀 + "comment_input") + "\n"); //备注
   FileWriteString(fileHandle_文件句柄, "n=" + ReadEdit_读输入框(keyPre_键名前缀 + "auto_amount") + "\n"); //阈值
   FileWriteString(fileHandle_文件句柄, "addon=" + ReadEdit_读输入框(keyPre_键名前缀 + "breakeven_addon") + "\n"); //附加
   FileWriteString(fileHandle_文件句柄, "ss=" + ReadEdit_读输入框(keyPre_键名前缀 + "sell_stop_dist") + "\n"); //距离
   FileWriteString(fileHandle_文件句柄, "bs=" + ReadEdit_读输入框(keyPre_键名前缀 + "buy_stop_dist") + "\n"); //距离
   FileWriteString(fileHandle_文件句柄, "slp=" + ReadEdit_读输入框(keyPre_键名前缀 + "sell_limit_dist") + "\n"); //距离
   FileWriteString(fileHandle_文件句柄, "blp=" + ReadEdit_读输入框(keyPre_键名前缀 + "buy_limit_dist") + "\n"); //距离
   FileWriteString(fileHandle_文件句柄, "x=" + IntegerToString(panelX_当前面板X) + "\n"); //面板X
   FileWriteString(fileHandle_文件句柄, "y=" + IntegerToString(panelY_当前面板Y) + "\n"); //面板Y
   FileClose(fileHandle_文件句柄); //关
  }
// 读
void LoadParams_读参数()
  {
   rtLots_运行期手数 = presetLots_预设手数;
   rtSlPoints_运行期止损点 = presetSlPoints_预设止损点数;
   rtTpPoints_运行期止盈点 = presetTpPoints_预设止盈点数;
   rtMagic_运行期魔术号 = presetMagic_预设魔术号;
   rtComment_运行期备注 = presetComment_预设备注;
   rtAutoAmount_运行期自动阈值 = autoCloseAmount_自动平仓金额;
   rtBreakevenAdd_运行期保本附加 = breakevenAddPoints_保本附加点数;
   rtPendingDist_运行期挂单距离 = presetPendingDist_预设挂单距离;
   rtAutoEnabled_运行期自动开关 = autoCloseEnabled_自动平仓启用; //输入值打底
   panelX_当前面板X = presetX_面板初始X;
   panelY_当前面板Y = presetY_面板初始Y; //位置打底
   int fileHandle_文件句柄 = FileOpen("一键下单面板复刻.ini", FILE_READ | FILE_TXT | FILE_ANSI); //打开
   if(fileHandle_文件句柄 < 0)
      return; //无文件用默认
   while(!FileIsEnding(fileHandle_文件句柄)) //逐行
     {
      string lineText_配置行 = FileReadString(fileHandle_文件句柄); //行
      int equalPos_等号位置 = StringFind(lineText_配置行, "="); //分隔位
      if(equalPos_等号位置 < 0)
         continue; //无=跳过
      string configKey_配置键 = StringSubstr(lineText_配置行, 0, equalPos_等号位置); //键
      string value_取值 = StringSubstr(lineText_配置行, equalPos_等号位置 + 1); //值
      if(configKey_配置键 == "lot")
         rtLots_运行期手数 = StringToDouble(value_取值); //手数
      if(configKey_配置键 == "sl")
         rtSlPoints_运行期止损点 = (int)StringToInteger(value_取值); //止损
      if(configKey_配置键 == "tp")
         rtTpPoints_运行期止盈点 = (int)StringToInteger(value_取值); //止盈
      if(configKey_配置键 == "magic")
         rtMagic_运行期魔术号 = (int)StringToInteger(value_取值); //Magic
      if(configKey_配置键 == "cmt")
         rtComment_运行期备注 = value_取值; //备注
      if(configKey_配置键 == "n")
         rtAutoAmount_运行期自动阈值 = StringToDouble(value_取值); //阈值
      if(configKey_配置键 == "addon")
         rtBreakevenAdd_运行期保本附加 = (int)StringToInteger(value_取值); //附加
      if(configKey_配置键 == "ss")
         rtPendingDist_运行期挂单距离 = (int)StringToInteger(value_取值); //距离
      if(configKey_配置键 == "x")
         panelX_当前面板X = (int)StringToInteger(value_取值); //X
      if(configKey_配置键 == "y")
         panelY_当前面板Y = (int)StringToInteger(value_取值); //Y
     }
   FileClose(fileHandle_文件句柄); //关
  }
// 解析手数串
void ParseLotButtons_解析手数串()
  {
   string splitParts_拆分串[]; //拆分值
   int splitCount_拆分数量 = StringSplit(presetLotButtons_预设手数按钮, ',', splitParts_拆分串); //逗号拆
   ArrayResize(lotTable_手数快捷键表, 5); //固定5格
   for(int idxI_循环序号 = 0; idxI_循环序号 < 5; idxI_循环序号++)
      lotTable_手数快捷键表[idxI_循环序号] = (idxI_循环序号 < splitCount_拆分数量) ? StringToDouble(splitParts_拆分串[idxI_循环序号]) : 0; //逐个转
  }
// 点数步进
void StepPoints_点数步进(string btnKey_控件键, int stepPoints_步进点数)
  {
   int value_取值 = GetPoints_面板点数(btnKey_控件键) + stepPoints_步进点数; //加减
   if(value_取值 < 0)
      value_取值 = 0; //负归零
   WriteEdit_写输入框(btnKey_控件键, IntegerToString(value_取值)); //写回
  }
// 手数步进
void StepLots_手数步进(double stepLots_步进手数)
  {
   double value_取值 = StringToDouble(ReadEdit_读输入框(keyPre_键名前缀 + "lot_input")) + stepLots_步进手数; //加减
   double lotStep_手数步长 = SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_STEP); //步长
   double lotMin_最小手数 = SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_MIN); //最小
   if(lotStep_手数步长 > 0)
      value_取值 = MathFloor(value_取值 / lotStep_手数步长 + 0.0000001) * lotStep_手数步长; //对齐
   if(value_取值 < lotMin_最小手数)
      value_取值 = lotMin_最小手数; //托底
   WriteEdit_写输入框(keyPre_键名前缀 + "lot_input", DoubleToString(value_取值, 2)); //写回
  }
// 字号增大:未到24则加1,再重建面板
void FontSizeUp_字号增大()
  {
   if(baseFontSize_基准字号 < 24)
      baseFontSize_基准字号++;
   BuildPanel_画面板();
  }
// 字号减小:未到3则减1,再重建面板
void FontSizeDown_字号减小()
  {
   if(baseFontSize_基准字号 > 3)
      baseFontSize_基准字号--;
   BuildPanel_画面板();
  }
#endif
// 控制层结束
