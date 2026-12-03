// 交易层：归属过滤、市价/挂单开仓、平仓、比例平、锁反手、保本与鼠标设价
#ifndef __V5_TRADE_MQH__
#define __V5_TRADE_MQH__
#include "V5_Defines.mqh"
// 交易底层
// 订单归属过滤(品种+Magic+备注)
bool IsMine_订单归属过滤(string orderSymbol_订单品种, int orderMagic_订单魔术号, string orderComment_订单备注)
  {
   if(orderSymbol_订单品种 != Symbol())
      return(false); //仅本品种
   if(GetRtMagic_面板当前魔术号() != 0 && orderMagic_订单魔术号 != GetRtMagic_面板当前魔术号())
      return(false); //Magic过滤(读面板)
   string commentFilter_备注过滤词 = GetCurrentComment_面板当前备注(); //备注过滤词
   if(commentFilter_备注过滤词 != "" && StringFind(orderComment_订单备注, commentFilter_备注过滤词) < 0)
      return(false); //备注不符
   return(true); //通过
  }
// 面板当前Magic(运行变量以框为准)
int GetRtMagic_面板当前魔术号() { return((int)StringToInteger(ReadEdit_读输入框(keyPre_键名前缀 + "magic_input"))); } //读Magic框
// 面板当前备注
string GetCurrentComment_面板当前备注() { return(ReadEdit_读输入框(keyPre_键名前缀 + "comment_input")); } //读备注框
// 面板当前手数
double GetCurrentLots_面板当前手数()
  {
   double value_取值 = StringToDouble(ReadEdit_读输入框(keyPre_键名前缀 + "lot_input")); //读手数框
   double lotStep_手数步长 = SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_STEP); //手数步长
   double lotMin_最小手数 = SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_MIN); //最小手数
   if(lotStep_手数步长 > 0)
      value_取值 = MathFloor(value_取值 / lotStep_手数步长 + 0.0000001) * lotStep_手数步长; //向下对齐步长
   if(value_取值 < lotMin_最小手数)
      value_取值 = lotMin_最小手数; //不低于最小
   return(value_取值); //返回
  }
// 面板止损止盈点数
int GetPoints_面板点数(string btnKey_控件键) { return((int)StringToInteger(ReadEdit_读输入框(btnKey_控件键))); } //读点数框
// 市价开仓
void OpenMarket_市价开仓(int orderType_订单类型)
  {
   if(!IsTradeAllowed())
     {
      Alert("交易被禁止"); //权限检查
      return;
     }
   RefreshRates(); //刷报价
   double orderLots_下单手数 = GetCurrentLots_面板当前手数(); //手数
   double orderPrice_下单价 = (orderType_订单类型 == OP_BUY) ? Ask : Bid; //入价
   double slPrice_止损价 = 0;
   double tpPrice_止盈价 = 0; //SLTP
   int slPoints_止损点数 = GetPoints_面板点数(keyPre_键名前缀 + "sl_points");
   int tpPoints_止盈点数 = GetPoints_面板点数(keyPre_键名前缀 + "tp_points"); //点数
   if(slPoints_止损点数 > 0)
      slPrice_止损价 = (orderType_订单类型 == OP_BUY) ? orderPrice_下单价 - slPoints_止损点数 * Point : orderPrice_下单价 + slPoints_止损点数 * Point; //算SL
   if(tpPoints_止盈点数 > 0)
      tpPrice_止盈价 = (orderType_订单类型 == OP_BUY) ? orderPrice_下单价 + tpPoints_止盈点数 * Point : orderPrice_下单价 - tpPoints_止盈点数 * Point; //算TP
   slPrice_止损价 = NormalizeDouble(slPrice_止损价, Digits());
   tpPrice_止盈价 = NormalizeDouble(tpPrice_止盈价, Digits()); //规整
   int ticket_订单票号 = OrderSend(Symbol(), orderType_订单类型, orderLots_下单手数, orderPrice_下单价, 20, slPrice_止损价, tpPrice_止盈价, GetCurrentComment_面板当前备注(), GetRtMagic_面板当前魔术号(), 0, (orderType_订单类型 == OP_BUY) ? clrDodgerBlue : clrOrange); //下单
   if(ticket_订单票号 < 0)
      Alert("开仓失败 code=", GetLastError()); //报错
  }
