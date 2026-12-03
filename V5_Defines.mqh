// 定义层：输入参数、全局状态与 DPI/字号缩放工具（纯原生无 DLL）
#ifndef __V5_DEFINES_MQH__
#define __V5_DEFINES_MQH__
// 输入参数(对照原版参数表)
input string titleText_面板标题 = "一键下单"; //面板标题
input double presetLots_预设手数 = 0.5; //初始下单手数
input int presetSlPoints_预设止损点数 = 0; //初始止损点数(0不设)
input int presetTpPoints_预设止盈点数 = 30; //初始止盈点数(0不设)
input int presetPendingDist_预设挂单距离 = 300; //挂单默认距离点数
input int presetMagic_预设魔术号 = 0; //初始魔术号(0=不过滤)
input string presetComment_预设备注 = ""; //初始订单备注(非空=按备注过滤操作)
input string presetLotButtons_预设手数按钮 = "0.01,0.1,0.5,1,5"; //五个手数快捷键,逗号分隔
input int breakevenAddPoints_保本附加点数 = 5; //保本止损附加盈利点数
input double autoCloseAmount_自动平仓金额 = 1; //本品种总盈利超此金额自动全平,只执行一次
input bool autoCloseEnabled_自动平仓启用 = false; //盈利自动平仓开关
input bool closeNeedConfirm_平仓需要确认 = true; //平仓/清仓类操作弹窗确认
input bool reverseNeedConfirm_反手需要确认 = true; //反手弹窗确认
input bool lockNeedConfirm_锁仓需要确认 = true; //锁仓弹窗确认
input string reverseComment_反手注释 = "Reversed"; //反手新单备注
input string lockComment_锁单注释 = "Lock"; //锁单备注(解锁按此识别)
input int historyPathCount_历史路径笔数 = 50; //显示历史路径:最近N笔已平仓
input int presetX_面板初始X = 20; //面板初始X坐标
input int presetY_面板初始Y = 30; //面板初始Y坐标
input color bgColor_面板背景色 = C'36,43,51'; //面板底色
input color btnTextColor_按钮文字色 = C'176,196,222'; //普通按钮文字色
input color btnBgColor_按钮背景色 = C'0,0,0'; //普通按钮底色
input color editBgColor_编辑背景色 = C'176,196,222'; //输入框底色
input color buyColor_多单颜色 = clrRed; //多头按钮底色
input color sellColor_空单颜色 = C'0,128,0'; //空头按钮底色
input color titleColor_标题颜色 = clrYellow; //标题文字色
// 全局变量
string objPrefix_对象名前缀 = "RFD_"; //对象名前缀(最外层,Build内部拼接)
const string keyPre_键名前缀 = "v5_"; //键名前缀(内层,调用处与完整键名拼接,与对象前缀分层叠加)
int panelWidth_基准宽 = 130; //基准宽(基准字号下的设计像素,再收一档0.85)
int panelHeight_基准高 = 271; //基准高(基准字号下的设计像素,再收一档0.85)
double dpiScale_DPI缩放比例 = 1.0; //整体布局倍率:OnInit按内置屏幕DPI/96自动计算,取值异常兜底1.0(像素随倍率放大,字号取磅值不二次放大)
double totalScale_总缩放比例 = 1.0; //总缩放=DPI比例×字号比(当前字号/基准7)
const int baseDefaultFont_默认参考字号 = 7; //基准参考字号(分母,固定7)
int baseFontSize_基准字号 = 7; //当前字号(加减调节,下限3上限24)
int panelX_当前面板X = 20; //面板当前X
int panelY_当前面板Y = 30; //面板当前Y
bool minimized_已最小化 = false; //折叠标记
bool dragging_拖动中 = false; //正在拖动标记
bool dragged_拖移过 = false; //本次拖动发生过位移(用于忽略拖后误点击)
int grabOffsetX_按下偏移X = 0; //按下时鼠标相对面板X偏移
int grabOffsetY_按下偏移Y = 0; //按下时鼠标相对面板Y偏移
int mouseMode_鼠标模式 = 0; //0无 1多止损 2多止盈 3空止损 4空止盈
bool autoClosed_自动已执行 = false; //自动平仓已触发标记
bool historyShown_路径已显示 = false; //历史路径已画标记
double lotTable_手数快捷键表[]; //手数快捷键数值表
double rtLots_运行期手数 = 0; //运行期手数(可被ini覆盖)
int rtSlPoints_运行期止损点 = 0; //运行期止损点数
int rtTpPoints_运行期止盈点 = 0; //运行期止盈点数
int rtMagic_运行期魔术号 = 0; //运行期Magic
string rtComment_运行期备注 = ""; //运行期备注
double rtAutoAmount_运行期自动阈值 = 0; //运行期自动平仓阈值
int rtBreakevenAdd_运行期保本附加 = 0; //运行期保本附加点数
int rtPendingDist_运行期挂单距离 = 0; //运行期挂单距离
bool rtAutoEnabled_运行期自动开关 = false; //运行期自动平仓开关

// 刷新总缩放比例:内置取屏幕DPI除以96得布局倍率,再乘字号比(纯MQL4,无DLL)
void UpdateScale_更新缩放()
  {
   int screenDpi_屏幕DPI = (int)TerminalInfoInteger(TERMINAL_SCREEN_DPI); //终端信息整数取值函数(TerminalInfoInteger)取终端屏幕DPI(TERMINAL_SCREEN_DPI)
   dpiScale_DPI缩放比例 = (screenDpi_屏幕DPI > 0) ? (double)screenDpi_屏幕DPI / 96.0 : 1.0; //DPI/96,异常兜底1.0
   double fontRatio_字号比 = (double)baseFontSize_基准字号 / baseDefaultFont_默认参考字号; //当前字号/基准7
   totalScale_总缩放比例 = dpiScale_DPI缩放比例 * fontRatio_字号比; //总缩放=DPI×字号比
  }
// 基准像素转实际像素:所有面板坐标、宽高一律调用本函数,不零散手写乘法
int uiPx_获取缩放像素(int basePixel_基准像素) { return((int)MathRound(basePixel_基准像素 * totalScale_总缩放比例)); } //四舍五入取整
// 基准字号转实际字号:字号取基准磅值,系统已按DPI渲染,代码不再乘倍率避免双重放大
int uiFont_获取缩放字号(int baseFont_基准字号) { return(baseFont_基准字号); }
#endif
// 定义层结束
