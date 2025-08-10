#property strict

#ifndef RISK_MANAGER_MQH
#define RISK_MANAGER_MQH

class RiskManager {
private:
    double maxFloatLoss;
    double marginStop;
    double initialBalance;
    
public:
    RiskManager(double maxLoss, double marginLevel) {
        maxFloatLoss = maxLoss;
        marginStop = marginLevel;
        initialBalance = AccountBalance();
    }
    
    bool CheckRiskLimits() {
        if(!CheckMaxFloatLoss()) return false;
        
        if(!CheckMarginLevel()) return false;
        
        return true;
    }
    
    bool CheckMaxFloatLoss() {
        double equity = AccountEquity();
        double balance = AccountBalance();
        double maxLossAmount = balance * (maxFloatLoss / 100.0);
        double currentLoss = balance - equity;
        
        if(currentLoss >= maxLossAmount) {
            Print("最大浮動損失限界に達しました: ", 
                  DoubleToString(currentLoss, 2), " / ", 
                  DoubleToString(maxLossAmount, 2));
            return false;
        }
        
        return true;
    }
    
    bool CheckMarginLevel() {
        double marginLevel = 0;
        if(AccountMargin() > 0) {
            marginLevel = (AccountEquity() / AccountMargin()) * 100;
        }
        else {
            marginLevel = 100000;
        }
        
        if(marginLevel < marginStop) {
            Print("証拠金レベル警告: ", DoubleToString(marginLevel, 2), "%");
            return false;
        }
        
        return true;
    }
    
    bool CheckMarginForOrder(double lots) {
        double marginRequired = MarketInfo(Symbol(), MODE_MARGINREQUIRED) * lots;
        double freeMargin = AccountFreeMargin();
        
        if(marginRequired > freeMargin * 0.8) {
            Print("証拠金不足: 必要証拠金=", marginRequired, " フリーマージン=", freeMargin);
            return false;
        }
        
        double marginLevelAfter = 0;
        double marginAfter = AccountMargin() + marginRequired;
        if(marginAfter > 0) {
            marginLevelAfter = ((AccountEquity() - marginRequired) / marginAfter) * 100;
        }
        
        if(marginLevelAfter < marginStop * 1.5) {
            Print("注文後の証拠金レベルが低すぎます: ", DoubleToString(marginLevelAfter, 2), "%");
            return false;
        }
        
        return true;
    }
    
    double GetCurrentDrawdown() {
        double balance = AccountBalance();
        double equity = AccountEquity();
        
        if(balance > 0) {
            return ((balance - equity) / balance) * 100;
        }
        
        return 0;
    }
    
    double GetMaxDrawdown() {
        double maxDD = 0;
        double peak = initialBalance;
        
        for(int i = 0; i < OrdersHistoryTotal(); i++) {
            if(OrderSelect(i, SELECT_BY_POS, MODE_HISTORY)) {
                peak += OrderProfit() + OrderSwap() + OrderCommission();
                if(peak > initialBalance) {
                    double dd = ((peak - AccountEquity()) / peak) * 100;
                    if(dd > maxDD) maxDD = dd;
                }
            }
        }
        
        return maxDD;
    }
    
    void PrintRiskStatus() {
        Print("=== リスク管理状況 ===");
        Print("残高: ", DoubleToString(AccountBalance(), 2));
        Print("有効証拠金: ", DoubleToString(AccountEquity(), 2));
        Print("証拠金維持率: ", DoubleToString(GetMarginLevel(), 2), "%");
        Print("現在のドローダウン: ", DoubleToString(GetCurrentDrawdown(), 2), "%");
        Print("フリーマージン: ", DoubleToString(AccountFreeMargin(), 2));
        Print("浮動損益: ", DoubleToString(AccountEquity() - AccountBalance(), 2));
        Print("===================");
    }
    
    bool IsMarketVolatile() {
        double atr = iATR(Symbol(), PERIOD_H1, 14, 0);
        double atrAvg = 0;
        
        for(int i = 1; i <= 50; i++) {
            atrAvg += iATR(Symbol(), PERIOD_H1, 14, i);
        }
        atrAvg /= 50;
        
        if(atr > atrAvg * 2) {
            Print("市場のボラティリティが高い: ATR=", atr, " 平均=", atrAvg);
            return true;
        }
        
        return false;
    }
    
    bool IsTradingTimeAllowed() {
        int hour = TimeHour(TimeCurrent());
        int dayOfWeek = TimeDayOfWeek(TimeCurrent());
        
        if(dayOfWeek == 5 && hour >= 20) {
            Print("金曜日の取引終了時間です");
            return false;
        }
        
        if(dayOfWeek == 0 || (dayOfWeek == 1 && hour < 1)) {
            Print("週末・週明けの取引停止時間です");
            return false;
        }
        
        return true;
    }
    
private:
    double GetMarginLevel() {
        if(AccountMargin() > 0) {
            return (AccountEquity() / AccountMargin()) * 100;
        }
        return 100000;
    }
};

#endif