// 挂单
void PlacePending_挂单(int orderType_订单类型, string btnKey_控件键)
  {
   if(!IsTradeAllowed())
     {
      Alert("交易被禁止"); //权限
      return;
     }
   RefreshRates(); //刷报价
   double orderLots_下单手数 = GetCurrentLots_面板当前手数(); //手数
   int pendingDist_挂单距离 = GetPoints_面板点数(btnKey_控件键); //距离
   double orderPrice_下单价 = 0; //价格
   if(orderType_订单类型 == OP_BUYLIMIT)
      orderPrice_下单价 = Ask - pendingDist_挂单距离 * Point; //买限挂下方
   if(orderType_订单类型 == OP_BUYSTOP)
      orderPrice_下单价 = Ask + pendingDist_挂单距离 * Point; //买停挂上方
   if(orderType_订单类型 == OP_SELLLIMIT)
      orderPrice_下单价 = Bid + pendingDist_挂单距离 * Point; //卖限挂上方
   if(orderType_订单类型 == OP_SELLSTOP)
      orderPrice_下单价 = Bid - pendingDist_挂单距离 * Point; //卖停挂下方
   orderPrice_下单价 = NormalizeDouble(orderPrice_下单价, Digits()); //规整
   int ticket_订单票号 = OrderSend(Symbol(), orderType_订单类型, orderLots_下单手数, orderPrice_下单价, 20, 0, 0, GetCurrentComment_面板当前备注(), GetRtMagic_面板当前魔术号(), 0, clrGray); //挂单
   if(ticket_订单票号 < 0)
      Alert("挂单失败 code=", GetLastError()); //报错
  }
// 静默平仓(mode:0全部 1多 2空 3盈 4亏;acc=账户级)
void CloseSilent_静默平仓(int closeMode_平仓模式, bool accountScope_账户级)
  {
   for(int idxI_循环序号 = OrdersTotal() - 1; idxI_循环序号 >= 0; idxI_循环序号--) //倒序
     {
      if(!OrderSelect(idxI_循环序号, SELECT_BY_POS))
         continue; //选单
      if(OrderType() > OP_SELL)
         continue; //只市价
      if(!accountScope_账户级 && !IsMine_订单归属过滤(OrderSymbol(), OrderMagicNumber(), OrderComment()))
         continue; //过滤
      double floatingPnl_浮盈亏 = OrderProfit() + OrderSwap() + OrderCommission(); //浮盈亏
      if(closeMode_平仓模式 == 1 && OrderType() != OP_BUY)
         continue; //多
      if(closeMode_平仓模式 == 2 && OrderType() != OP_SELL)
         continue; //空
      if(closeMode_平仓模式 == 3 && floatingPnl_浮盈亏 <= 0)
         continue; //盈
      if(closeMode_平仓模式 == 4 && floatingPnl_浮盈亏 >= 0)
         continue; //亏
      RefreshRates(); //刷价
      double closePrice_平价的 = (OrderType() == OP_BUY) ? Bid : Ask; //平价的
      if(!OrderClose(OrderTicket(), OrderLots(), closePrice_平价的, 20, clrYellow))
         Print("平仓失败 ", GetLastError()); //执行
     }
  }
// 带确认平仓
void CloseOrders_带确认平仓(int closeMode_平仓模式, bool accountScope_账户级)
  {
   if(closeNeedConfirm_平仓需要确认 && MessageBox("确认执行平仓操作?", "确认") != IDYES)
      return; //确认
   CloseSilent_静默平仓(closeMode_平仓模式, accountScope_账户级); //执行
  }
