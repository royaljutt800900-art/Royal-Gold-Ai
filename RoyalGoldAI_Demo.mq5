
#property strict
#property version "1.00"
#property description "Royal Gold AI - Demo Expert Advisor"

#include <Trade/Trade.mqh>

CTrade trade;

// ===== SETTINGS =====
input double RiskPercent = 0.10;
input int StopLossPoints = 300;
input int TakeProfitPoints = 600;
input int MaxOpenPositions = 2;
input ulong MagicNumber = 20261202;

// EA starts disabled for safety
input bool StartEnabled = false;

// ===== VARIABLES =====
bool BotEnabled = false;
datetime LastCandleTime = 0;

//+------------------------------------------------------------------+
//| Count positions opened by this EA                               |
//+------------------------------------------------------------------+
int CountMyPositions()
{
   int count = 0;

   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);

      if(ticket == 0)
         continue;

      if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
         PositionGetInteger(POSITION_MAGIC) == (long)MagicNumber)
      {
         count++;
      }
   }

   return count;
}

//+------------------------------------------------------------------+
//| Calculate lot size using risk and stop loss                     |
//+------------------------------------------------------------------+
double CalculateLotSize()
{
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double riskMoney = balance * RiskPercent / 100.0;

   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);

   if(tickValue <= 0 || tickSize <= 0)
      return 0;

   double stopDistance = StopLossPoints * _Point;
   double lossPerLot = (stopDistance / tickSize) * tickValue;

   if(lossPerLot <= 0)
      return 0;

   double lot = riskMoney / lossPerLot;

   double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

   if(lotStep <= 0)
      return 0;

   lot = MathFloor(lot / lotStep) * lotStep;
   lot = MathMax(minLot, MathMin(maxLot, lot));

   int volumeDigits = 2;

   if(lotStep >= 1.0)
      volumeDigits = 0;
   else if(lotStep >= 0.1)
      volumeDigits = 1;
   else if(lotStep >= 0.01)
      volumeDigits = 2;
   else
      volumeDigits = 3;

   return NormalizeDouble(lot, volumeDigits);
}

//+------------------------------------------------------------------+
//| Check for a new M1 candle                                       |
//+------------------------------------------------------------------+
bool IsNewCandle()
{
   datetime currentTime = iTime(_Symbol, PERIOD_M1, 0);

   if(currentTime == 0 || currentTime == LastCandleTime)
      return false;

   LastCandleTime = currentTime;
   return true;
}

//+------------------------------------------------------------------+
//| Basic demo signal: previous candle direction                    |
//+------------------------------------------------------------------+
void CheckDemoSignal()
{
   if(!IsNewCandle())
      return;

   if(CountMyPositions() >= MaxOpenPositions)
      return;

   double previousOpen = iOpen(_Symbol, PERIOD_M1, 1);
   double previousClose = iClose(_Symbol, PERIOD_M1, 1);

   if(previousOpen <= 0 || previousClose <= 0)
      return;

   double lot = CalculateLotSize();

   if(lot <= 0)
   {
      Print("Lot calculation failed. Check broker symbol settings.");
      return;
   }

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);

   if(ask <= 0 || bid <= 0)
      return;

   double sl, tp;

   // Bullish previous candle = demo BUY signal
   if(previousClose > previousOpen)
   {
      sl = NormalizeDouble(ask - StopLossPoints * _Point, _Digits);
      tp = NormalizeDouble(ask + TakeProfitPoints * _Point, _Digits);

      trade.Buy(lot, _Symbol, 0, sl, tp, "Royal Gold AI Demo Buy");
   }

   // Bearish previous candle = demo SELL signal
   else if(previousClose < previousOpen)
   {
      sl = NormalizeDouble(bid + StopLossPoints * _Point, _Digits);
      tp = NormalizeDouble(bid - TakeProfitPoints * _Point, _Digits);

      trade.Sell(lot, _Symbol, 0, sl, tp, "Royal Gold AI Demo Sell");
   }
}

//+------------------------------------------------------------------+
//| Initialization                                                  |
//+------------------------------------------------------------------+
int OnInit()
{
   trade.SetExpertMagicNumber(MagicNumber);
   trade.SetDeviationInPoints(20);

   BotEnabled = StartEnabled;

   Print("Royal Gold AI Demo EA initialized.");
   Print("Symbol: ", _Symbol);
   Print("Timeframe: M1");
   Print("Bot enabled: ", BotEnabled);

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Main function                                                    |
//+------------------------------------------------------------------+
void OnTick()
{
   if(!BotEnabled)
      return;

   if(_Period != PERIOD_M1)
      return;

   CheckDemoSignal();
}

//+------------------------------------------------------------------+
//| Stop                                                             |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   Print("Royal Gold AI Demo EA stopped.");
}
