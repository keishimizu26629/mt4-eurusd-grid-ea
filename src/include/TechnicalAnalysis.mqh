#property strict

#ifndef TECHNICAL_ANALYSIS_MQH
#define TECHNICAL_ANALYSIS_MQH

class TechnicalAnalysis {
private:
    int rsiPeriod;
    int emaPeriod;
    int atrPeriod;
    
public:
    TechnicalAnalysis() {
        rsiPeriod = 14;
        emaPeriod = 200;
        atrPeriod = 14;
    }
    
    bool IsBelowEMA200() {
        double ema200 = iMA(Symbol(), PERIOD_D1, emaPeriod, 0, MODE_EMA, PRICE_CLOSE, 0);
        double currentPrice = Bid;
        
        return currentPrice < ema200;
    }
    
    bool IsHighZone() {
        if(CheckZScore() > 2.0) return true;
        
        if(CheckNearHighs()) return true;
        
        if(CheckPivotR2()) return true;
        
        return false;
    }
    
    bool HasReversalSignal() {
        if(CheckRSIDivergence()) return true;
        
        if(CheckBearishEngulfing()) return true;
        
        return false;
    }
    
    double GetRSI(int timeframe = PERIOD_H4, int shift = 0) {
        return iRSI(Symbol(), timeframe, rsiPeriod, PRICE_CLOSE, shift);
    }
    
    double GetATR(int timeframe = PERIOD_H4, int shift = 0) {
        return iATR(Symbol(), timeframe, atrPeriod, shift);
    }
    
private:
    double CheckZScore() {
        double sma20 = iMA(Symbol(), PERIOD_D1, 20, 0, MODE_SMA, PRICE_CLOSE, 0);
        double currentPrice = Bid;
        
        double sum = 0;
        for(int i = 0; i < 20; i++) {
            double price = iClose(Symbol(), PERIOD_D1, i);
            sum += MathPow(price - sma20, 2);
        }
        double stdDev = MathSqrt(sum / 20);
        
        if(stdDev > 0) {
            return (currentPrice - sma20) / stdDev;
        }
        
        return 0;
    }
    
    bool CheckNearHighs() {
        double highest = iHigh(Symbol(), PERIOD_H4, iHighest(Symbol(), PERIOD_H4, MODE_HIGH, 20, 0));
        double currentPrice = Bid;
        double atr = GetATR();
        
        return (highest - currentPrice) <= 0.2 * atr;
    }
    
    bool CheckPivotR2() {
        double high = iHigh(Symbol(), PERIOD_D1, 1);
        double low = iLow(Symbol(), PERIOD_D1, 1);
        double close = iClose(Symbol(), PERIOD_D1, 1);
        
        double pivot = (high + low + close) / 3;
        double r1 = 2 * pivot - low;
        double r2 = pivot + (high - low);
        
        double currentPrice = Bid;
        
        return currentPrice >= r2;
    }
    
    bool CheckRSIDivergence() {
        double rsi1 = GetRSI(PERIOD_H4, 1);
        double rsi2 = GetRSI(PERIOD_H4, 2);
        
        if(rsi1 > 70 && rsi1 < rsi2) {
            return true;
        }
        
        return false;
    }
    
    bool CheckBearishEngulfing() {
        double open1 = iOpen(Symbol(), PERIOD_H4, 1);
        double close1 = iClose(Symbol(), PERIOD_H4, 1);
        double open2 = iOpen(Symbol(), PERIOD_H4, 2);
        double close2 = iClose(Symbol(), PERIOD_H4, 2);
        
        bool prevBullish = close2 > open2;
        bool currBearish = close1 < open1;
        
        if(prevBullish && currBearish) {
            if(open1 > close2 && close1 < open2) {
                return true;
            }
        }
        
        return false;
    }
    
public:
    string GetMarketCondition() {
        string condition = "";
        
        double rsi = GetRSI();
        double zscore = CheckZScore();
        
        if(rsi > 70) condition += "RSI超買い ";
        else if(rsi < 30) condition += "RSI超売り ";
        
        if(zscore > 2) condition += "高値圏 ";
        else if(zscore < -2) condition += "安値圏 ";
        
        if(!IsBelowEMA200()) condition += "EMA200上 ";
        else condition += "EMA200下 ";
        
        return condition;
    }
    
    void PrintAnalysis() {
        Print("=== テクニカル分析 ===");
        Print("RSI(H4): ", DoubleToString(GetRSI(), 2));
        Print("ATR(H4): ", DoubleToString(GetATR(), 5));
        Print("Z-Score: ", DoubleToString(CheckZScore(), 2));
        Print("高値圏: ", IsHighZone() ? "Yes" : "No");
        Print("反転シグナル: ", HasReversalSignal() ? "Yes" : "No");
        Print("市場状況: ", GetMarketCondition());
        Print("==================");
    }
};

#endif