// 比例平本品种
void CloseFraction_按比例平仓(double fraction_平仓比例)
  {
   double totalLots_总手数 = 0; //总手数
   for(int idxI_循环序号 = 0; idxI_循环序号 < OrdersTotal(); idxI_循环序号++) //统计
     {
      if(!OrderSelect(idxI_循环序号, SELECT_BY_POS))
         continue; //选单
      if(OrderType() > OP_SELL)
         continue; //市价
      if(!IsMine_订单归属过滤(OrderSymbol(), OrderMagicNumber(), OrderComment()))
         continue; //过滤
      totalLots_总手数 += OrderLots(); //累加
     }
   double needLots_目标量 = totalLots_总手数 * fraction_平仓比例; //目标量
   if(needLots_目标量 <= 0)
      return; //无目标
   double lotStep_手数步长 = SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_STEP); //步长
   if(lotStep_手数步长 <= 0)
      lotStep_手数步长 = 0.01; //兜底
   if(closeNeedConfirm_平仓需要确认 && MessageBox("确认按比例平仓?", "确认") != IDYES)
      return; //确认
   for(int idxJ_循环序号 = OrdersTotal() - 1; idxJ_循环序号 >= 0 && needLots_目标量 >= lotStep_手数步长 * 0.5; idxJ_循环序号--) //倒序削
     {
      if(!OrderSelect(idxJ_循环序号, SELECT_BY_POS))
         continue; //选单
      if(OrderType() > OP_SELL)
         continue; //市价
      if(!IsMine_订单归属过滤(OrderSymbol(), OrderMagicNumber(), OrderComment()))
         continue; //过滤
      double cutLots_平仓量 = MathMin(OrderLots(), MathFloor(needLots_目标量 / lotStep_手数步长) * lotStep_手数步长); //削量
      if(cutLots_平仓量 < lotStep_手数步长)
         cutLots_平仓量 = OrderLots(); //尾量全平该单
      RefreshRates(); //刷价
      double closePrice_平价的 = (OrderType() == OP_BUY) ? Bid : Ask; //平价的
      if(!OrderClose(OrderTicket(), cutLots_平仓量, closePrice_平价的, 20, clrYellow))
         Print("比例平失败 ", GetLastError()); //执行
      needLots_目标量 -= cutLots_平仓量; //扣减
     }
  }
// 清SL/TP(which 0损 1盈 2双;acc账户级)
void ClearSlTp_清止损止盈(int sltpWhich_清损盈标记, bool accountScope_账户级)
  {
   for(int idxI_循环序号 = OrdersTotal() - 1; idxI_循环序号 >= 0; idxI_循环序号--) //倒序
     {
      if(!OrderSelect(idxI_循环序号, SELECT_BY_POS))
         continue; //选单
      if(OrderType() > OP_SELL)
         continue; //市价
      if(!accountScope_账户级 && !IsMine_订单归属过滤(OrderSymbol(), OrderMagicNumber(), OrderComment()))
         continue; //过滤
      double slPrice_止损价 = OrderStopLoss();
      double tpPrice_止盈价 = OrderTakeProfit(); //原值
      if(sltpWhich_清损盈标记 == 0 || sltpWhich_清损盈标记 == 2)
         slPrice_止损价 = 0; //清损
      if(sltpWhich_清损盈标记 == 1 || sltpWhich_清损盈标记 == 2)
         tpPrice_止盈价 = 0; //清盈
      if(slPrice_止损价 == OrderStopLoss() && tpPrice_止盈价 == OrderTakeProfit())
         continue; //无变化
      if(!OrderModify(OrderTicket(), OrderOpenPrice(), slPrice_止损价, tpPrice_止盈价, 0, clrYellow))
         Print("清SLTP失败 ", GetLastError()); //改单
     }
  }
// 删挂单
void DeletePending_删挂单(bool accountScope_账户级)
  {
   if(accountScope_账户级 && closeNeedConfirm_平仓需要确认 && MessageBox("确认清账户全部挂单?", "确认") != IDYES)
      return; //确认
   for(int idxI_循环序号 = OrdersTotal() - 1; idxI_循环序号 >= 0; idxI_循环序号--) //倒序
     {
      if(!OrderSelect(idxI_循环序号, SELECT_BY_POS))
         continue; //选单
      if(OrderType() <= OP_SELL)
         continue; //只挂单
      if(!accountScope_账户级 && !IsMine_订单归属过滤(OrderSymbol(), OrderMagicNumber(), OrderComment()))
         continue; //过滤
      if(!OrderDelete(OrderTicket(), clrGray))
         Print("删挂单失败 ", GetLastError()); //删除
     }
  }
