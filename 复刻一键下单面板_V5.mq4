// 千问复刻一键下单面板复刻V5：标题栏整条可拖动，全尺寸按终端屏幕DPI/96与基准字号联动缩放（纯原生无 DLL），复刻 MTDriver V5.11 全部按钮功能，参数自动保存
#property strict
#property show_inputs
#include "V5_Defines.mqh"
#include "V5_Trade.mqh"
#include "V5_UI.mqh"
#include "V5_Controller.mqh"
// 初始化：计算缩放、恢复参数、解析手数、绘制面板并启动定时器
int OnInit()
  {
   ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true); //开启图表鼠标移动/按键事件通道(标题栏拖动依赖)
   UpdateScale_更新缩放(); //先算缩放再建UI
   LoadParams_读参数(); //输入值+ini恢复运行变量
   ParseLotButtons_解析手数串(); //拆分手数快捷键字符串
   BuildPanel_画面板(); //绘制全部控件
   EventSetTimer(1); //1秒定时器刷盈亏
   return(INIT_SUCCEEDED); //初始化成功
  }
// 反初始化：保存参数、清理界面对象并停止定时器
void OnDeinit(const int reason)
  {
   SaveParams_存参数(); //面板值写回ini
   DeleteAllObjects_删除全部对象(); //清理界面
   EventKillTimer(); //停定时器
  }
// 行情跳动：刷新标题盈亏并检查自动平仓
void OnTick()
  {
   RefreshPnlDisplay_刷新盈亏显示(); //标题带浮动盈亏
   CheckAutoClose_自动平仓检查(); //达标自动平
  }
// 定时每秒：刷新标题盈亏显示
void OnTimer()
  {
   RefreshPnlDisplay_刷新盈亏显示(); //每秒刷标题
  }
// 事件总线
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
// 鼠标移动:标题栏拖动状态机
   if(id == CHARTEVENT_MOUSE_MOVE)
     {
      int mouseX_鼠标X = (int)lparam;
      int mouseY_鼠标Y = (int)dparam; //像素位
      bool inTitleBar_是否在标题栏 = (mouseX_鼠标X >= panelX_当前面板X && mouseX_鼠标X <= panelX_当前面板X + uiPx_获取缩放像素(panelWidth_基准宽) && mouseY_鼠标Y >= panelY_当前面板Y && mouseY_鼠标Y <= panelY_当前面板Y + uiPx_获取缩放像素(22)); //整条判定
      if(!dragging_拖动中 && sparam == "1" && inTitleBar_是否在标题栏) //按下标题栏
        { dragging_拖动中 = true; dragged_拖移过 = false; grabOffsetX_按下偏移X = mouseX_鼠标X - panelX_当前面板X; grabOffsetY_按下偏移Y = mouseY_鼠标Y - panelY_当前面板Y; ChartSetInteger(0, CHART_MOUSE_SCROLL, false); return; } //进入拖动锁滚动
      if(dragging_拖动中 && sparam == "1") //拖动中
        {
         int newX_新面板X = mouseX_鼠标X - grabOffsetX_按下偏移X;
         int newY_新面板Y = mouseY_鼠标Y - grabOffsetY_按下偏移Y; //新位置
         if(newX_新面板X != panelX_当前面板X || newY_新面板Y != panelY_当前面板Y)
           {
            ShiftAll_全部平移(newX_新面板X - panelX_当前面板X, newY_新面板Y - panelY_当前面板Y); //增量平移
            panelX_当前面板X = newX_新面板X;
            panelY_当前面板Y = newY_新面板Y;
            dragged_拖移过 = true;
           }
         return; //完
        }
      if(dragging_拖动中 && sparam != "1") //松手
        { dragging_拖动中 = false; ChartSetInteger(0, CHART_MOUSE_SCROLL, true); return; } //退出恢复滚动
     }