// 保本止损
void BreakEven_保本止损()
  {
   double buyLots_多单手数 = 0;
   double buyAmount_多累计金额 = 0;
   double sellLots_空单手数 = 0;
   double sellAmount_空累计金额 = 0; //多空手数价和
   for(int idxI_循环序号 = 0; idxI_循环序号 < OrdersTotal(); idxI_循环序号++) //统计均价
     {
      if(!OrderSelect(idxI_循环序号, SELECT_BY_POS))
         continue; //选单
      if(OrderType() > OP_SELL)
         continue; //市价
      if(!IsMine_订单归属过滤(OrderSymbol(), OrderMagicNumber(), OrderComment()))
         continue; //过滤
      if(OrderType() == OP_BUY)
        {
         buyLots_多单手数 += OrderLots(); //多累计
         buyAmount_多累计金额 += OrderOpenPrice() * OrderLots();
        }
      else
        {
         sellLots_空单手数 += OrderLots(); //空累计
         sellAmount_空累计金额 += OrderOpenPrice() * OrderLots();
        }
     }
   double avgBuy_多均价 = (buyLots_多单手数 > 0) ? buyAmount_多累计金额 / buyLots_多单手数 : 0; //多均价
   double avgSell_空均价 = (sellLots_空单手数 > 0) ? sellAmount_空累计金额 / sellLots_空单手数 : 0; //空均价
   int addPoints_附加点 = GetPoints_面板点数(keyPre_键名前缀 + "breakeven_addon"); //附加点
   for(int idxJ_循环序号 = OrdersTotal() - 1; idxJ_循环序号 >= 0; idxJ_循环序号--) //逐单设SL
     {
      if(!OrderSelect(idxJ_循环序号, SELECT_BY_POS))
         continue; //选单
      if(OrderType() > OP_SELL)
         continue; //市价
      if(!IsMine_订单归属过滤(OrderSymbol(), OrderMagicNumber(), OrderComment()))
         continue; //过滤
      double newSl_新止损 = 0; //新SL
      if(OrderType() == OP_BUY && avgBuy_多均价 > 0)
         newSl_新止损 = NormalizeDouble(avgBuy_多均价 + addPoints_附加点 * Point, Digits()); //多保本+点
      if(OrderType() == OP_SELL && avgSell_空均价 > 0)
         newSl_新止损 = NormalizeDouble(avgSell_空均价 - addPoints_附加点 * Point, Digits()); //空保本-点
      if(newSl_新止损 <= 0)
         continue; //无均价跳过
      if(!OrderModify(OrderTicket(), OrderOpenPrice(), newSl_新止损, OrderTakeProfit(), 0, clrLime))
         Print("保本失败 ", GetLastError()); //改单
     }
  }
// 反手
void ReverseOrder_反手()
  {
   if(reverseNeedConfirm_反手需要确认 && MessageBox("确认反手?平本品种全部单后反向开双倍", "确认") != IDYES)
      return; //确认
   double buyLots_多单手数 = 0;
   double sellLots_空单手数 = 0; //多空手数
   for(int idxI_循环序号 = 0; idxI_循环序号 < OrdersTotal(); idxI_循环序号++) //统计
     {
      if(!OrderSelect(idxI_循环序号, SELECT_BY_POS))
         continue; //选单
      if(OrderType() > OP_SELL)
         continue; //市价
      if(!IsMine_订单归属过滤(OrderSymbol(), OrderMagicNumber(), OrderComment()))
         continue; //过滤
      if(OrderType() == OP_BUY)
         buyLots_多单手数 += OrderLots();
      else
         sellLots_空单手数 += OrderLots(); //累计
     }
   CloseSilent_静默平仓(0, false); //静默平本品种
   double lotMin_最小手数 = SymbolInfoDouble(Symbol(), SYMBOL_VOLUME_MIN); //最小手数
   RefreshRates(); //刷价
   if(buyLots_多单手数 > 0) //原多开双倍空
     {
      double orderLots_下单手数 = MathFloor(buyLots_多单手数 * 2 / 0.01) * 0.01; //双倍
      if(orderLots_下单手数 >= lotMin_最小手数 && OrderSend(Symbol(), OP_SELL, orderLots_下单手数, Bid, 20, 0, 0, reverseComment_反手注释, GetRtMagic_面板当前魔术号(), 0, clrOrange) < 0)
         Alert("反手开空失败 ", GetLastError()); //开
     }
   if(sellLots_空单手数 > 0) //原空开双倍多
     {
      double orderLots2_反手手数 = MathFloor(sellLots_空单手数 * 2 / 0.01) * 0.01; //双倍
      if(orderLots2_反手手数 >= lotMin_最小手数 && OrderSend(Symbol(), OP_BUY, orderLots2_反手手数, Ask, 20, 0, 0, reverseComment_反手注释, GetRtMagic_面板当前魔术号(), 0, clrDodgerBlue) < 0)
         Alert("反手开多失败 ", GetLastError()); //开
     }
  }
// 锁仓
void LockOrder_锁仓()
  {
   if(lockNeedConfirm_锁仓需要确认 && MessageBox("确认锁仓?反向开等量锁单并清原单SLTP", "确认") != IDYES)
      return; //确认
   double buyLots_多单手数 = 0;
   double sellLots_空单手数 = 0; //多空手数
   for(int idxI_循环序号 = 0; idxI_循环序号 < OrdersTotal(); idxI_循环序号++) //统计
     {
      if(!OrderSelect(idxI_循环序号, SELECT_BY_POS))
         continue; //选单
      if(OrderType() > OP_SELL)
         continue; //市价
      if(!IsMine_订单归属过滤(OrderSymbol(), OrderMagicNumber(), OrderComment()))
         continue; //过滤
      if(OrderType() == OP_BUY)
         buyLots_多单手数 += OrderLots();
      else
         sellLots_空单手数 += OrderLots(); //累计
     }
   RefreshRates(); //刷价
   if(buyLots_多单手数 > 0 && OrderSend(Symbol(), OP_SELL, MathFloor(buyLots_多单手数 / 0.01) * 0.01, Bid, 20, 0, 0, lockComment_锁单注释, GetRtMagic_面板当前魔术号(), 0, clrOrange) < 0)
      Alert("锁空失败 ", GetLastError()); //锁多
   if(sellLots_空单手数 > 0 && OrderSend(Symbol(), OP_BUY, MathFloor(sellLots_空单手数 / 0.01) * 0.01, Ask, 20, 0, 0, lockComment_锁单注释, GetRtMagic_面板当前魔术号(), 0, clrDodgerBlue) < 0)
      Alert("锁多失败 ", GetLastError()); //锁空
   ClearSlTp_清止损止盈(2, false); //清原单SLTP
  }