// 对象点击:功能分发
   if(id == CHARTEVENT_OBJECT_CLICK)
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false); //复位按下
      if(dragged_拖移过)
        {
         dragged_拖移过 = false; //拖后首个click是噪声,丢弃
         return;
        }
      if(StringFind(sparam, objPrefix_对象名前缀) != 0)
         return; //非本EA
      string btnKey_控件键 = StringSubstr(sparam, StringLen(objPrefix_对象名前缀)); //取键
      if(btnKey_控件键 == keyPre_键名前缀 + "lot_input" || btnKey_控件键 == keyPre_键名前缀 + "sl_points" || btnKey_控件键 == keyPre_键名前缀 + "tp_points" || btnKey_控件键 == keyPre_键名前缀 + "magic_input" || btnKey_控件键 == keyPre_键名前缀 + "comment_input" || btnKey_控件键 == keyPre_键名前缀 + "auto_amount" || btnKey_控件键 == keyPre_键名前缀 + "breakeven_addon" || btnKey_控件键 == keyPre_键名前缀 + "sell_stop_dist" || btnKey_控件键 == keyPre_键名前缀 + "buy_stop_dist" || btnKey_控件键 == keyPre_键名前缀 + "sell_limit_dist" || btnKey_控件键 == keyPre_键名前缀 + "buy_limit_dist")
         return; //编辑框忽略
      if(btnKey_控件键 == keyPre_键名前缀 + "panel_min")
        {
         minimized_已最小化 = !minimized_已最小化; //折叠
         BuildPanel_画面板();
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "font_plus")
        {
         FontSizeUp_字号增大(); //字号加并重建
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "font_minus")
        {
         FontSizeDown_字号减小(); //字号减并重建
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "help")
        {
         ShowHelp_帮助(); //帮助
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "summary")
        {
         ShowSummary_盈亏汇总(); //汇总
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "history_path")
        {
         DrawHistoryPath_画历史路径(); //路径
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "open_sell")
        {
         OpenMarket_市价开仓(OP_SELL); //空
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "open_buy")
        {
         OpenMarket_市价开仓(OP_BUY); //多
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "sell_stop")
        {
         PlacePending_挂单(OP_SELLSTOP, keyPre_键名前缀 + "sell_stop_dist"); //卖停
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "buy_stop")
        {
         PlacePending_挂单(OP_BUYSTOP, keyPre_键名前缀 + "buy_stop_dist"); //买停
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "sell_limit")
        {
         PlacePending_挂单(OP_SELLLIMIT, keyPre_键名前缀 + "sell_limit_dist"); //卖限
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "buy_limit")
        {
         PlacePending_挂单(OP_BUYLIMIT, keyPre_键名前缀 + "buy_limit_dist"); //买限
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "close_all")
        {
         CloseOrders_带确认平仓(0, false); //平本品种
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "close_buy")
        {
         CloseOrders_带确认平仓(1, false); //平多
         RefreshPnlDisplay_刷新盈亏显示();
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "close_sell")
        {
         CloseOrders_带确认平仓(2, false); //平空
         RefreshPnlDisplay_刷新盈亏显示();
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "close_profit")
        {
         CloseOrders_带确认平仓(3, false); //平盈利
         RefreshPnlDisplay_刷新盈亏显示();
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "close_loss")
        {
         CloseOrders_带确认平仓(4, false); //平亏损
         RefreshPnlDisplay_刷新盈亏显示();
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "close_half")
        {
         CloseFraction_按比例平仓(0.5); //半
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "close_third")
        {
         CloseFraction_按比例平仓(1.0 / 3.0); //1/3
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "close_quarter")
        {
         CloseFraction_按比例平仓(0.25); //1/4
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "close_two_third")
        {
         CloseFraction_按比例平仓(2.0 / 3.0); //2/3
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "account_close")
        {
         CloseOrders_带确认平仓(0, true); //账户清仓
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "account_pending")
        {
         DeletePending_删挂单(true); //账户清挂
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "account_clear_sl")
        {
         ClearSlTp_清止损止盈(0, true); //账户清损
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "account_clear_tp")
        {
         ClearSlTp_清止损止盈(1, true); //账户清盈
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "delete_pending")
        {
         DeletePending_删挂单(false); //本品种删挂
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "delete_sl")
        {
         ClearSlTp_清止损止盈(0, false); //本品种清损
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "delete_tp")
        {
         ClearSlTp_清止损止盈(1, false); //本品种清盈
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "reverse")
        {
         ReverseOrder_反手(); //反手
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "lock")
        {
         LockOrder_锁仓(); //锁
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "unlock")
        {
         UnlockOrder_解锁(); //解锁
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "breakeven")
        {
         BreakEven_保本止损(); //保本
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "auto_toggle")
        {
         rtAutoEnabled_运行期自动开关 = !rtAutoEnabled_运行期自动开关; //自动开关
         autoClosed_自动已执行 = false;
         BuildPanel_画面板();
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "mouse_sl_buy")
        {
         mouseMode_鼠标模式 = 1; //鼠1
         Alert("点图表任意价位=多单止损");
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "mouse_tp_buy")
        {
         mouseMode_鼠标模式 = 2; //鼠2
         Alert("点图表任意价位=多单止盈");
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "mouse_sl_sell")
        {
         mouseMode_鼠标模式 = 3; //鼠3
         Alert("点图表任意价位=空单止损");
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "mouse_tp_sell")
        {
         mouseMode_鼠标模式 = 4; //鼠4
         Alert("点图表任意价位=空单止盈");
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "sl_minus")
        {
         StepPoints_点数步进(keyPre_键名前缀 + "sl_points", -10); //损-
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "sl_plus")
        {
         StepPoints_点数步进(keyPre_键名前缀 + "sl_points", 10); //损+
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "tp_minus")
        {
         StepPoints_点数步进(keyPre_键名前缀 + "tp_points", -10); //盈-
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "tp_plus")
        {
         StepPoints_点数步进(keyPre_键名前缀 + "tp_points", 10); //盈+
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "lot_minus_1")
        {
         StepLots_手数步进(-1); //手-1
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "lot_minus_01")
        {
         StepLots_手数步进(-0.1); //手-0.1
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "lot_minus_001")
        {
         StepLots_手数步进(-0.01); //手-0.01
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "lot_plus_001")
        {
         StepLots_手数步进(0.01); //手+0.01
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "lot_plus_01")
        {
         StepLots_手数步进(0.1); //手+0.1
         return;
        }
      if(btnKey_控件键 == keyPre_键名前缀 + "lot_plus_1")
        {
         StepLots_手数步进(1); //手+1
         return;
        }
      if(StringFind(btnKey_控件键, keyPre_键名前缀 + "preset_lot_") == 0) //手数预设
        {
         int presetIdx_预设序号 = (int)StringToInteger(StringSubstr(btnKey_控件键, StringLen(keyPre_键名前缀 + "preset_lot_"))); //序号
         if(presetIdx_预设序号 >= 0 && presetIdx_预设序号 < 5)
            WriteEdit_写输入框(keyPre_键名前缀 + "lot_input", DoubleToString(lotTable_手数快捷键表[presetIdx_预设序号], 2)); //写入
         return; //完
        }
      return; //未知键忽略
     }
// 图表点击:鼠标设价(原生像素换价,无DLL)
   if(id == CHARTEVENT_CLICK && mouseMode_鼠标模式 > 0 && !dragging_拖动中)
     {
      datetime clickTime_点击时间 = 0;
      double clickPrice_点击价格 = 0;
      int windowIndex_窗口序号 = 0; //接收位
      if(ChartXYToTimePrice(0, (int)lparam, (int)dparam, windowIndex_窗口序号, clickTime_点击时间, clickPrice_点击价格) && clickPrice_点击价格 > 0)
         ApplyMousePrice_鼠标设价应用(clickPrice_点击价格); //换算并应用
     }
  }
// 一键下单面板复刻V5 结束