// 解锁:按锁单注释配对平掉
void UnlockOrder_解锁()
  {
   for(int idxI_循环序号 = OrdersTotal() - 1; idxI_循环序号 >= 0; idxI_循环序号--) //找锁单
     {
      if(!OrderSelect(idxI_循环序号, SELECT_BY_POS))
         continue; //选单
      if(OrderType() > OP_SELL || OrderSymbol() != Symbol())
         continue; //市价本品种
      if(StringFind(OrderComment(), lockComment_锁单注释) < 0)
         continue; //非锁单
      double needLots_目标量 = OrderLots(); //配对手数
      int lockType_锁单类型 = OrderType(); //锁类型
      int ticket_订单票号 = OrderTicket(); //锁票号
      double lockLots_锁量暂存 = needLots_目标量; //锁量暂存
      for(int idxJ_循环序号 = OrdersTotal() - 1; idxJ_循环序号 >= 0 && needLots_目标量 > 0.0000001; idxJ_循环序号--) //找反向原单
        {
         if(!OrderSelect(idxJ_循环序号, SELECT_BY_POS))
            continue; //选单
         if(OrderType() > OP_SELL || OrderSymbol() != Symbol())
            continue; //市价本品种
         if(OrderType() >= lockType_锁单类型)
            continue; //须反向(买<卖故反向=类型小)
         if(StringFind(OrderComment(), lockComment_锁单注释) >= 0)
            continue; //排除锁单
         double cutLots_平仓量 = MathMin(OrderLots(), needLots_目标量); //配对量
         RefreshRates(); //刷价
         if(!OrderClose(OrderTicket(), cutLots_平仓量, (OrderType() == OP_BUY) ? Bid : Ask, 20, clrYellow))
            Print("解锁原单失败 ", GetLastError()); //平原
         needLots_目标量 -= cutLots_平仓量; //扣
        }
      RefreshRates(); //刷价
      if(!OrderClose(ticket_订单票号, lockLots_锁量暂存, (lockType_锁单类型 == OP_BUY) ? Bid : Ask, 20, clrYellow))
         Print("解锁锁单失败 ", GetLastError()); //平锁
     }
  }
// 鼠标设价应用
void ApplyMousePrice_鼠标设价应用(double clickPrice_点击价格)
  {
   for(int idxI_循环序号 = OrdersTotal() - 1; idxI_循环序号 >= 0; idxI_循环序号--) //遍历
     {
      if(!OrderSelect(idxI_循环序号, SELECT_BY_POS))
         continue; //选单
      if(OrderType() > OP_SELL)
         continue; //市价
      if(!IsMine_订单归属过滤(OrderSymbol(), OrderMagicNumber(), OrderComment()))
         continue; //过滤
      double slPrice_止损价 = OrderStopLoss();
      double tpPrice_止盈价 = OrderTakeProfit(); //原值
      bool isBuy_是否多单 = (OrderType() == OP_BUY); //方向
      if(mouseMode_鼠标模式 == 1 && isBuy_是否多单)
         slPrice_止损价 = NormalizeDouble(clickPrice_点击价格, Digits()); //多SL
      if(mouseMode_鼠标模式 == 2 && isBuy_是否多单)
         tpPrice_止盈价 = NormalizeDouble(clickPrice_点击价格, Digits()); //多TP
      if(mouseMode_鼠标模式 == 3 && !isBuy_是否多单)
         slPrice_止损价 = NormalizeDouble(clickPrice_点击价格, Digits()); //空SL
      if(mouseMode_鼠标模式 == 4 && !isBuy_是否多单)
         tpPrice_止盈价 = NormalizeDouble(clickPrice_点击价格, Digits()); //空TP
      if(mouseMode_鼠标模式 >= 1 && mouseMode_鼠标模式 <= 4 && (slPrice_止损价 != OrderStopLoss() || tpPrice_止盈价 != OrderTakeProfit())) //有变化才改
         if(!OrderModify(OrderTicket(), OrderOpenPrice(), slPrice_止损价, tpPrice_止盈价, 0, clrAqua))
            Print("鼠标设价失败 ", GetLastError()); //改
     }
   mouseMode_鼠标模式 = 0; //退出模式
  }
// 本品种浮盈亏
double GetSymbolPnl_本品种浮盈亏()
  {
   double floatingPnl_浮盈亏 = 0; //累计
   for(int idxI_循环序号 = 0; idxI_循环序号 < OrdersTotal(); idxI_循环序号++) //遍历
     {
      if(!OrderSelect(idxI_循环序号, SELECT_BY_POS))
         continue; //选单
      if(OrderType() > OP_SELL || OrderSymbol() != Symbol())
         continue; //过滤
      floatingPnl_浮盈亏 += OrderProfit() + OrderSwap() + OrderCommission(); //累加
     }
   return(floatingPnl_浮盈亏); //返回
  }
#endif
// 交易层结束
